import UIKit
import Flutter
import AVFoundation
import MicrosoftCognitiveServicesSpeech
import Firebase ///Not sure if native implementation needed?
import Network
@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate, AVAudioPlayerDelegate {
    /*==============     PLATFORM CONFIGURATIONS     ==================*/
    private var silenceWindowLimit : Float = 2.0;
    private var lowPassThreshold : Double = 0.05;
    private var connectionStatus: Bool = true
    /*================= AZURE SDK ====================*/
    private var synthesizer: SPXSpeechSynthesizer? = nil;
    private var intentRecognizer: SPXIntentRecognizer? = nil;
    private var wakewordRecognizer: SPXKeywordRecognizer? = nil;
    private var speechConfig : SPXSpeechConfiguration?;
    private var speechConfigNLU : SPXSpeechConfiguration?;
    private var audioConfiguration: SPXAudioConfiguration? = nil;
    private var wakewordModel: SPXKeywordRecognitionModel? = nil;
    /*==================== ELEMENTA =======================*/
    private var transcriptionResult : FlutterResult? = nil;
    private var voiceActivityDetector : VoiceActivityDetector? = nil;
    private var timerActive :  Bool = false
    private var labOperatorMode : Bool = false
    private var noProtocolMode : Bool = false
    private var isAIMode : Bool = false
    private var timerCount : Int = 0
    private var ttsActive : Bool = false
    private var intentFilter : String? = nil
    private var intentString : String? = nil
    private var CURRENT_TTS_LANGUAGE : String = "en-US"
    private var CURRENT_LANGUAGE : String = "en-US"
    private var catchWakeword : Bool  = false
    private var intentOverride : Bool = false
    /*=====================================================*/
    //Updates Flutter UI with Internet Connectivity
    let monitor = NWPathMonitor()
    let queue = DispatchQueue(label: "Monitor")
    //Updates Flutter UI with the note transcription
    var noteTranscribed = "emptyAudioFilePath" {
        didSet {
            DispatchQueue.main.async {
                activityChannel?.invokeMethod("updateTranscript", arguments: ["description":self.transcribeNote, "audioFile": self.noteTranscribed])
            }
        }
    }
    private var audioQueueRecorder : AudioQueueRecorder? = nil;
    private var listeningForWakeword = false;
    private var timer = Timer();
    private var noteQuery = false;
    private var makingNote = false;
    private var playingNote = false;
    private var process = 0;
    private var errorMessages = ["Sorry I didn't get that", "You can't make a step note until you start the protocol.","I can't recognize this number.","I can't find a step with this number","This experiment doesn't have a protocol","There are no steps before this one.","There are no steps after this one.",
                                 "This was not the intent you should speak.", "You did not start the protocol yet.","You did not start a timer.","You already have a timer active"];
    private var positivePhrases = ["How can I help?", "What is your note?", "What is your step note?", "¿Cuál es su nota?", "Wie lautet Ihre Notiz?", "Quelle est votre note?", "¿Cuál es su nota de paso?", "Wie lautet Ihre Schrittnotiz", "Quelle est votre note d'étape ?"]
    private var negativePhrases = ["Sorry I didn't get that", "This was not the intent you should speak.", "Starting timer", "Your note has been saved", "Invalid sample number", "There is already a timer running",
    "Número de muestra no válido", " Ungültige Musternummer", "Numéro d'échantillon non valide",
    "Ya hay un temporizador en marcha", "Es läuft bereits ein Timer", "Une minuterie est déjà en cours",
    "Désolé, je n'ai pas compris.", "Entschuldigung, das habe ich nicht verstanden.", "Perdón, no lo entendí", 
    "Tu nota ha sido guardada", "Ihre Notiz wurde gespeichert", "Votre note a été enregistrée"]
    private var nuetralPhrases = ["Your timer has ended", "Su temporizador ha terminado", " Ihr Timer ist abgelaufen", "Votre minuterie est terminée"]
  
    private var make_a_step_note = "What is your step note?";
    private var make_a_note = "What is your note?";
    private var starting_timer_for = "Starting timer for ";
    private var minutes_text = "minutes";
    private var your_note_has_been_saved = "Your note has been saved";
    private var invalid_sample_number = "Invalid sample number";
    private var there_is_no_timer_running = "There is no timer running";
    private var your_timer_has_ended = "Your timer has ended";
    private var there_is_already_a_timer_running = "There is already a timer running";
    private var there_are = "There are ";
    private var minutes_and = "minutes & ";
    private var seconds_left = "Seconds left";
    private var sorry_i_didnt_get_that = "Sorry, I didn't get that";

    private var lastSpoken = "";
    /*=============== EARCON SOUNDS   ======================*/
    private lazy var positiveBeep: AVAudioPlayer? = nil;
    private lazy var negativeBeep: AVAudioPlayer? = nil;
    private lazy var notePlayer: AVAudioPlayer? = nil;
    
    override init() {
        super.init();
        observeWiFi()
        try! loadElementaAssets()
        print("Loading AudioQueueRecorder")
        try! loadAudioQueueRecorder()
        try! loadAzureResources()
        //speechConfig?.enableAudioLogging();
        //speechConfig?.endpointId = "abfa373528fe4205aaf3e60e8b1f8d16";
        speechConfig!.speechRecognitionLanguage = CURRENT_LANGUAGE;
        speechConfigNLU!.speechRecognitionLanguage = CURRENT_LANGUAGE;
        audioConfiguration = SPXAudioConfiguration(microphone: nil);
               /*============ OBSERVER INI ===========*/
        NotificationCenter.default.addObserver(self, selector: #selector(requestVADResponse(_:)), name: .audioBufferNotification, object: nil);        NotificationCenter.default.addObserver(self, selector: #selector(observeNoteAudio(_:)), name: .audioPathNotification, object: nil);
        NotificationCenter.default.addObserver(self, selector: #selector(observeNoteRecorded(_:)), name: .audioRecordedNotification, object: nil);
        NotificationCenter.default.addObserver(self, selector: #selector(observeNoteTranscribe(_:)), name: .audioRecordedNotification, object: nil);
    }
    private func allocateVAD() -> Void {
        voiceActivityDetector = VoiceActivityDetector(sampleRate: Int(SAMPLE_RATE), agressiveness: VAD_AGGRESSION_MAP[VAD_AGGRESSION]!)!
        
    }
    private func deallocateVAD() -> Void {
        voiceActivityDetector = nil
    }
    private func observeWiFi() -> Void {

        monitor.pathUpdateHandler = { pathUpdateHandler in
            if pathUpdateHandler.status == .satisfied {
                self.connectionStatus = true
               // return true
                //platformChannel?.invokeMethod("connectionStatus", arguments: true)
            } else {
                self.connectionStatus = false
               // return false
                //platformChannel?.invokeMethod("connectionStatus", arguments: false)
            }
        }
        monitor.start(queue: queue)
    }
private func loadElementaAssets() throws -> Void {
    do {
        let pos = URL(fileURLWithPath:Bundle.main.path(forResource: "positive-beep", ofType: "wav")!);
        let neg = URL(fileURLWithPath:Bundle.main.path(forResource: "negative-beep", ofType: "wav")!);
        positiveBeep = try AVAudioPlayer(contentsOf: pos);
        positiveBeep?.delegate = self;
        positiveBeep?.enableRate = true;
        positiveBeep?.rate = 2.0;
        positiveBeep?.prepareToPlay();
        negativeBeep = try AVAudioPlayer(contentsOf: neg);
        negativeBeep?.delegate = self;
        negativeBeep?.enableRate = true;
        negativeBeep?.rate = 2.0;
        negativeBeep?.prepareToPlay();
    } catch let error {
        throw RuntimeError("Elementa Beep assets failed to load from bundle: " + error.localizedDescription)
    }
}
private func loadTTSResponses() throws -> Void{
  if let text = WHAT_IS_YOUR_STEP_NOTE[CURRENT_TTS_LANGUAGE]{
    make_a_step_note = text
  } else{
      throw RuntimeError("Error loading in WHAT_IS_YOUR_STEP_NOTE")
  }
  if let text = WHAT_IS_YOUR_NOTE[CURRENT_TTS_LANGUAGE]{
    make_a_note = text
  }else{
    throw RuntimeError("Error loading in WHAT_IS_YOUR_NOTE")
  }
  if let text = STARTING_TIMER_FOR[CURRENT_TTS_LANGUAGE]{
    starting_timer_for = text
  }else{
    throw RuntimeError("Error loading in STARTING_TIMER_FOR")
  }
  if let text = MINUTES[CURRENT_TTS_LANGUAGE]{
    minutes_text = text
  }else{
    throw RuntimeError("Error loading in MINUTES")
  }
  if let text = YOUR_NOTE_HAS_BEEN_SAVED[CURRENT_TTS_LANGUAGE]{
    your_note_has_been_saved = text
  }else{
    throw RuntimeError("Error loading in YOUR_NOTE_HAS_BEEN_SAVED")
  }
  if let text = INVALID_SAMPLE_NUMBER[CURRENT_TTS_LANGUAGE]{
    invalid_sample_number = text
  }else{
    throw RuntimeError("Error loading in INVALID_SAMPLE_NUMBER")
  }
  if let text = THERE_IS_NO_TIMER_RUNNING[CURRENT_TTS_LANGUAGE]{
    there_is_no_timer_running = text
  }else{
    throw RuntimeError("Error loading in THERE_IS_NO_TIMER_RUNNING")
  }
  if let text = YOUR_TIMER_HAS_ENDED[CURRENT_TTS_LANGUAGE]{
    your_timer_has_ended = text
  }else{
    throw RuntimeError("Error loading in YOUR_TIMER_HAS_ENDED")
  }
  if let text = THERE_IS_ALREADY_A_TIMER_RUNNING[CURRENT_TTS_LANGUAGE]{
    there_is_already_a_timer_running = text
  }else{
    throw RuntimeError("Error loading in THERE_IS_ALREADY_A_TIMER_RUNNING")
  }
  if let text = THERE_ARE[CURRENT_TTS_LANGUAGE]{
    there_are = text
  }else{
    throw RuntimeError("Error loading in THERE_ARE")
  }
  if let text = MINUTES_AND[CURRENT_TTS_LANGUAGE]{
    minutes_and = text
  }else{
    throw RuntimeError("Error loading in MINUTES_AND")
  }
  if let text = SECONDS_LEFT[CURRENT_TTS_LANGUAGE]{
    seconds_left = text
  }else{
    throw RuntimeError("Error loading in SECONDS_LEFT")
  }
  if let text = SORRY_I_DIDNT_GET_THAT[CURRENT_TTS_LANGUAGE]{
    sorry_i_didnt_get_that = text
  }else{
    throw RuntimeError("Error loading in SORRY_I_DIDNT_GET_THAT")
  }
}

private func loadAudioQueueRecorder() throws -> Void {
    audioQueueRecorder = AudioQueueRecorder()
    print("Preparing Audio Queue...")
    try audioQueueRecorder!.prepareQueue()
    print("Setting up Audio Queue Buffers..")
    try audioQueueRecorder!.setupBuffer()
}
    private func loadAzureResources() throws -> Void {
        do {
            
                    /*========== AZURE LOGGING ============*/
            let documentsDirectoryPathString = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true).first!
            let documentsDirectoryPath = NSURL(string: documentsDirectoryPathString)!
            let logFilePath = documentsDirectoryPath.appendingPathComponent("azure.log")
            let model = URL(fileURLWithPath:Bundle.main.path(forResource: "ascenscia", ofType: "table")!);
            wakewordModel = try SPXKeywordRecognitionModel(fromFile: model.path);
            speechConfig = try SPXSpeechConfiguration.init(subscription: "8a490f415de745bd86b0ba8edb8b1e6e", region: "westeurope");
            speechConfigNLU = try SPXSpeechConfiguration.init(subscription: "580ca395d1d84ed09b6a2ea92b942bf3", region: "westeurope");
            self.speechConfig!.setPropertyTo(logFilePath!.absoluteString, by: SPXPropertyId.speechLogFilename)
        } catch let error {
            throw RuntimeError("Error during Azure Model and Configuration loading: " + error.localizedDescription)
        }
    }
    private func loadWakeword() throws -> Void {
        do {
            let str = WAKEWORD_MODEL.components(separatedBy: ".")[0]
            let model = URL(fileURLWithPath:Bundle.main.path(forResource: str, ofType: "table")!);
            wakewordModel = try SPXKeywordRecognitionModel(fromFile: model.path);
            wakewordRecognizer = try SPXKeywordRecognizer(audioConfiguration!);
            wakewordRecognizer?.addCanceledEventHandler(wakewordCancelled)
        } catch let error{
            throw RuntimeError("Error during Wakeword Load: " + error.localizedDescription)
        }
    }

    // LOAD IN INTENTS FROM CONSTANTS
    private func loadIntentRecognizer() throws -> Void {
        do {
        intentRecognizer = try SPXIntentRecognizer(speechConfiguration: speechConfigNLU!, audioConfiguration: audioConfiguration!);
        if(labOperatorMode == true){
        let intentModel = SPXLanguageUnderstandingModel.init(appId: "b2c76734-0400-4dba-a53f-a4268d3c97bb");
            for intent in  INTENTS_LABOPERATORMODE{
                    intentRecognizer!.addIntent(intent, from: intentModel!, mappingToId: intent)
            }
        } else if(noProtocolMode == true){
        if let appId = LANGUAGE_APPIDS[CURRENT_LANGUAGE]{
            let intentModel = SPXLanguageUnderstandingModel.init(appId: appId);
             for intent in  INTENTS_NOPROTOCOLMODE{
                    intentRecognizer!.addIntent(intent, from: intentModel!, mappingToId: intent)
            }
        } else {
            print("There was an error unwrapping the mapping")
        }
        } else{
            if let appId = LANGUAGE_APPIDS[CURRENT_LANGUAGE]{
            let intentModel = SPXLanguageUnderstandingModel.init(appId: appId);
             for intent in  INTENTS_PROTOCOLMODE{
                    intentRecognizer!.addIntent(intent, from: intentModel!, mappingToId: intent)
            }
        } else{
            print("There was an error unwrapping the mapping")
        }
        }
        } catch let error {
            throw RuntimeError("Error during Intent Recognizer setup: " + error.localizedDescription)
        }
    }
    private func toggleTTSActive(v: Bool){
        ttsActive = v;
        activityChannel?.invokeMethod("toggleSpeechActive", arguments: v)
    }
    private var healthyCancel = true
    private var listeningForIntent = false
    private func releaseAzure() throws -> Void {
        if(listeningForWakeword == true){
            listeningForWakeword = false;
            print("Stopping Wakeword Recognizer..");
            do {
                try wakewordRecognizer?.stopRecognitionAsync( {(bool: Bool,err: Error?) -> Void in
                    if(!bool){
                        print("Error during release of Wakeword Recognizer: " + err!.localizedDescription);
                    } else {
                        self.listeningForWakeword = false;
                        self.healthyCancel = true;
                        print("Stopped listening to WakeWord Recognizer.");
                    }
                });
                if(listeningForIntent){
                    try! intentRecognizer?.stopContinuousRecognition()
                    listeningForIntent = false
                }
            } catch let error {
                throw RuntimeError("Error during release of Azure resources..: " + error.localizedDescription);
            }
        }
    }
    
    /* ON CREATION */
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    FirebaseApp.configure()
      
    /*=============================== API CHANNELS ==================================*/
    let controller : FlutterViewController = window?.rootViewController as! FlutterViewController
    activityChannel = FlutterMethodChannel(name: "elementa.api/spokestack",
                                           binaryMessenger: controller.binaryMessenger);
    activityChannel?.setMethodCallHandler(activityHandler)
    platformChannel = FlutterMethodChannel(name: "elementa.api/platform",
                                           binaryMessenger: controller.binaryMessenger);
    platformChannel?.setMethodCallHandler(platformHandler)
    playbackChannel = FlutterMethodChannel(name: "elementa.api/exoplayer",
                                           binaryMessenger: controller.binaryMessenger);
    playbackChannel?.setMethodCallHandler(playbackChannelHandler)
GeneratedPluginRegistrant.register(with: self)
    let audioSession = AVAudioSession.sharedInstance()
        do {
            //try audioSession.automaticallyConfiguresApplicationAudioSession = false
            try audioSession.setCategory(AVAudioSession.Category.playAndRecord, mode: AVAudioSession.Mode.default,
                                         options: [AVAudioSession.CategoryOptions.defaultToSpeaker, AVAudioSession.CategoryOptions.allowBluetooth, AVAudioSession.CategoryOptions.allowAirPlay])
            try audioSession.setActive(true, options: AVAudioSession.SetActiveOptions.notifyOthersOnDeactivation)
            
        } catch let error as NSError {
            print("Error during AudioSession setup:" + error.localizedDescription)
        }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
    
    /*============================== ACTIVITY CHANNEL API ==========================*/
    func activityHandler(call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "setAIMode":
            isAIMode = call.arguments as! Bool
            break;
        case "aiIntentRecognized":
            try! aiIntentRecognized(result : call.arguments as! String)
        case "catchWakeword":
            catchWakeword = call.arguments as! Bool
            break;
        case "filterIntent":
            intentFilter = call.arguments as? String
            break;
        case "setLabOperatorMode":
            labOperatorMode = call.arguments as! Bool
            try! loadIntentRecognizer()
            break;
        case "setNoProtocolMode":
            noProtocolMode = call.arguments as! Bool
            try! loadIntentRecognizer()
            break;
        case "stopTTS":
            try! synthesizer?.stopSpeaking()
            break;
        case "stopASR":
            print("Stop ASR called")
            intentOverride = true
            try! intentRecognizer?.stopContinuousRecognition()
            break;
        case "setLanguage":
            let str = call.arguments as! String
            print("[iOS] Setting the language to \(str)")
            speechConfig!.speechRecognitionLanguage = str;
            CURRENT_LANGUAGE = str;
            speechConfigNLU!.speechRecognitionLanguage = str;
            break;
        case "setLanguageTTS":
            let str = call.arguments as! String
            print("[iOS] Setting the tts language to \(str)")
            CURRENT_TTS_LANGUAGE = str
            speechConfig!.speechSynthesisLanguage = str
            try! loadTTSResponses()
            break;
        case "stopNote":
            audioQueueRecorder?.stopRecord()
            break;
        case "releaseResources":
            print("Release Resource function is empty..")
            //try! synthesizer?.stopSpeaking()
            break;
        case "setWakeword":
            do {
                WAKEWORD_MODEL = call.arguments as! String
                let str = (call.arguments as! String).components(separatedBy: ".")[0]
                let model = URL(fileURLWithPath:Bundle.main.path(forResource: str, ofType: "table")!);
                wakewordModel = try SPXKeywordRecognitionModel(fromFile: model.path);
                result(true);
            } catch let error {
                print("Error during Custom wakeword set: " + error.localizedDescription);
                result(false);
            }
            break;
        case "startVoiceAssistant":
            togglePipeline(true);
            break;
        case "stopVoiceAssistant":
            print("Stop voice assistant called..")
            monitor.cancel()
            togglePipeline(false);
            break;
        case "transcribeNote":
            let str = call.arguments as! String
            print("Transcribing Note @ \(str)")
            let audioPath : URL = URL(fileURLWithPath: str, isDirectory: false)
            transcribeNote(audioPath: audioPath, flutterResult: result)
            break;
        case "overrideWakeword":
            if(connectionStatus && ttsActive == false){
                print("Manually overriding wakeword..");
                if(catchWakeword == true){
                    catchWakeword = false;
                    listeningForWakeword = false;
                    activityChannel?.invokeMethod("wakewordActivated", arguments: nil);
                    playBleep = -1;
                    playAudio(positiveBeep!);
                }
                else if(listeningForWakeword == true){
                    print("Stopping wakeword...");
                    listeningForWakeword = false;
                    self.healthyCancel = true
                    try! wakewordRecognizer?.stopRecognitionAsync({(bool: Bool,err: Error?) -> Void in print(err?.localizedDescription)})
                    //speakText(inputText: "How can I help?")
                    howCanIHelp()
                } else {
                    //speakText(inputText: "How can I help?")
                    howCanIHelp()
                }
            } else {
                sendInternetToFlutter(value: false)
                updateSpinner(value: false)
            }
            break;
        case "TTS":
            print("[AppDelegate] TTS called from Flutter");
            ///Try to play audio for given string (if exists), else forward to TTS as last resort
            let x = call.arguments as! String;
            speakText(inputText: x);
            break;
        default:
            print("Method not implemented. ")
        }
        
    }
    /* Main Activity Communicator */
    func platformHandler(call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "setNoteCutoff":
            NOTE_CUTOFF = call.arguments as! Int;
            break;
        case "setGapLimit":
            GAP_LIMIT = call.arguments as! Int;
            break;
        case "setVADAggressiveness":
            VAD_AGGRESSION = call.arguments as! String;
            break;
        case "setSilenceWindow":
            let x = call.arguments as! Double;
            //print("Setting Silence Window to: \(x)")
            silenceWindowLimit = Float(x);
            break;
        case "setLowPass":
            let x = call.arguments as! Double;
           // print("Setting Low Pass Threshold to: \(x)")
            lowPassThreshold = x;
            break;
        case "isInternetAvailable":
            print("[iOS] INTERNET AVAILABLE: \(connectionStatus)")
            result(connectionStatus)
            break;
        default:
            break;
        }
    }
    
    /*========================= PLAYBACK CHANNEL API =========================*/
    func playbackChannelHandler(call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "loadAudio":
            let x = call.arguments as! String;
            print("Parsing URL from Flutter: " + x);
            let url : URL = URL(fileURLWithPath: x, isDirectory: false);
            print("Setting up AVPlayer with url: " + url.absoluteString)
            do {
                notePlayer = try AVAudioPlayer.init(contentsOf: url);
                let duration = notePlayer!.duration;
                notePlayer!.delegate = self;
                notePlayer!.prepareToPlay();
                result(Int(duration));
            } catch let error {
                print("Error during Play Note: " + error.localizedDescription);
            }
        case "playAudio":
            playingNote = true;
            playAudio(notePlayer!);
            var time : Int = 0;
                timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] timer in
                    if(self?.notePlayer?.isPlaying != nil && self?.notePlayer?.isPlaying == true){
                        time += 1;
                        print("Sending \(time)");
                        DispatchQueue.main.async {
                            playbackChannel?.invokeMethod("noteTimestamp", arguments: time);
                        }
                    } else {
                        self?.timer.invalidate() //Invalidate timer?
                    }
                }
            break;
        case "stopAudio":
            if(notePlayer?.isPlaying != nil && notePlayer?.isPlaying == true){
                notePlayer?.stop();
                notePlayer?.currentTime = 0; //AVAudioPlayer doesn't reset seek on stop
                playingNote = false
            }
            break;
        case "pauseAudio":
            if(notePlayer?.isPlaying != nil && notePlayer?.isPlaying == true){
                notePlayer?.pause();
                playingNote = false
            }
            break;
        default:
            print("Received invalid Call Method through Playback Channel")
            break;
        }
    }
 /*   private func updateDuration(){
        let rawTime : TimeInterval = notePlayer!.currentTime!
        let time : Float64 = CMTimeGetSeconds(rawTime)
        print("Sending \(time)");
        playbackChannel?.invokeMethod("noteTimestamp", arguments: time);
    }*/
    /*==================== WAKEWORD HANDLER   ================================*/
    private func wakewordActivated(wakewordResult: SPXKeywordRecognitionResult) -> Void {
        switch wakewordResult.reason {
        case SPXResultReason.canceled:
            print("Wakeword was cancelled..");
            break;
        case SPXResultReason.recognizedKeyword:
            if(listeningForWakeword == true && ttsActive == false){
                if(catchWakeword){
                    catchWakeword = false;
                    listeningForWakeword = false;
                    playAudio(positiveBeep!) //Play a Positive Beep, but use the lifecycle flow of Negative
                    playBleep = -1 //Allows us to restart the wakeword without affecting lifecycle
                    activityChannel?.invokeMethod("wakewordActivated", arguments: nil);
                    return;
                }
                if(connectionStatus){
                    print("Wakeword Activated.");
                    listeningForWakeword = false;
                    updateSpinner(value: true);
                    //speakText(inputText: "How can I help?");
                    howCanIHelp();
                } else {
                    updateSpinner(value: false);
                    sendInternetToFlutter(value: false)
                }
            }
            break;
        default:
            print("Wakeword Recognizer recieved uncaught SPXResultReason.");
        }
    }
    @objc
    private func startWakeword() throws -> Void {
        if(playingNote == true){
            ///We cannot activate recognizer during playback. Re-try in a bit
            perform(#selector(startWakeword), with: nil, afterDelay: 5)
            notifyClient(toast: "Please wait for Note Audio to finish playback.")
        } else {
            if(listeningForWakeword == false){
                listeningForWakeword = true;
                do {
                    print("Listening for Wakeword..");
                    try self.wakewordRecognizer?.recognizeOnceAsync(self.wakewordActivated, keywordModel: self.wakewordModel!)
                    updateSpinner(value: false);
                    
                } catch let error {
                    throw RuntimeError(error.localizedDescription);
                }
            } else {
            print("Error: Tried to activate wakeword when already listening..");
            }
        }
    }
    private func wakewordCancelled(recog: SPXKeywordRecognizer, eventArg: SPXKeywordRecognitionCanceledEventArgs) {
        
        listeningForWakeword = false;
        switch eventArg.reason {
        case SPXCancellationReason.error:
            print("Error during Wakeword Listen: " + eventArg.errorDetails!);
            try! startWakeword();
            break;
        case SPXCancellationReason.cancelledByUser:
            print("Wakeword Recognizer ended by User.");
            try! startWakeword();
            break;
        case SPXCancellationReason.endOfStream:
            print("Wakeword Recognizer read endOfStream.");
            if(!self.healthyCancel) {
                notifyClient(toast: "Error: Restarting Wakeword Engine..")
                try! startWakeword();
                healthyCancel = true;
            }
            break;
        default:
            print("wakewordCancelled default..restarting wakeword cycle")
            notifyClient(toast: "Error: Restarting Wakeword Engine..")
            try! startWakeword();
            break;
        }
    }
    private func throwableFunction(str: String) throws {
        throw RuntimeError(str)
    }
    /*============================== WAV-TO-TEXT ============================*/
    /* Azure ASR Function */
//    private func getTextFromWav(audioPath: URL) -> Void {
//        guard let audioConfig = SPXAudioConfiguration(wavFileInput: audioPath.path) else { print("Error during getText audioConfig ini"); return };
//        do {
//            print("Transcribing Note Audio File..");
//            let noteRecognizer = try SPXSpeechRecognizer(speechConfiguration: speechConfig!, audioConfiguration: audioConfig);
//            currentNoteTranscriptConcat = ""; //reset note concat string
//            noteRecognizer.addRecognizedEventHandler(handleRecognized)
//            noteRecognizer.addSpeechEndDetectedEventHandler(handleSpeechEnd)
//            noteRecognizer.addSpeechStartDetectedEventHandler(handleSpeechStart)
//            DispatchQueue.global(qos: .background).async {
//                _ = try! self.noteRecognizer?.startContinuousRecognition()
//            }
//        }
//        catch
//        {
//            print("[AzureManager:getText] Runtime Error: " + error.localizedDescription);
//        }
//    }
    var noteRecognizer : SPXSpeechRecognizer? = nil
    private func transcribeNote(audioPath: URL, flutterResult: @escaping FlutterResult) -> Void {
        guard let audioConfig = SPXAudioConfiguration(wavFileInput: audioPath.path) else { print("Error during getText audioConfig ini"); return};
        do {
            var concatTranscription : String = ""
            print("Transcribing Note Audio File..");
            noteRecognizer = try SPXSpeechRecognizer(speechConfiguration: speechConfig!, audioConfiguration: audioConfig);
            
            noteRecognizer?.addRecognizedEventHandler({(_,eventArgs) -> () in
                concatTranscription += eventArgs.result.text!
                print(concatTranscription)
            })
            noteRecognizer?.addSpeechEndDetectedEventHandler({(_,eventArgs) -> () in
                print("Speech end detected. Total String accumulated: \(concatTranscription)")
                    flutterResult(concatTranscription)
            })
          //DispatchQueue.global(qos: .background).async {
              _ = try! noteRecognizer?.startContinuousRecognition()
         // }
        }
        catch
        {
            print("[AzureManager:getText] Runtime Error: " + error.localizedDescription);
        }
    }
    private func notifyFlutter_Transcription(result: @escaping FlutterResult, transcription: String, audioPath: String){
        result(["description":transcription, "audioFile":audioPath])
    }
    var currentNoteTranscriptConcat = "";
    private func handleSpeechStart(recognizer: SPXRecognizer, eventArgs: SPXRecognitionEventArgs){
        print("Speech start detected.")
    }
    private func handleSpeechEnd(recognizer: SPXRecognizer, eventArgs: SPXRecognitionEventArgs){
        print("Speech end detected. Total String accumulated: \(currentNoteTranscriptConcat)")

       // try! noteRecognizer?.stopContinuousRecognition()
        DispatchQueue.main.async {
            activityChannel?.invokeMethod("getNoteText", arguments: self.currentNoteTranscriptConcat);
            self.process+=1;
            self.checkProcess();
        }
    }
    private func handleRecognized(recognizer: SPXSpeechRecognizer, eventArgs: SPXSpeechRecognitionEventArgs){
        print("Recognized utterance: \(eventArgs.result.text)")
        currentNoteTranscriptConcat += (eventArgs.result.text as? String)!;
    }
    /* Callback function from WAV Azure ASR
     * Notifies all observers of Note Transcript Completion.*/
    private func handleNoteASRResult(result: SPXSpeechRecognitionResult) -> Void {
        if result.reason == SPXResultReason.canceled
        {
            let cancellationDetails = try! SPXCancellationDetails.init(fromCanceledRecognitionResult: result);
            print("Note ASR cancelled, details: \(cancellationDetails.errorDetails!) ");
            return;
        }
        if let x = result.text as? String{
            print("[AppDelegate (Thread: " + Thread.current.description + "] Note Transcription recieved: " + x);
            
            DispatchQueue.main.async {
                activityChannel?.invokeMethod("getNoteText", arguments: x);
                self.process+=1;
                self.checkProcess();
            }
        } else {
            notifyClient(toast: "Error during transcription.");
            print("Error during Note Transcription: Recieved nil text from Azure ASR Services.");
        }
    }
    /*====================== MICROPHONE-TO-TEXT ========================*/
    /* Directly recognize text from user (Useful for data mining and custom keyword/intent generation)
    private func getTextFromMicrophone() -> Void {
        
        do {
            //@TODO: Seperate to another recognizer if we ever need to use this func
            _ = try intentRecognizer?.recognizeOnceAsync(handleASRResult)
        }
        catch
        {
            print("[AzureManager:getText] Runtime Error: " + error.localizedDescription);
        }
    }*/
    /* Callback function for Azure MICROPHONE ASR
     * Notifies all observers of Note Transcript Completion.*/
    private func handleASRResult(result: SPXSpeechRecognitionResult) -> Void {
        guard let transcript = result.text else { print("Error during Microphone ASR Result handling"); return}
        print("[AppDelegate (Thread: " + Thread.current.description + "] Recieved Microphone text from ASR Recognizer: " + transcript.description);
    }
    /*============================== TEXT-TO-SPEECH ===========================*/
    func speakText(inputText: String) {
        toggleTTSActive(v: true)
        lastSpoken = inputText;
        print("Speaking: " + inputText);
        
            synthesizer = try! SPXSpeechSynthesizer(speechConfig!);
            synthesizer?.addSynthesisCompletedEventHandler(synthesisCompletedEventHandler);
        
            let result = try! self.synthesizer?.startSpeakingText(inputText)
            if result!.reason == SPXResultReason.canceled
            {
                let cancellationDetails = try! SPXSpeechSynthesisCancellationDetails(fromCanceledSynthesisResult: result!)
                print("cancelled, detail: \(cancellationDetails.errorDetails!) ")
            }
    }
    func howCanIHelp(){
        playBleep = 1; //Invoke intent listening after finish
        playAudio(positiveBeep!);
    }
    var playBleep = 0;
    func synthesisCompletedEventHandler(recognizer: SPXSpeechSynthesizer, results: SPXSpeechSynthesisEventArgs){
        print("TTS Finished speaking.");
        try! synthesizer?.stopSpeaking();
        toggleTTSActive(v: false)
        if(positivePhrases.contains(lastSpoken)){
            playBleep = 1;
            lastSpoken = "";
            print("Playing Positive Beep..");
            playAudio(positiveBeep!);
            return;
        }
        else if(negativePhrases.contains(lastSpoken)){
            playBleep = -1;
            print("Playing Negative Beep..");
            playAudio(negativeBeep!);
            lastSpoken = "";
            return;
        } else if(nuetralPhrases.contains(lastSpoken)){
            return
        }else {
            try! startWakeword();
        }
        
    }
    func extractIntentValue(result: SPXIntentRecognitionResult) -> Int? {
        
        let final : Int? = nil
        let x = result.properties?.getPropertyBy(SPXPropertyId.languageUnderstandingServiceResponseJsonResult);
        print(x!);
        if let json = (try? JSONSerialization.jsonObject(with: Data(x!.utf8), options: JSONSerialization.ReadingOptions.mutableContainers)) as? [String:Any] {
            if let entities = json["entities"] as? [[String:Any]] {
                print(entities);
                if(!entities.isEmpty){
                    if let res = entities[0]["resolution"] as? [String:Any] {
                        if let val = res["value"] as? String {
                            print(val);
                            return Int(val)
                        }
                        if let val = res["value"] as? Int {
                            print(val)
                            return val
                        }
                    }
                }
            }
        }
        return final
    }
    /*==================== INTENT RECOGNITION ===============================*/
    func handleIntentRecognized(result: SPXIntentRecognitionResult){
        let intentID : String? = result.intentId;
        print("Intent Recognized: " + intentID! + "total text: " + result.text!);
        print("IOS IS AI MODE")
        
        print(isAIMode)
        if(isAIMode){
           DispatchQueue.main.async {
                    activityChannel?.invokeMethod("aiCommand", arguments: result.text!)
                }
        } else {
        Analytics.logEvent(intentID!, parameters: ["reason" : result.reason, "description": result.description])
        if(intentFilter != nil){
            if(intentID! != intentFilter){
                //Filter is enabled and the intent given was invalid
                speakText(inputText: "This was not the intent you should speak.");
            } else {
                DispatchQueue.main.async {
                    activityChannel?.invokeMethod("intentCaught", arguments: nil)
                }
                //Filter is enabled and the intent is valid
                if(intentFilter == "makeANote"){
                    makeANote();
                }
                intentFilter = nil;
            }
            return; //Exit routine
        }
        switch intentID! {
       case "None":
           speakText(inputText: sorry_i_didnt_get_that);
            break;
        case "startProtocol":
            DispatchQueue.main.async {
                activityChannel?.invokeMethod("startProtocol", arguments: nil, result: {(result:Any?) -> () in
                    if let x = result as? String{
                        self.speakText(inputText: x);
                    }
                });
            }
            break;
        /* ============= INTENT: HELP ==================*/
        case "help":
            speakText(inputText: "I can help you in a lot of ways.. First you have to start your experiment by saying Start Protocol" +
                                "Navigate your protocol with the commands Next Previous and Repeat..." +
                                "You can also jump to a step by saying Jump to.. followed by the step you want to navigate to" +
                                " Make notes by saying Make a note... or Make a note on a certain step by saying" +
                                "Make a step note.. You can always check the help section, which is on the top right of this screen." +
                        "I hope you have a wonderful experiment!");
            break;
        /* ============= LAB OPERATOR COMMANDS ==================*/
        case "weiter":
            speakText(inputText: "Wir gehen jetzt weiter in das protokoll");
            DispatchQueue.main.async {
                    activityChannel?.invokeMethod("labOperatorCommand", arguments: "print")
                }
            break;
        case "uberspringen":
            speakText(inputText: "OK, ich überspringe diese sub-step");
            DispatchQueue.main.async {
                    activityChannel?.invokeMethod("labOperatorCommand", arguments: "next")
                }
            break;
        case "bestatigen":
            speakText(inputText: "Bestätigen");
            DispatchQueue.main.async {
                    activityChannel?.invokeMethod("labOperatorCommand", arguments: "print")
                }
            break;
        case "pause":
                speakText(inputText: "Ich pausiere diese workflow");
                DispatchQueue.main.async {
                    activityChannel?.invokeMethod("labOperatorWorkflowRunStatePatch", arguments: false)
                }
            break;
        case "start":
                speakText(inputText: "Ich starte diese workflow");
                DispatchQueue.main.async {
                    activityChannel?.invokeMethod("labOperatorWorkflowRunStatePatch", arguments: true)
                } 
            break;
        case "done":
            speakText(inputText: "performing done command for this substep");
            DispatchQueue.main.async {
                    activityChannel?.invokeMethod("labOperatorCommand", arguments: "done")
                }
            break;
        case "eln":
            speakText(inputText: "sending to notebook");
            DispatchQueue.main.async {
                    activityChannel?.invokeMethod("labOperatorCommand", arguments: "eln")
                }
            break;
        case "print":
            speakText(inputText: "performing print command for this substep");
            DispatchQueue.main.async {
                    activityChannel?.invokeMethod("labOperatorCommand", arguments: "print")
                }
            break;
        case "update":
            speakText(inputText: "syncing with laboperator");
            DispatchQueue.main.async {
                    activityChannel?.invokeMethod("laboperatorSync", arguments: "print")
                }
            break;

        case "setTimer":
            if(!timerActive){
                if let res = extractIntentValue(result:result) {
                print("Extracted value: \(result)")
                speakText(inputText: "\(starting_timer_for) \(res) \(minutes_text)")
                DispatchQueue.main.async {
                    var timerhasended = self.your_timer_has_ended
                    var count = 60 * res
                    self.timerActive = true
                    self.timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true, block: { [weak self] timer in
                        count -= 1
                        self?.updateTimerUI(timeLeft: count)
                        if(count == 0){
                            self?.timerActive = false
                            self?.speakText(inputText: timerhasended)
                            timer.invalidate()
                        }
                    })
                }
            } else {
                if let inputText = SORRY_I_DIDNT_GET_THAT[CURRENT_TTS_LANGUAGE] {
                speakText(inputText: inputText)
           }
            }
            } else {
                speakText(inputText: there_is_already_a_timer_running)
            }
            break;
        case "timerUpdate":
            if(timerActive){
                if(timerCount > 60){
                   var timeinMinutes = timerCount/60
                   speakText(inputText: "\(there_are)\(timeinMinutes) \(minutes_and) \(timerCount % 60) \(seconds_left)")
                } else {
                speakText(inputText: "\(there_are) \(timerCount) \(seconds_left)")
                }
            } else {
                speakText(inputText: there_is_no_timer_running)
            }
        /*============== INTENT: SAMPLE SEARCH      ==================*/
        case "sampleSearch":
            if let res = extractIntentValue(result:result) {
                print("Extracted value: \(result)")
                let indexAdjustedResult = res - 1
                if(indexAdjustedResult > -1) {
                    DispatchQueue.main.async {
                        activityChannel?.invokeMethod("sampleSearch", arguments: indexAdjustedResult, result: {(result:Any?) -> () in
                            if let x = result as? String{
                                if(x != self.invalid_sample_number){
                                    self.speakText(inputText: x);
                                } else { 
                                    self.speakText(inputText: self.invalid_sample_number);
                                }
                            }
                        });
                    }
                } else { //Index out of bound
                            speakText(inputText: invalid_sample_number );
                }
            } else {
                speakText(inputText: invalid_sample_number );
            }
            break;
        /* ============= INTENT: MAKE A (STEP) NOTE ==================*/
        case "makeAStepNote":
            allocateVAD()
            DispatchQueue.main.async {
            activityChannel?.invokeMethod("makeAStepNote", arguments: nil, result: {(result:Any?) -> () in
                if let x = result as? String{
                    if(x == self.make_a_step_note){
                        self.makingNote = true;
                        self.updateStopNoteButton(value: true)
                    }
                    self.speakText(inputText: x);
                    }
            });
        }
        break;
    case "next":
        /*======== INTENT: NEXT STEP ===================*/
        DispatchQueue.main.async {
            activityChannel?.invokeMethod("next", arguments: nil,result: {
                (result:Any?) -> () in
                if let x = result as? String{
                    self.speakText(inputText: x);
                    
                }
            });
        }
        break;
    case "previous":
        /*======== INTENT: PREVIOUS STEP ===================*/
        DispatchQueue.main.async {
            activityChannel?.invokeMethod("previous", arguments: nil,result: {
                (result:Any?) -> () in
                if let x = result as? String{
                    self.speakText(inputText: x);
                }
            });
        }
        break;
    case "repeat":
        DispatchQueue.main.async {
        /*======== INTENT: NAVIGATE STEP ===================*/
            activityChannel?.invokeMethod("repeat", arguments: nil,result: {
                (result:Any?) -> () in
                if let x = result as? String{
                    self.speakText(inputText: x);
                    
                }
            });
        }
        break;
        /*============ INTENT: JUMP TO A STEP NUMBER =============*/
    case "jump":
        DispatchQueue.main.async {
            //@TODO: Hard-coded value for jump, remove intent from total text and try to convert that to int
            activityChannel?.invokeMethod("jump", arguments: result.properties?.getPropertyBy(SPXPropertyId.languageUnderstandingServiceResponseJsonResult),result: {
                (result:Any?) ->  () in
                if let x = result as? String{
                    self.speakText(inputText: x);
                }
            });
        }
        break;
        /* =============== INENT: MAKE A NOTE ===============*/
    case "makeANote":
        makeANote();
        break;
        /* ================ BASE CASE INTENT NOT RECOGNIZED =============*/
    case "None":
            if(intentOverride){
                intentOverride = false
                playBleep = -1;
                print("Playing Negative Beep..");
                playAudio(negativeBeep!);
                lastSpoken = "";
            }else {
                speakText(inputText: sorry_i_didnt_get_that);
            }
        break;
    default:
            if(intentOverride){
                intentOverride = false
                playBleep = -1;
                print("Playing Negative Beep..");
                playAudio(negativeBeep!);
                lastSpoken = "";
            }else {
                if let inputText = SORRY_I_DIDNT_GET_THAT[CURRENT_TTS_LANGUAGE] {
                speakText(inputText: inputText)
           }
            }
        break;
        }
    }}

    /*==================== OBSERVER PATTERN   ================================*/
    var pipelineState: Bool = false
    /* Recieve notifications when system wishes to pause*/
    @objc
    private func togglePipeline(_ pipelineToggle: Bool) -> Void {
        if(pipelineToggle != pipelineState){
            pipelineState = pipelineToggle
            if(pipelineToggle){
                print("Turning on Wakeword, current val:" + listeningForWakeword.description);
                try! loadWakeword();
                try! startWakeword();
                try! loadIntentRecognizer();
            } else {
            
                print("Turning off Wakeword, current val: " + listeningForWakeword.description);
                try! releaseAzure();
            }
        }
    }
    /*===================== ACTIVITY-UI PATTERN ========================*/
    private func updateSpinner(value: Bool){
     DispatchQueue.main.async {
                activityChannel?.invokeMethod("toggleSpinner", arguments: value);
            }
    }
    /*===================== ACTIVITY-UI PATTERN ========================*/
    private func updateTimerUI(timeLeft: Int){
        self.timerCount = timeLeft
     DispatchQueue.main.async {
                activityChannel?.invokeMethod("updateTimer", arguments: timeLeft);
            }
    }
    /*====================== NOTE LIFECYCYLE UI PATTERNS ======================*/
    private func updateStopNoteButton(value: Bool) {
        DispatchQueue.main.async {
            activityChannel?.invokeMethod("toggleStopButton", arguments: value);
        }
    }
    private func sendInternetToFlutter(value: Bool){
         DispatchQueue.main.async {
                activityChannel?.invokeMethod("isInternetAvailable", arguments: value);
            }
    }
    private func makeANote(){
        print("[INTENT] Make a Note");
        allocateVAD()
        self.updateStopNoteButton(value: true)
        makingNote = true;
        speakText(inputText: make_a_note);
    }
    /*===================== OBSERVER PATTERNS ===========================*/
    /* Recieve notifications when the audio path has been assigned. */
    @objc
    private func requestVADResponse(_ notification: Notification) -> Void {
        guard let userInfo = notification.userInfo else {return}
        print("requestVADResponse with count \(userInfo["count"])")
        if let frames = userInfo["frames"] as? UnsafeMutablePointer<Int16> {
            if let count = userInfo["count"] as? Int {
                print("UnsafePointer casted successfully.")
                DispatchQueue.main.async {
                    let voiceActivity = self.voiceActivityDetector?.detect(frames: frames, count: count)
                    print("VAD detect() returned: \(voiceActivity?.rawValue)")
                    NotificationCenter.default.post(name: .voiceActivityNotification, object: nil, userInfo: ["vadResult":voiceActivity?.rawValue]);
                    
                    
                }            }
        }
        
    }    /* OLD PATTERN NO LONGER USED */
    @objc
    private func observeNoteTranscribe(_ notification: Notification) -> Void {
        guard let userInfo = notification.userInfo else {return}
        if let transcribe = userInfo["transcribe"] as? String {
            print("Processing your Note..");
            DispatchQueue.main.async {
                activityChannel?.invokeMethod("getNoteTranscript", arguments: transcribe);
            }
        }
    }
    /* Recieve notifications when the audio path has been assigned. */
    @objc
    private func observeNoteRecorded(_ notification: Notification) -> Void {
        guard let userInfo = notification.userInfo else {return}
        if let recorded = userInfo["recorded"] as? Bool {
            updateStopNoteButton(value: !recorded)
            if(recorded){
                print("Processing your Note..");
                speakText(inputText: your_note_has_been_saved)
            }
        }
    }
    /* Recieve notifications when the audio path has been assigned. */
    @objc
    private func observeNoteAudio(_ notification: Notification) -> Void {
        guard let userInfo = notification.userInfo else {return}
        if let audioPath = userInfo["audioPath"] as? URL {
            deallocateVAD()
            self.updateStopNoteButton(value: false)
            makingNote = false; ///We can continue the system and async wait for the transcript text to come and checkProcess calls finishNote to finalize TODO: Add Confidence Interval to the checkProcess
            print("Sending Untranscribed Note to Flutter..")
            DispatchQueue.main.async {
                activityChannel?.invokeMethod("makeNoteWithAudioPath", arguments: ["audioFile":audioPath.absoluteString]);
            }
           /* //Notify Flutter of the new URL
            DispatchQueue.main.async {
                activityChannel?.invokeMethod("getNoteAudioPath", arguments: audioPath.absoluteString);
                self.process += 1;
                self.checkProcess();
            }
            getTextFromWav(audioPath: audioPath);*/
        }
    }
    
    /* Check if both assets have been sent to flutter, and call finalization "FinishNote" */
    func checkProcess() -> Void {
        if(process == 2){
            process = 0;
            
            self.speakText(inputText: "Your note was added.");
            print("Sending Transcript + Audio to Flutter...")
            DispatchQueue.main.async {
                activityChannel?.invokeMethod("finishNote", arguments: nil, result: {(result) -> () in
                    print("Note has been sent to UI")
                });
            }
        }
    }
    
    func permissionsCheck() -> Void {
        // Request permission to record.
        AVAudioSession.sharedInstance().requestRecordPermission { granted in
            if granted {
                // The user granted access. Present recording interface.
                return
            } else {
                // Present message to user indicating that recording
                // can't be performed until they change their preference
                // under Settings -> Privacy -> Microphone
                notifyClient(toast: "Mic permissions needed.");
            }
        }
        AVCaptureDevice.requestAccess(for: .audio, completionHandler: handleReq)
    }
    
    private func playAudio(_ audioPlayer: AVAudioPlayer){
        
        audioPlayer.play();
        if(playingNote){
            print("[AudioManager (Thread: " + Thread.current.description + "] Playing Note.. ");
        } else {
            print("[AudioManager (Thread: " + Thread.current.description + "] Playing Bleep.. ");
        }
        
    }
    
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        if(playingNote){
            playingNote = false;
            playbackChannel?.invokeMethod("audioFinished", arguments: nil)
            print("Note finished playing.");
            return;
        } else {
            print("Beep finished.");
        }
        if(playBleep == -1) {
                playBleep = 0;
                try! startWakeword();
        } else if(playBleep == 1) {
                playBleep = 0;
                if(makingNote){
                    print("Recording your note using the old Audio Queue Recorder system..");
                    try! loadAudioQueueRecorder()
                    try! audioQueueRecorder?.prepare()
                    audioQueueRecorder?.startRecord()
                } else {
                    print("Listening for Intents..");
                    ///Assure that wakeword is not activated during our intent recog
                    listeningForWakeword = false
                    listeningForIntent = true
                    try! startIntentRecognizer()
                }
        }
    }
    private func startIntentRecognizer() throws {
        do {
            try intentRecognizer!.recognizeOnceAsync(handleIntentRecognized);
        } catch let error {
            throw RuntimeError(error.localizedDescription)
        }
    }
    
    public func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: Error?) {
        print("[AudioManager] Encountered error during decoding: " + error!.localizedDescription);
    }
    
    func handleReq(bool: Bool) -> Void {
        if(!bool){
            notifyClient(toast: "Cannot operate without permissions.")
        }
    }



    func aiIntentRecognized(result: String){
       let intentID : String? = result
       print("ios intent")
       print(intentID)
       switch intentID! {
       case "None":
           speakText(inputText: sorry_i_didnt_get_that);
            break;
        case "startProtocol":
            DispatchQueue.main.async {
                activityChannel?.invokeMethod("startProtocol", arguments: nil, result: {(result:Any?) -> () in
                    if let x = result as? String{
                        self.speakText(inputText: x);
                    }
                });
            }
            break;
        /* ============= INTENT: HELP ==================*/
        case "help":
            speakText(inputText: "I can help you in a lot of ways.. First you have to start your experiment by saying Start Protocol" +
                                "Navigate your protocol with the commands Next Previous and Repeat..." +
                                "You can also jump to a step by saying Jump to.. followed by the step you want to navigate to" +
                                " Make notes by saying Make a note... or Make a note on a certain step by saying" +
                                "Make a step note.. You can always check the help section, which is on the top right of this screen." +
                        "I hope you have a wonderful experiment!");
            break;
        /* ============= LAB OPERATOR COMMANDS ==================*/
        case "weiter":
            speakText(inputText: "Wir gehen jetzt weiter in das protokoll");
            DispatchQueue.main.async {
                    activityChannel?.invokeMethod("labOperatorCommand", arguments: "print")
                }
            break;
        case "uberspringen":
            speakText(inputText: "OK, ich überspringe diese sub-step");
            DispatchQueue.main.async {
                    activityChannel?.invokeMethod("labOperatorCommand", arguments: "next")
                }
            break;
        case "bestatigen":
            speakText(inputText: "Bestätigen");
            DispatchQueue.main.async {
                    activityChannel?.invokeMethod("labOperatorCommand", arguments: "print")
                }
            break;
        case "pause":
                speakText(inputText: "Ich pausiere diese workflow");
                DispatchQueue.main.async {
                    activityChannel?.invokeMethod("labOperatorWorkflowRunStatePatch", arguments: false)
                }
            break;
        case "start":
                speakText(inputText: "Ich starte diese workflow");
                DispatchQueue.main.async {
                    activityChannel?.invokeMethod("labOperatorWorkflowRunStatePatch", arguments: true)
                } 
            break;
        case "done":
            speakText(inputText: "performing done command for this substep");
            DispatchQueue.main.async {
                    activityChannel?.invokeMethod("labOperatorCommand", arguments: "done")
                }
            break;
        case "eln":
            speakText(inputText: "sending to notebook");
            DispatchQueue.main.async {
                    activityChannel?.invokeMethod("labOperatorCommand", arguments: "eln")
                }
            break;
        case "print":
            speakText(inputText: "performing print command for this substep");
            DispatchQueue.main.async {
                    activityChannel?.invokeMethod("labOperatorCommand", arguments: "print")
                }
            break;
        case "update":
            speakText(inputText: "syncing with laboperator");
            DispatchQueue.main.async {
                    activityChannel?.invokeMethod("laboperatorSync", arguments: "print")
                }
            break;

        // case "setTimer":
        //     if(!timerActive){
        //         if let res = extractIntentValue(result:result) {
        //         print("Extracted value: \(result)")
        //         speakText(inputText: "\(starting_timer_for) \(res) \(minutes_text)")
        //         DispatchQueue.main.async {
        //             var timerhasended = self.your_timer_has_ended
        //             var count = 60 * res
        //             self.timerActive = true
        //             self.timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true, block: { [weak self] timer in
        //                 count -= 1
        //                 self?.updateTimerUI(timeLeft: count)
        //                 if(count == 0){
        //                     self?.timerActive = false
        //                     self?.speakText(inputText: timerhasended)
        //                     timer.invalidate()
        //                 }
        //             })
        //         }
        //    } 
        //     else {
        //         if let inputText = SORRY_I_DIDNT_GET_THAT[CURRENT_TTS_LANGUAGE] {
        //         speakText(inputText: inputText)
        //    }
        //     }
        //     } else {
        //         speakText(inputText: there_is_already_a_timer_running)
        //     }
        //     break;
        case "timerUpdate":
            if(timerActive){
                if(timerCount > 60){
                   var timeinMinutes = timerCount/60
                   speakText(inputText: "\(there_are)\(timeinMinutes) \(minutes_and) \(timerCount % 60) \(seconds_left)")
                } else {
                speakText(inputText: "\(there_are) \(timerCount) \(seconds_left)")
                }
            } else {
                speakText(inputText: there_is_no_timer_running)
            }
        /*============== INTENT: SAMPLE SEARCH  ==================*/
        // case "sampleSearch":
        //     if let res = extractIntentValue(result:result) {
        //         print("Extracted value: \(result)")
        //         let indexAdjustedResult = res - 1
        //         if(indexAdjustedResult > -1) {
        //             DispatchQueue.main.async {
        //                 activityChannel?.invokeMethod("sampleSearch", arguments: indexAdjustedResult, result: {(result:Any?) -> () in
        //                     if let x = result as? String{
        //                         if(x != self.invalid_sample_number){
        //                             self.speakText(inputText: x);
        //                         } else { 
        //                             self.speakText(inputText: self.invalid_sample_number);
        //                         }
        //                     }
        //                 });
        //             }
        //         } else { //Index out of bound
        //                     speakText(inputText: invalid_sample_number );
        //         }
        //     } else {
        //         speakText(inputText: invalid_sample_number );
        //     }
        //     break;
        /* ============= INTENT: MAKE A (STEP) NOTE ==================*/
        case "makeAStepNote":
            allocateVAD()
            DispatchQueue.main.async {
            activityChannel?.invokeMethod("makeAStepNote", arguments: nil, result: {(result:Any?) -> () in
                if let x = result as? String{
                    if(x == self.make_a_step_note){
                        self.makingNote = true;
                        self.updateStopNoteButton(value: true)
                    }
                    self.speakText(inputText: x);
                    }
            });
        }
        break;
    case "next":
        /*======== INTENT: NEXT STEP ===================*/
        DispatchQueue.main.async {
            activityChannel?.invokeMethod("next", arguments: nil,result: {
                (result:Any?) -> () in
                if let x = result as? String{
                    self.speakText(inputText: x);
                    
                }
            });
        }
        break;
    case "previous":
        /*======== INTENT: PREVIOUS STEP ===================*/
        DispatchQueue.main.async {
            activityChannel?.invokeMethod("previous", arguments: nil,result: {
                (result:Any?) -> () in
                if let x = result as? String{
                    self.speakText(inputText: x);
                }
            });
        }
        break;
    case "repeat":
        DispatchQueue.main.async {
        /*======== INTENT: NAVIGATE STEP ===================*/
            activityChannel?.invokeMethod("repeat", arguments: nil,result: {
                (result:Any?) -> () in
                if let x = result as? String{
                    self.speakText(inputText: x);
                    
                }
            });
        }
        break;
        /*============ INTENT: JUMP TO A STEP NUMBER =============*/
    // case "jump":
    //     DispatchQueue.main.async {
    //         //@TODO: Hard-coded value for jump, remove intent from total text and try to convert that to int
    //         activityChannel?.invokeMethod("jump", arguments: result.properties?.getPropertyBy(SPXPropertyId.languageUnderstandingServiceResponseJsonResult),result: {
    //             (result:Any?) ->  () in
    //             if let x = result as? String{
    //                 self.speakText(inputText: x);
    //             }
    //         });
    //     }
    //     break;
        /* =============== INENT: MAKE A NOTE ===============*/
    case "makeANote":
        makeANote();
        break;
        /* ================ BASE CASE INTENT NOT RECOGNIZED =============*/
    case "None":
            if(intentOverride){
                intentOverride = false
                playBleep = -1;
                print("Playing Negative Beep..");
                playAudio(negativeBeep!);
                lastSpoken = "";
            }else {
                speakText(inputText: sorry_i_didnt_get_that);
            }
        break;
    default:
            if(intentOverride){
                intentOverride = false
                playBleep = -1;
                print("Playing Negative Beep..");
                playAudio(negativeBeep!);
                lastSpoken = "";
            }else {
                if let inputText = SORRY_I_DIDNT_GET_THAT[CURRENT_TTS_LANGUAGE] {
                speakText(inputText: inputText)
           }
            }
        break;
    }
    }
    
}
