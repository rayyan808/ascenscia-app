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
    /*================= MS COGNITIVE ==================*/
    private lazy var synthesizer: SPXSpeechSynthesizer? = nil;
    private lazy var msConfig: SPXSpeechConfiguration? = nil;
    /*================= APPLICATION ===================*/
    //private var ttsThread: Thread;
    override init() {
        super.init();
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
    configureSpokestack();
    configureMSCognition();
    setupSystem();
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
    /*============================== ACTIVITY CHANNEL API ==========================*/
    func activityHandler(call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "iniSpokestack":
            print("iniSpokestack not implemented.");
            elementaPipeline?.start();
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
            print("[AppDelegate] TTS not implemented. ");
            //@TODO: Experiment with Thread, currently using Serial Threading
            DispatchQueue.init(label: "elementa.TTS").sync {
                self.elementaPipeline?.deactivate();
                self.elementaPipeline?.stop();
                try! self.synthesizer!.speakText(call.arguments as! String);
                self.elementaPipeline?.start();
            }
            break;
        default:
            print("Method not implemented. ")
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
            if let bundlePath = Bundle.main.path(forResource: "assets", ofType: "bundle") {
                let bundle = Bundle(path: bundlePath);
                spokestackConfig?.detectModelPath = bundle!.path(forResource: "detect", ofType: "tflite")!;
            spokestackConfig?.filterModelPath =  bundle!.path(forResource: "filter", ofType: "tflite")!;
            spokestackConfig?.encodeModelPath =  bundle!.path(forResource: "encode", ofType: "tflite")!;
            /*=============   NLU    ================*/
            spokestackConfig?.nluModelPath =  bundle!.path(forResource: "nlu", ofType: "tflite")!;
            spokestackConfig?.nluModelMetadataPath =  bundle!.path(forResource: "nlu", ofType: "json")!
            spokestackConfig?.nluVocabularyPath =  bundle!.path(forResource: "vocab", ofType: "txt")!;
            }
            /*=============   LIRRY  ================*/
            spokestackConfig?.vadMode = VADMode.Permissive; //Lirry needs to confirm.
            spokestackConfig?.vadFallDelay = 800; //Lirry
            spokestackConfig?.wakeActiveMin = 2000; //Lirry
            spokestackConfig?.wakeThreshold = 0.5; //Lirry
            
        } else {
            print("[AppDelegate] Spokestack Config failed to setup.")
        }
    }
    func configureMSCognition() -> Void {
        /*============= MS COGNITIVE ===========*/
        msConfig = try! SPXSpeechConfiguration.init(subscription: "8a490f415de745bd86b0ba8edb8b1e6e", region: "westeurope")
        synthesizer = try! SPXSpeechSynthesizer(msConfig!);
    }
    func setupSystem() -> Void {
         /*============ PIPELINE SETUP =============*/
         let context = SpeechContext(spokestackConfig!);
         let spokestackController = SpokestackController.init();
         let vad = WebRTCVAD(spokestackConfig!, context: context);
         let tfLiteWakewordRecognizer = TFLiteKeywordRecognizer(spokestackConfig!, context: context)
         let spokeSpeech = SpokestackSpeechRecognizer(spokestackConfig!, context: context)
         let noteProcessor = NoteProcessor(_configuration: spokestackConfig!)
         elementaPipeline = SpeechPipeline.init(configuration: spokestackConfig!,
                                 listeners: [spokestackController],
                                 stages: [vad, tfLiteWakewordRecognizer, spokeSpeech, noteProcessor],
                                 context: SpeechContext(spokestackConfig!));
         nluManager = try! NLUTensorflow([spokestackController], configuration: spokestackConfig!);
         spokestackController.setNLU(nlu: nluManager!);
    }
}
