import UIKit
import Flutter
import AVFoundation
import MicrosoftCognitiveServicesSpeech


@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate, AVAudioPlayerDelegate {
    /*==============     APPLE     ==================*/
    /*================= AZURE SDK ====================*/
    private var synthesizer: SPXSpeechSynthesizer? = nil;
    private var noteRecognizer: SPXSpeechRecognizer? = nil;
    private var intentRecognizer: SPXIntentRecognizer? = nil;
    private var wakewordRecognizer: SPXKeywordRecognizer? = nil;
    private var speechConfig : SPXSpeechConfiguration?;
    private var audioConfiguration: SPXAudioConfiguration? = nil;
    private var wakewordModel: SPXKeywordRecognitionModel? = nil;
    /*=============== ELEMENTA =======================*/
    private var noteManager: NoteManager? = nil;
    private var listeningForWakeword = false;
    private var noteQuery = false;
    private var makingNote = false;
    private var process = 0;
    private var errorMessages = ["Sorry I didn't get that", "You can't make a step note until you start the protocol.","I can't recognize this number.","I can't find a step with this number","This experiment doesn't have a protocol","There are no steps before this one.","There are no steps after this one.",
                                 "Sorry I didn't get that"];
    private var positivePhrases = ["How can I help?","What is your note?","What is your step note?"];
    private var negativePhrases = ["Sorry I didn't get that","Your note was added"];
    private var lastSpoken = "";
    /*=============== EARCON SOUNDS   ======================*/
    private lazy var positiveBeep: AVAudioPlayer? = nil;
    private lazy var negativeBeep: AVAudioPlayer? = nil;
    
    override init() {
        super.init();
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
            noteManager = NoteManager();
            let model = URL(fileURLWithPath:Bundle.main.path(forResource: "keyword", ofType: "table")!);
            wakewordModel = try SPXKeywordRecognitionModel(fromFile: model.path);
            speechConfig = try SPXSpeechConfiguration.init(subscription: "8a490f415de745bd86b0ba8edb8b1e6e", region: "westeurope");
            //speechConfig?.enableAudioLogging();
            //speechConfig?.endpointId = "abfa373528fe4205aaf3e60e8b1f8d16";
            speechConfig!.speechRecognitionLanguage = "en-US";
            audioConfiguration = SPXAudioConfiguration(microphone: nil);
            ///Wakeword
            wakewordRecognizer = try SPXKeywordRecognizer(audioConfiguration!);
            ///NLU
            intentRecognizer = try SPXIntentRecognizer(speechConfiguration: speechConfig!, audioConfiguration: audioConfiguration!);
            let intentModel = SPXLanguageUnderstandingModel.init(appId: "abfa373528fe4205aaf3e60e8b1f8d16");
            intentRecognizer!.addIntent(fromPhrase: "Introduce yourself", mappingToId: "invokeProtocol");
            intentRecognizer!.addIntent(fromPhrase: "Make a note", mappingToId: "MakeANote");
           // intentRecognizer!.addIntent(fromPhrase: "Make a step note", mappingToId: "MakeAStepNote");
           // intentRecognizer!.addIntent(fromPhrase: "Start Protocol", mappingToId: "invokeProtocol");
            //intentRecognizer!.addIntent(fromPhrase: "Next", mappingToId: "next");
           // intentRecognizer!.addIntent(fromPhrase: "Previous", mappingToId: "previous");
           // intentRecognizer!.addIntent(fromPhrase: "Jump", mappingToId: "jump");
        }catch {
            print("Error during MSConfig key-setup.");
        }
        
        NotificationCenter.default.addObserver(self, selector: #selector(observeNoteAudio(_:)), name: .audioPathNotification, object: nil);
        /*============ OBSERVER INI ===========*/
        
    }
    private func releaseAzure() throws -> Void {
        if(listeningForWakeword == true){
            do {
                try wakewordRecognizer?.stopRecognitionAsync( {(bool: Bool,err: Error?) -> Void in
                    if(!bool){
                        print("Error during release of Wakeword Recognizer: " + err!.localizedDescription);
                    } else {
                        self.listeningForWakeword = false;
                    }
                });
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
    /*=============================== API CHANNELS ==================================*/
    let controller : FlutterViewController = window?.rootViewController as! FlutterViewController
    activityChannel = FlutterMethodChannel(name: "elementa.api/spokestack",
                                           binaryMessenger: controller.binaryMessenger);
    activityChannel?.setMethodCallHandler(activityHandler)
    
GeneratedPluginRegistrant.register(with: self)
    let audioSession = AVAudioSession.sharedInstance()
        do {
            try audioSession.setCategory(AVAudioSession.Category.playAndRecord, mode: AVAudioSession.Mode.default,
                                         options: [AVAudioSession.CategoryOptions.defaultToSpeaker, AVAudioSession.CategoryOptions.allowBluetooth, AVAudioSession.CategoryOptions.allowAirPlay])
            try audioSession.setActive(true)
            
        } catch let error as NSError {
            print("Error during AudioSession setup:" + error.localizedDescription)
        }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
    
    /*============================== ACTIVITY CHANNEL API ==========================*/
    func activityHandler(call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "iniSpokestack":
            togglePipeline(true);
            break;
        case "startSpokestack":
            togglePipeline(true);
            break;
        case "closeSpokestack":
            try! releaseAzure();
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
    
    /*==================== WAKEWORD HANDLER   ================================*/
    private func wakewordActivated(wakewordResult: SPXKeywordRecognitionResult) -> Void {
        print("Wakeword Activated.");
        listeningForWakeword = false;
        speakText(inputText: "How can I help?");
    }
    
    private func startWakeword() throws -> Void {
        if(listeningForWakeword == false){
            do {
                print("Listening for Wakeword..");
                listeningForWakeword = true;
                try wakewordRecognizer!.recognizeOnceAsync(wakewordActivated, keywordModel: wakewordModel!)
            } catch let error {
                throw RuntimeError(error.localizedDescription);
            }
        } else {
            print("Error: Tried to activate wakeword when already listening..");
        }
    }
    
    /*============================== WAV-TO-TEXT ============================*/
    /* Azure ASR Function */
    private func getTextFromWav(audioPath: URL) -> Void {
        guard let audioConfig = SPXAudioConfiguration(wavFileInput: audioPath.path) else { print("Error during getText audioConfig ini"); return };
        do {
            print("Transcribing Note Audio File..");
            noteRecognizer = try SPXSpeechRecognizer(speechConfiguration: speechConfig!, audioConfiguration: audioConfig);
            /*
             Note:  recognizeOnceAsync() returns after detecting silence OR 15 seconds of playback. Maximum note value on iOS is therefore 15 seconds. startContinuousRecognition() may be implemented
             to increase the capacity..*/
            _ = try noteRecognizer?.recognizeOnceAsync(handleNoteASRResult)
        }
        catch
        {
            print("[AzureManager:getText] Runtime Error: " + error.localizedDescription);
        }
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
            //let obj = result.text?.propertyListFromStringsFileFormat();
            //print("Debug for confidence: \n");
            //print(String(data: try! JSONSerialization.data(withJSONObject: obj, options: .prettyPrinted), encoding: .utf8 )!);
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
    var playBleep = 0;
    func synthesisCompletedEventHandler(recognizer: SPXSpeechSynthesizer, results: SPXSpeechSynthesisEventArgs){
        print("TTS Finished speaking.");
        
            try! synthesizer?.stopSpeaking();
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
        } else {
            try! startWakeword();
        }
        
    }
    /*==================== INTENT RECOGNITION ===============================*/
    func handleIntentRecognized(result: SPXIntentRecognitionResult){
        let intentID : String? = result.intentId;
        print("Intent Recognized: " + intentID! + "total text: " + result.text!);
        switch intentID! {
        case "invokeProtocol":
            DispatchQueue.main.async {
                activityChannel?.invokeMethod("invokeProtocol", arguments: nil, result: {(result:Any?) -> () in
                    if let x = result as? String{
                        self.speakText(inputText: x);
                    }
                });
            }
            break;
        /* ============= INTENT: MAKE A (STEP) NOTE ==================*/
        case "makeAStepNote":
            DispatchQueue.main.async {
            activityChannel?.invokeMethod("makeAStepNote", arguments: nil, result: {(result:Any?) -> () in
                if let x = result as? String{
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
            activityChannel?.invokeMethod("jump", arguments: 2,result: {
                (result:Any?) ->  () in
                if let x = result as? String{
                    self.speakText(inputText: x);
                }
            });
        }
        break;
        /* =============== INENT: MAKE A NOTE ===============*/
    case "MakeANote":
        print("[INTENT] Make a Note");
        makingNote = true;
        speakText(inputText: "What is your note?");
        break;
        /* ================ BASE CASE INTENT NOT RECOGNIZED =============*/
    case "None":
        speakText(inputText: "Sorry I didn't get that");
    default:
        speakText(inputText: "Sorry I didn't get that");
        break;
        }
    }
    /*==================== OBSERVER PATTERN   ================================*/
    /* Recieve notifications when system wishes to pause*/
    @objc
    private func togglePipeline(_ pipelineToggle: Bool) -> Void {
        if(pipelineToggle){
            print("Pipeline Toggled: turning on Wakeword Recognizer. currently listening: " + listeningForWakeword.description);
            try! startWakeword();
        } else {
            print("FLOW ERROR: Tried to Toggle False on pipeline...");
        }
    }
    /*===================== OBSERVER PATTERNS ===========================*/
    
    /* Recieve notifications when the audio path has been assigned. */
    @objc
    private func observeNoteAudio(_ notification: Notification) -> Void {
        guard let userInfo = notification.userInfo else {return}
        if let audioPath = userInfo["audioPath"] as? URL {
            makingNote = false; ///We can continue the system and async wait for the transcript text to come and checkProcess calls finishNote to finalize TODO: Add Confidence Interval to the checkProcess
            print("Sending Audio to Flutter..");
            //Notify Flutter of the new URL
            DispatchQueue.main.async {
                activityChannel?.invokeMethod("getNoteAudioPath", arguments: audioPath.absoluteString);
                self.process += 1;
                self.checkProcess();
            }
            getTextFromWav(audioPath: audioPath);
        }
    }
    
    /* Check if both assets have been sent to flutter, and call finalization "FinishNote" */
    func checkProcess() -> Void {
        if(process == 2){
            process = 0;
            print("Transcript + Audio sent to Flutter, Finalizing note..")
            DispatchQueue.main.async {
                activityChannel?.invokeMethod("finishNote", arguments: nil, result: {(result) -> () in
                    if let x = result as? String {
                    print("[Controller] FinishNote Callback:");
                    print(x);
                    self.speakText(inputText: x);
                    }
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
        print("[AudioManager (Thread: " + Thread.current.description + "] Playing Beep.. ");
        
    }
    
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        print("Beep finished.");
        if(playBleep == -1) {
                playBleep = 0;
                try! startWakeword();
        } else if(playBleep == 1) {
                playBleep = 0;
                if(makingNote){
                    print("Recording your note..");
                    noteManager?.recordNote();
                } else {
                    print("Listening for Intents..");
                    try! intentRecognizer!.recognizeOnceAsync(handleIntentRecognized);
                }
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
