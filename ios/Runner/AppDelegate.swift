import UIKit
import Flutter
import Spokestack
import AVFoundation
import MicrosoftCognitiveServicesSpeech

protocol noteObserver {
    var makingNote : Bool { get set };
    var audioPath: String { get set };
}
@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
    /*================= SPOKESTACK ====================*/
    private lazy var spokestackConfig: SpeechConfiguration? = nil;
    private lazy var elementaPipeline: SpeechPipeline? = nil;
    private lazy var nluManager: NLUTensorflow? = nil;
    private lazy var msConfig: SPXSpeechConfiguration? = nil;
    /*================= MANAGERS ===================*/
    private lazy var azureManager: AzureManager? = nil;
    private lazy var audioManager: AudioManager? = nil;
    
    override init() {
        super.init();
        azureManager = AzureManager();
        audioManager = AudioManager();
        /*============ OBSERVER INI ===========*/
        ///Pipeline
        NotificationCenter.default.addObserver(self, selector: #selector(observePipeline(_:)), name: .pipelineToggleNotification, object: nil);
        ///TTS (Toggles pipeline and then delegates speakText to AzureManager)
        NotificationCenter.default.addObserver(self, selector: #selector(observeTTS(_:)), name: .ttsTranscriptNotification, object: nil);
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
            try audioSession.setCategory(AVAudioSession.Category.playAndRecord, mode: AVAudioSession.Mode.voicePrompt,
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
            permissionsCheck();
            try! configureSpokestack();
            setupSpokestack();
            togglePipeline(true);
            print("iniSpokestack");
            break;
        case "shutdownSpokestack":
            print("[AppDelegate] Closing Spokestack.");
            togglePipeline(false);
            return;
        case "startSpokestack":
            print("[AppDelegate] Pausing Spokestack not available on iOS.");
            break;
        case "closeSpokestack":
            print("[AppDelegate] Resuming Spokestack not available on iOS.");
            break;
        case "TTS":
            print("[AppDelegate] TTS called from Flutter");
            ///Try to play audio for given string (if exists), else forward to TTS as last resort
            let x = call.arguments as! String;
            if(!audioManager!.parseAudioTTS(x)){
                let response : [String: String] = ["TTS": x]
                NotificationCenter.default.post(name: .ttsTranscriptNotification, object: nil, userInfo: response)
            }
            break;
        default:
            print("Method not implemented. ")
        }
        
    }
    /*==================== OBSERVER PATTERN   ================================*/
    /* Recieve notifications when AzureManager wishes to halt pipeline for TTS */
    @objc
    private func observePipeline(_ notification: Notification) -> Void {
        guard let userInfo = notification.userInfo else {return}
        if let pipelineToggle = userInfo["pipeline"] as? Bool {
            DispatchQueue.global(qos: .background).async {
                print("[AppDelegate (Thread: " + Thread.current.description + "] Pipeline Notification: " + pipelineToggle.description);
                if(pipelineToggle){
                    self.elementaPipeline?.activate();
                } else {
                    self.elementaPipeline?.deactivate();
                }
            }
        }
    }
    var pipelineState = false;
    //@TODO: Test this function in the train
    private func togglePipeline(_ state: Bool) -> Void {
        if(state != pipelineState){
            print("Toggling Pipeline..");
            if(pipelineState == false){
                elementaPipeline?.start();
            } else {
                elementaPipeline?.stop();
            }
        }
    }
    
    /* Recieve notifications when a TTS String is to be spoken. */
    @objc
    private func observeTTS(_ notification: Notification) -> Void {
        guard let userInfo = notification.userInfo else { print("[TTS Observer] Error reading userInfo"); return}
        if let tts = userInfo["TTS"] as? String {
            //*============== ENTRY POINT TTS ============*//
            // Do work asyncly and call group.leave() after you are done
            let _ = try! self.azureManager?.speakText(text: tts);
            //@TODO: Dispatch notify here?
        }
    }
    /*==================== HELPER INSTANTIATE FUNCTIONS ======================*/
    func configureSpokestack() throws -> Void {
        spokestackConfig = SpeechConfiguration();
        if(spokestackConfig != nil){
            /*============= SPOKESTACK =============*/
            spokestackConfig!.automaticallyClassifyTranscript = false;
            spokestackConfig?.apiId = "c1fd452b-ab0c-4054-9799-c8346a585747";
            spokestackConfig?.apiSecret = "5EF470011DD0461B55E73525A0299648B16E65649C7FA20CF433B0E0CDF7AF89";
            /*============= Wakeword ==============*/
           // do {
                if let bundlePath = Bundle.main.path(forResource: "spokestack", ofType: "bundle") {
                let bundle = Bundle(path: bundlePath);
                   
                    
                    spokestackConfig?.detectModelPath = bundle!.path(forResource: "detect", ofType: "tflite")!;
                    spokestackConfig?.filterModelPath =  bundle!.path(forResource: "filter", ofType: "tflite")!;
                    spokestackConfig?.encodeModelPath = bundle!.path(forResource: "encode", ofType: "tflite")!;
                    //spokestackConfig?.metadataPath = bundle!.path(forResource: "metadata", ofType: "json")!;
                    /*=============   NLU    ================*/
                    spokestackConfig?.nluModelPath =  bundle!.path(forResource: "nlu", ofType: "tflite")!;
                    spokestackConfig?.nluModelMetadataPath =  bundle!.path(forResource: "nlu", ofType: "json")!
                    spokestackConfig?.nluVocabularyPath =  bundle!.path(forResource: "vocab", ofType: "txt")!;
              //  }
                /*=============   LIRRY  ================
                    spokestackConfig?.vadMode = VADMode.Restrictive; //Lirry needs to confirm.
                spokestackConfig?.vadFallDelay = 800; //Lirry
                spokestackConfig?.wakeActiveMin = 2000; //Lirry
                spokestackConfig?.wakeActiveMax = 7000;
                spokestackConfig?.wakeThreshold = 0.9; //Lirry
                spokestackConfig?.preEmphasis = 0.97;
                    spokestackConfig?.wakewordRequestTimeout = 5000;*/
                /*============== DEBUG ===================*/
                spokestackConfig?.tracing = Trace.Level.DEBUG;
                } else {
                    throw RuntimeError("[AppDelegate] Could not load Asset Bundle.")
                }
        } else {
            throw RuntimeError("[AppDelegate] SpokestackConfig was nil at setup");
        }
    }
    func setupSpokestack() -> Void {
         /*============ PIPELINE SETUP =============*/
         let context = SpeechContext(spokestackConfig!);
         let spokestackController = SpokestackController.init();
         let vad = WebRTCVAD(spokestackConfig!, context: context);
        //let vadTrigger = VADTrigger(spokestackConfig!, context: context)
         let tfLiteWakewordRecognizer = TFLiteWakewordRecognizer(spokestackConfig!, context: context)
         let spokeSpeech = SpokestackSpeechRecognizer(spokestackConfig!, context: context)
        let noteProcessor = NoteProcessor(_configuration: spokestackConfig!, _config: context)
         elementaPipeline = SpeechPipeline.init(configuration: spokestackConfig!,
                                 listeners: [spokestackController],
                                 stages: [vad,  tfLiteWakewordRecognizer, spokeSpeech, noteProcessor],
                                 context: context);
         nluManager = try! NLUTensorflow([spokestackController], configuration: spokestackConfig!);
        
        spokestackController.setAudioManager(manager: audioManager!);
        spokestackController.setNLU(nlu: nluManager!);
        spokestackController.setPipeline(pipe: elementaPipeline!);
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
    func handleReq(bool: Bool) -> Void {
        if(!bool){
            notifyClient(toast: "Cannot operate without permissions.")
        }
    }
}
