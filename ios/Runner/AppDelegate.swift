import UIKit
import Flutter
import Spokestack
import AVFoundation

protocol noteObserver {
    var makingNote = false;
    var 
}
@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
    public let spokestack = SpokestackBuilder()
                    /*============= Wakeword ==============*/
                    .setProperty("wake-detect-path", "$cacheDir/detect.tflite")
                    .setProperty("wake-encode-path", "$cacheDir/encode.tflite")
                    .setProperty("wake-filter-path", "$cacheDir/filter.tflite")
                    /*============= NLU     ================*/
                    .setProperty("nlu-model-path", "$cacheDir/nlu.tflite")
                    .setProperty("nlu-metadata-path", "$cacheDir/nlu.json")
                    .setProperty("wordpiece-vocab-path", "$cacheDir/vocab.txt")
                    /*============= SPOKESTACK =============*/
                    .setProperty("spokestack-id", "c1fd452b-ab0c-4054-9799-c8346a585747")
                    .setProperty("spokestack-secret", "5EF470011DD0461B55E73525A0299648B16E65649C7FA20CF433B0E0CDF7AF89")
                    .setProperty("trace-level", "0")
                    .setProperty("sample-log-path", this.getExternalFilesDir(null)?.getAbsolutePath())
                    .addListener(SpokestackController)
                    .withoutAutoClassification()
                    /*============ AZURE SPEECH ===============*/
                    .setProperty("azure-api-key", "8a490f415de745bd86b0ba8edb8b1e6e")
                    .setProperty("azure-region", "westeurope")
                    .setProperty("locale", "en-US")
                    //.setProperty("ans-policy", "aggressive")
                    .setProperty("vad-mode", "aggressive")
                    .setProperty("vad-fall-delay", 800)
                    .setProperty("wake-threshold", 0.5)
                    //.setProperty("pre-emphasis", 0.97)
                    .setProperty("wake-active-min", 2000)
                    .withoutTts()
                    /*============ CUSTOM PIPELINE REF =============*/
                    .usePipelineProfile(SpeechPipeline(configuration: <#T##SpeechConfiguration#>, listeners: [SpokestackController], stages: [WebRTCVAD, TFLiteWakewordRecognizer, DispatchTimeoutResult, SpokestackSpeechRecognizer], context: <#T##SpeechContext#>)) //iOS docs state 'use' prefix in contrast to 'with' on android
                    .addDelegate(SpokestackController)
                    .build()
    
    
    
    
    /* ON CREATION */
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    /*=============================== API CHANNELS ==================================*/
    let controller : FlutterViewController = window?.rootViewController as! FlutterViewController
    let activityChannel = FlutterMethodChannel(name: "elementa.api/spokestack",
                                              binaryMessenger: controller.binaryMessenger)
    activityChannel.setMethodCallHandler(activityHandler)

    let audioSession = AVAudioSession.sharedInstance()
        do {
            if #available(iOS 10.0, *) {
                try audioSession.setCategory(AVAudioSession.Category.playAndRecord, mode: AVAudioSession.Mode.default,
                                             options: [AVAudioSession.CategoryOptions.defaultToSpeaker, AVAudioSession.CategoryOptions.allowBluetooth, AVAudioSession.CategoryOptions.allowAirPlay])
            } else {
                // Fallback on earlier versions
            }
            try audioSession.setActive(true)
        } catch let error as NSError {
            print("Error during AudioSession boot-up: " + error.description)
        }

    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
    func activityHandler(call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "iniSpokestack":
            print("iniSpokestack not implemented.")
        default:
            print("Method not implemented. ")
        }
    }
}
