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
    private var timerCount : Int = 0
    private var ttsActive : Bool = false
    private var intentFilter : String? = nil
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
    private var positivePhrases = ["How can I help?","What is your note?","What is your step note?"];
    private var negativePhrases = ["Sorry I didn't get that","Your note has been saved"];
    private var nuetralPhrases = ["Your note was added", "Your timer has finished"]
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
        speechConfig!.speechRecognitionLanguage = "en-US";
        audioConfiguration = SPXAudioConfiguration(microphone: nil);
        try! loadWakeword()
        try! loadIntentRecognizer()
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
private func loadAudioQueueRecorder() throws -> Void {
    audioQueueRecorder = AudioQueueRecorder()
    print("Preparing Audio Queue...")
    try audioQueueRecorder!.prepareQueue()
    print("Setting up Audio Queue Buffers..")
    try audioQueueRecorder!.setupBuffer()
}
    private func loadAzureResources() throws -> Void {
        do {
            let model = URL(fileURLWithPath:Bundle.main.path(forResource: "keyword", ofType: "table")!);
            wakewordModel = try SPXKeywordRecognitionModel(fromFile: model.path);
            speechConfig = try SPXSpeechConfiguration.init(subscription: "8a490f415de745bd86b0ba8edb8b1e6e", region: "westeurope");
            speechConfigNLU = try SPXSpeechConfiguration.init(subscription: "580ca395d1d84ed09b6a2ea92b942bf3", region: "westeurope");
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
    private func loadIntentRecognizer() throws -> Void {
        do {
        intentRecognizer = try SPXIntentRecognizer(speechConfiguration: speechConfigNLU!, audioConfiguration: audioConfiguration!);
        if(labOperatorMode == true){
        let intentModel = SPXLanguageUnderstandingModel.init(appId: "c1e635ef-e5ab-4a5c-a2f8-c2683fbfd1cd");
            intentRecognizer!.addIntent("continue", from: intentModel!, mappingToId: "continue")
            intentRecognizer!.addIntent("confirm", from: intentModel!, mappingToId: "confirm")
            intentRecognizer!.addIntent("update", from: intentModel!, mappingToId: "update")
            intentRecognizer!.addIntent("done", from: intentModel!, mappingToId: "done")
            intentRecognizer!.addIntent("tare", from: intentModel!, mappingToId: "tare")
            intentRecognizer!.addIntent("print", from: intentModel!, mappingToId: "print")
            intentRecognizer!.addIntent("eln", from: intentModel!, mappingToId: "eln")
        } else if(noProtocolMode == true){
        let intentModel = SPXLanguageUnderstandingModel.init(appId: "e76c5d71-abeb-4968-ac13-f92471a2a127");
            intentRecognizer!.addIntent("makeANote", from: intentModel!, mappingToId: "makeANote")
            intentRecognizer!.addIntent("help", from: intentModel!, mappingToId: "help")
            intentRecognizer!.addIntent("setTimer", from: intentModel!, mappingToId: "setTimer")
            intentRecognizer!.addIntent("sampleSearch", from: intentModel!, mappingToId: "sampleSearch")
            intentRecognizer!.addIntent("timerUpdate", from: intentModel!, mappingToId: "timerUpdate")
            intentRecognizer!.addIntent("None", from: intentModel!, mappingToId: "None")
        } else{
        let intentModel = SPXLanguageUnderstandingModel.init(appId: "e76c5d71-abeb-4968-ac13-f92471a2a127");
            intentRecognizer!.addIntent("makeANote", from: intentModel!, mappingToId: "makeANote")
            intentRecognizer!.addIntent("help", from: intentModel!, mappingToId: "help")
            intentRecognizer!.addIntent("makeAStepNote", from: intentModel!, mappingToId: "makeAStepNote")
            intentRecognizer!.addIntent("jump", from: intentModel!, mappingToId: "jump")
            intentRecognizer!.addIntent("next", from: intentModel!, mappingToId: "next")
            intentRecognizer!.addIntent("previous", from: intentModel!, mappingToId: "previous")
            intentRecognizer!.addIntent("repeat", from: intentModel!, mappingToId: "repeat")
            intentRecognizer!.addIntent("setTimer", from: intentModel!, mappingToId: "setTimer")
            intentRecognizer!.addIntent("startProtocol", from: intentModel!, mappingToId: "startProtocol")
            intentRecognizer!.addIntent("sampleSearch", from: intentModel!, mappingToId: "sampleSearch")
            intentRecognizer!.addIntent("timerUpdate", from: intentModel!, mappingToId: "timerUpdate")
            intentRecognizer!.addIntent("None", from: intentModel!, mappingToId: "None")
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
        case "catchWakeword":
            catchWakeword = call.arguments as! Bool
            break;
        case "filterIntent":
            intentFilter = call.arguments as? String
            break;
        case "setLabOperatorMode":
            labOperatorMode = call.arguments as! Bool
            break;
        case "setNoProtocolMode":
            noProtocolMode = call.arguments as! Bool
            break;
        case "stopTTS":
            result(try! synthesizer?.stopSpeaking())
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
                notePlayer!.delegate = self;
                notePlayer!.prepareToPlay();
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
            try! throwableFunction(str: "SPXCancellation: Defined error recieved: " + eventArg.errorDetails!);
            try! startWakeword();
            break;
        case SPXCancellationReason.cancelledByUser:
            print("Wakeword Recognizer ended by User.");
            try! startWakeword();
            break;
        case SPXCancellationReason.endOfStream:
            print("Wakeword Recognizer read endOfStream.");
            if(!self.healthyCancel) {
                try! throwableFunction(str: "SPXCancellation (Unhealthy Cancellation): EOF Error on Wakeword Recognizer Stream");
                notifyClient(toast: "Error: Restarting Wakeword Engine..")
                try! startWakeword();
                healthyCancel = true;
            }
            break;
        default:
            print("wakewordCancelled received invalid SPXCancellationReason");
            try! throwableFunction(str: "SPXCancellation: Unrecognized variant of SPXCancellation thrown on wakewordCancelled");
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
        
            let result = try! self.synthesizer?.speakText(inputText)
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
        return final
    }
    /*==================== INTENT RECOGNITION ===============================*/
    func handleIntentRecognized(result: SPXIntentRecognitionResult){
        let intentID : String? = result.intentId;
        print("Intent Recognized: " + intentID! + "total text: " + result.text!);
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
           speakText(inputText: "Sorry, I didn't get that.");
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
        case "continue":
            speakText(inputText: "performing continue command for this substep");
            DispatchQueue.main.async {
                    activityChannel?.invokeMethod("labOperatorCommand", arguments: "continue")
                }
            break;
        case "confirm":
            speakText(inputText: "performing confirm command for this substep");
            DispatchQueue.main.async {
                    activityChannel?.invokeMethod("labOperatorCommand", arguments: "confirm")
                }
            break;
        case "tare":
            speakText(inputText: "performing tare command for this substep");
            DispatchQueue.main.async {
                    activityChannel?.invokeMethod("labOperatorCommand", arguments: "set_zero")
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
            if let res = extractIntentValue(result:result) as? Int {
                print("Extracted value: \(result)")
                speakText(inputText: "Setting a time for \(res) minutes")
                DispatchQueue.main.async {
                    var count = 60 * res
                    self.timerActive = true
                    self.timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true, block: { [weak self] timer in
                        count -= 1
                        self?.updateTimerUI(timeLeft: count)
                        if(count == 0){
                            self?.timerActive = false
                            self?.speakText(inputText: "Your timer has finished")
                            timer.invalidate()
                        }
                    })
                }
            } else {
                speakText(inputText: "Sorry I didn't get that");
            }
            } else {
                speakText(inputText: "You already have a timer active")
            }
            break;
        case "timerUpdate":
            if(timerActive){
                if(timerCount > 60){
                   var timeinMinutes = timerCount/60
                   speakText(inputText: "There is \(timeinMinutes) minutes and \(timerCount % 60) seconds left")
                } else {
                speakText(inputText: "You have \(timerCount) seconds left")
                }
            } else {
                speakText(inputText: "You did not start a timer.")
            }
        /*============== INTENT: SAMPLE SEARCH      ==================*/
        case "sampleSearch":
            if let res = extractIntentValue(result:result) as? Int {
                print("Extracted value: \(result)")
                let indexAdjustedResult = res - 1
                if(indexAdjustedResult > -1) {
                    DispatchQueue.main.async {
                        activityChannel?.invokeMethod("sampleSearch", arguments: indexAdjustedResult, result: {(result:Any?) -> () in
                            if let x = result as? String{
                                if(x != "Invalid sample number"){
                                    self.speakText(inputText: x);
                                } else { //Index out of bound
                                    self.speakText(inputText: "Invalid sample number");
                                }
                            }
                        });
                    }
                } else { //Index out of bound
                    speakText(inputText: "Invalid sample number");
                }
            } else {
                speakText(inputText: "Invalid sample number")
            }
            break;
        /* ============= INTENT: MAKE A (STEP) NOTE ==================*/
        case "makeAStepNote":
            allocateVAD()
            DispatchQueue.main.async {
            activityChannel?.invokeMethod("makeAStepNote", arguments: nil, result: {(result:Any?) -> () in
                if let x = result as? String{
                    if(x == "What is your step note?"){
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
                speakText(inputText: "Sorry I didn't get that");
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
                speakText(inputText: "Sorry I didn't get that");
            }
        break;
        }
    }

    /*==================== OBSERVER PATTERN   ================================*/
    var pipelineState: Bool = false
    /* Recieve notifications when system wishes to pause*/
    @objc
    private func togglePipeline(_ pipelineToggle: Bool) -> Void {
        if(pipelineToggle != pipelineState){
            pipelineState = pipelineToggle
            if(pipelineToggle){
                print("Turning on Wakeword, current val:" + listeningForWakeword.description);
                try! startWakeword();
                try! loadIntentRecognizer()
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
        speakText(inputText: "What is your note?");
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
                speakText(inputText: "Your note has been saved")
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
    
}
