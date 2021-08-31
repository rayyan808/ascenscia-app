import UIKit
import Flutter
import Spokestack
import AVFoundation
import MicrosoftCognitiveServicesSpeech
import SPPermissions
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
    /*================= APPLICATION ===================*/
    private lazy var azureManager: AzureManager? = nil;
    override init() {
        super.init();
        azureManager = AzureManager();
        NotificationCenter.default.addObserver(self, selector: #selector(observePipeline(_:)), name: .pipelineToggleNotification, object: nil);
        /*============= APPLICATION ============*/
        //ttsThread = Thread(target: self, selector: speakTTS, object: nil);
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
    let permissions: [SPPermissions.Permission] = [.bluetooth, .microphone, .speech,.mediaLibrary]
    let list = SPPermissions.list(permissions)
    list.present(on: controller)
    let audioSession = AVAudioSession.sharedInstance()
        do {
            if #available(iOS 10.0, *) {
                try audioSession.setCategory(AVAudioSession.Category.playAndRecord, mode: AVAudioSession.Mode.default,
                                             options: [AVAudioSession.CategoryOptions.defaultToSpeaker, AVAudioSession.CategoryOptions.allowBluetooth, AVAudioSession.CategoryOptions.allowAirPlay])
            } else {
                print("iOS Version not supported!");
            }
            try audioSession.setActive(true)
        } catch let error as NSError {
            print("Error during AudioSession boot-up: " + error.description)
        }
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
    /*============================== ACTIVITY CHANNEL API ==========================*/
    func activityHandler(call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "iniSpokestack":
            permissionsCheck();
            configureSpokestack();
            setupSystem();
            elementaPipeline?.start();
            print("iniSpokestack");
            break;
        case "startSpokestack":
            print("[AppDelegate] Starting Spokestack.");
            elementaPipeline?.start();
            break;
        case "closeSpokestack":
            print("[AppDelegate] Closing Spokestack.");
            elementaPipeline?.stop();
            break;
        case "pauseSpokestack":
            print("[AppDelegate] Pausing Spokestack not available on iOS.");
            break;
        case "resumeSpokestack":
            print("[AppDelegate] Resuming Spokestack not available on iOS.");
            break;
        case "TTS":
            print("[AppDelegate] TTS called from Flutter");
            let response : [String: String] = ["TTS": call.arguments as! String]
            NotificationCenter.default.post(name: .ttsTranscriptNotification, object: nil, userInfo: response)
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
            //Start/Stop Pipeline based on Bool
            if(pipelineToggle) { elementaPipeline?.start(); } else { elementaPipeline?.stop(); }
        }
    }
    /* Recieve notifications when a TTS String is to be spoken. */
    @objc
    private func observeTTS(_ notification: Notification) -> Void {
        guard let userInfo = notification.userInfo else {return}
        if let tts = userInfo["TTS"] as? String {
            DispatchQueue.main.sync {
                
                elementaPipeline?.stop();
                //Send text to TTS for Speaking.
                azureManager?.speakText(text: tts)
                elementaPipeline?.start();
            }
        }
    }
    /* Synthesize the speech and manage the pipeline accordingly*/
    private func speakTTS(text: String) -> Void {
    //@TODO: Experiment with Thread, currently using Serial Threading
        elementaPipeline?.stop();
    DispatchQueue.init(label: "elementa.TTS").sync {
        azureManager?.speakText(text: text);
        NotificationCenter.default.post(name: .pipelineToggleNotification, object: nil, userInfo: ["pipeline":true])
    }
    }
    /*==================== HELPER INSTANTIATE FUNCTIONS ======================*/
    func configureSpokestack() -> Void {
        spokestackConfig = SpeechConfiguration();
        if(spokestackConfig != nil){
            /*============= SPOKESTACK =============*/
            spokestackConfig!.automaticallyClassifyTranscript = false;
        spokestackConfig?.apiId = "c1fd452b-ab0c-4054-9799-c8346a585747";
        spokestackConfig?.apiSecret = "5EF470011DD0461B55E73525A0299648B16E65649C7FA20CF433B0E0CDF7AF89";
            /*============= Wakeword ==============*/
            if let bundlePath = Bundle.main.path(forResource: "test-assets", ofType: "bundle") {
                let bundle = Bundle(path: bundlePath);
                
                spokestackConfig?.detectModelPath = bundle!.path(forResource: "detect", ofType: "tflite")!;
               spokestackConfig?.filterModelPath =  bundle!.path(forResource: "filter", ofType: "tflite")!;
               spokestackConfig?.encodeModelPath = bundle!.path(forResource: "encode", ofType: "tflite")!;
            /*=============   NLU    ================*/
            spokestackConfig?.nluModelPath =  bundle!.path(forResource: "nlu", ofType: "tflite")!;
            spokestackConfig?.nluModelMetadataPath =  bundle!.path(forResource: "metadata", ofType: "json")!
           spokestackConfig?.nluVocabularyPath =  bundle!.path(forResource: "vocab", ofType: "txt")!;
            }
            /*=============   LIRRY  ================*/
            spokestackConfig?.vadMode = VADMode.Permissive; //Lirry needs to confirm.
            spokestackConfig?.vadFallDelay = 800; //Lirry
            spokestackConfig?.wakeActiveMin = 2000; //Lirry
            spokestackConfig?.wakeThreshold = 0.5; //Lirry
            /*============== DEBUG ===================*/
            spokestackConfig?.tracing = Trace.Level.DEBUG;
            
        } else {
            print("[AppDelegate] Spokestack Config failed to setup.")
        }
    }
    func setupSystem() -> Void {
         /*============ PIPELINE SETUP =============*/
         let context = SpeechContext(spokestackConfig!);
         let spokestackController = SpokestackController.init();
         let vad = WebRTCVAD(spokestackConfig!, context: context);
        let vadTrigger = VADTrigger(spokestackConfig!, context: context)
         let tfLiteWakewordRecognizer = TFLiteKeywordRecognizer(spokestackConfig!, context: context)
         let spokeSpeech = SpokestackSpeechRecognizer(spokestackConfig!, context: context)
        let noteProcessor = NoteProcessor(_configuration: spokestackConfig!, _config: context)
         elementaPipeline = SpeechPipeline.init(configuration: spokestackConfig!,
                                 listeners: [spokestackController],
                                 stages: [vad, vadTrigger, /* tfLiteWakewordRecognizer,*/ spokeSpeech, noteProcessor],
                                 context: context);
         nluManager = try! NLUTensorflow([spokestackController], configuration: spokestackConfig!);
         spokestackController.setPipeline(pipeline: elementaPipeline!);
         spokestackController.setNLU(nlu: nluManager!);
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
