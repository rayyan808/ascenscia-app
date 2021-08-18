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
    private let spokestackController : SpokestackController;
    public var spokestack : Spokestack;
    private var spokestackConfig: SpeechConfiguration;
    private var elementaPipeline: SpeechPipeline;
    private var nluManager: NLUTensorflow;
    /*================= MS COGNITIVE ==================*/
    private var synthesizer: SPXSpeechSynthesizer;
    private var msConfig: SPXSpeechConfiguration;
    /*================= APPLICATION ===================*/
    //private var ttsThread: Thread;
    override init() {
        super.init();
        /*============= APPLICATION ============*/
        //ttsThread = Thread(target: self, selector: speakTTS, object: nil);
        /*============= MS COGNITIVE ===========*/
        msConfig = try! SPXSpeechConfiguration.init(subscription: "8a490f415de745bd86b0ba8edb8b1e6e", region: "westeurope")
        synthesizer = try! SPXSpeechSynthesizer(msConfig);
        /*============= SPOKESTACK =============*/
        spokestackConfig.automaticallyClassifyTranscript = false;
        spokestackConfig.apiId = "c1fd452b-ab0c-4054-9799-c8346a585747";
        spokestackConfig.apiSecret = "5EF470011DD0461B55E73525A0299648B16E65649C7FA20CF433B0E0CDF7AF89";
        /*============= Wakeword ==============*/
        spokestackConfig.detectModelPath =  "$cacheDir/detect.tflite";
        spokestackConfig.filterModelPath =  "$cacheDir/filter.tflite";
        spokestackConfig.encodeModelPath =  "$cacheDir/encode.tflite";
        /*=============   NLU    ================*/
        spokestackConfig.nluModelPath =  "$cacheDir/nlu.tflite";
        spokestackConfig.nluModelMetadataPath =  "$cacheDir/nlu.json"
        spokestackConfig.nluVocabularyPath =  "$cacheDir/vocab.txt";
        /*=============   LIRRY  ================*/
        spokestackConfig.vadMode = VADMode.Permissive; //Lirry needs to confirm.
        spokestackConfig.vadFallDelay = 800; //Lirry
        spokestackConfig.wakeActiveMin = 2000; //Lirry
        spokestackConfig.wakeThreshold = 0.5; //Lirry
        
        /*============ AZURE SPEECH ===============*/
        spokestackConfig.setValue("azure-api-key", forKey: "8a490f415de745bd86b0ba8edb8b1e6e");
        spokestackConfig.setValue("azure-region", forKey: "westeurope");
        spokestackConfig.setValue("locale", forKey: "en-US")
        /*============ PIPELINE SETUP =============*/
        let context = SpeechContext(spokestackConfig);
        spokestackController = SpokestackController.init();
        let vad = WebRTCVAD(spokestackConfig, context: context);
        let tfLiteWakewordRecognizer = TFLiteKeywordRecognizer(spokestackConfig, context: context)
        let spokeSpeech = SpokestackSpeechRecognizer(spokestackConfig, context: context)
        let noteProcessor = NoteProcessor(_configuration: spokestackConfig)
        elementaPipeline = SpeechPipeline.init(configuration: spokestackConfig,
                                listeners: [spokestackController],
                                stages: [vad, tfLiteWakewordRecognizer, spokeSpeech, noteProcessor],
                                context: SpeechContext(spokestackConfig));
        nluManager = try! NLUTensorflow([spokestackController], configuration: spokestackConfig);
        //spokestackController.setNLU(nlu: nluManager);
    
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
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
    /*============================== ACTIVITY CHANNEL API ==========================*/
    func activityHandler(call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "iniSpokestack":
            print("iniSpokestack not implemented.");
            elementaPipeline.start();
            break;
        case "startSpokestack":
            print("[AppDelegate] Starting Spokestack.");
            elementaPipeline.start();
            break;
        case "closeSpokestack":
            print("[AppDelegate] Closing Spokestack.");
            elementaPipeline.stop();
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
                self.elementaPipeline.deactivate();
                self.elementaPipeline.stop();
                try! self.synthesizer.speakText(call.arguments as! String);
                self.elementaPipeline.start();
            }
            break;
        default:
            print("Method not implemented. ")
        }
    }
}
