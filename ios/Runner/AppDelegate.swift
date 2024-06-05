import UIKit
import Flutter
import AVFoundation
import MicrosoftCognitiveServicesSpeech
import Firebase ///Not sure if native implementation needed?
import Network
@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
    /*==============     PLATFORM CONFIGURATIONS     ==================*/
    private var silenceWindowLimit : Float = 2.0;
    private var lowPassThreshold : Double = 0.05;
    private var transcriptionResult : FlutterResult? = nil;
    private var catchWakeword : Bool  = false
    private var noteQuery = false;
    private var voiceSystem : VoiceSystem? = nil
    private var protocolMode: ProtocolMode? = nil
    private var tableMode: TableMode? = nil
    private var audioSystem: AudioSystem? = nil
    private var flutterUIChannel : UIFlutterChannel? = nil
    
    
    override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        FirebaseApp.configure()
            
            //audioSession = AVAudioSession.sharedInstance()
        /*=============================== API CHANNELS ==================================*/
        let controller : FlutterViewController = window?.rootViewController as! FlutterViewController
        let uiChannel = FlutterMethodChannel(name: "ascenscia.api/UI",
                                               binaryMessenger: controller.binaryMessenger);
        flutterUIChannel = UIFlutterChannel(channel: uiChannel)
        
        let voiceChannel = FlutterMethodChannel(name: "ascenscia.api/voice",
                                               binaryMessenger: controller.binaryMessenger);
        voiceChannel.setMethodCallHandler(voiceSystem?.methodChannelHandler)
        
        platformChannel = FlutterMethodChannel(name: "ascenscia.api/platform",
                                               binaryMessenger: controller.binaryMessenger);
        platformChannel?.setMethodCallHandler(platformHandler)
        
        let audioChannel = FlutterMethodChannel(name: "ascenscia.api/audio",
                                               binaryMessenger: controller.binaryMessenger);
        let audioSystem = AudioSystem(audioChannel: audioChannel)
        audioChannel.setMethodCallHandler(audioSystem.methodChannelHandler)
        
        voiceSystem = VoiceSystem(methodChannel: voiceChannel, flutterUIChannel: flutterUIChannel!, audioSystem: audioSystem)
        
        let protocolChannel = FlutterMethodChannel(name: "ascenscia.api/protocol",
                                               binaryMessenger: controller.binaryMessenger);
             GeneratedPluginRegistrant.register(with: self)
        protocolMode = try! ProtocolMode(voiceSystem: voiceSystem!, audioSystem: audioSystem, methodChannel: protocolChannel, flutterUIChannel: flutterUIChannel!)
        protocolChannel.setMethodCallHandler(protocolMode?.methodChannelHandler)
        
        let tableChannel = FlutterMethodChannel(name: "ascenscia.api/table",
                                               binaryMessenger: controller.binaryMessenger);
             GeneratedPluginRegistrant.register(with: self)
        tableMode = TableMode(voiceSystem: voiceSystem!, audioSystem: audioSystem, methodChannel: tableChannel, flutterUIChannel: flutterUIChannel!)
        super.application(application, didFinishLaunchingWithOptions: launchOptions)
        do {
            //try audioSession.automaticallyConfiguresApplicationAudioSession = false
            try AVAudioSession.sharedInstance().setCategory(AVAudioSession.Category.playAndRecord, mode: AVAudioSession.Mode.default,
                                         options: [AVAudioSession.CategoryOptions.defaultToSpeaker,
                                                   AVAudioSession.CategoryOptions.duckOthers,
                                                   AVAudioSession.CategoryOptions.mixWithOthers,
                                            AVAudioSession.CategoryOptions.allowBluetooth, AVAudioSession.CategoryOptions.allowAirPlay])
            
            try AVAudioSession.sharedInstance().setActive(true, options: AVAudioSession.SetActiveOptions.notifyOthersOnDeactivation)
            
        } catch let error as NSError {
            print("Error during AudioSession setup:" + error.localizedDescription)
        }
        return true;
    }
 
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
            
        case "startProtocolMode":
            print("Start Protocol Mode called")
            if let args = call.arguments as? Dictionary<String, Any>,
                let luisAppID = args["luisAppID"] as? String,
            let currentLanguage = args["currentLanguage"] as? String {
                    print("[Voice System] Calling Pipeline with: " + currentLanguage + "and App ID: " + luisAppID)
                voiceSystem?.togglePipeline(true, currentLanguage: currentLanguage, luisAppID: luisAppID, audioCallback: protocolMode!.audioPlayerDidFinishPlaying, synthesisCallback: protocolMode!.synthesisCompletedEventHandler, speechCallback: protocolMode!.speechRecognitionHandler, intentCallback: protocolMode!.handleIntentSpeechRecognized)
                }
            break;
        case "stopProtocolMode":
            print("Stop Protocol Mode called..")
            if let args = call.arguments as? Dictionary<String, Any>,
                let luisAppID = args["luisAppID"] as? String,
            let currentLanguage = args["currentLanguage"] as? String {
                voiceSystem?.togglePipeline(false, currentLanguage: currentLanguage, luisAppID: luisAppID, audioCallback: protocolMode!.audioPlayerDidFinishPlaying, synthesisCallback: protocolMode!.synthesisCompletedEventHandler, speechCallback: protocolMode!.speechRecognitionHandler, intentCallback: protocolMode!.handleIntentSpeechRecognized)
                }
            break;
        case "startTableMode":
            print("Start Table Mode called..")
            if let args = call.arguments as? Dictionary<String, Any>,
                let luisAppID = args["luisAppID"] as? String,
            let currentLanguage = args["currentLanguage"] as? String {
                voiceSystem?.togglePipeline(true, currentLanguage: currentLanguage, luisAppID: luisAppID, audioCallback: tableMode!.audioPlayerDidFinishPlaying, synthesisCallback: tableMode!.synthesisCompletedEventHandler, speechCallback: tableMode!.speechRecognitionHandler, intentCallback: tableMode!.handleIntentSpeechRecognized)
                }
            break;
        case "stopTableMode":
            print("Stop Table Mode called..")
            if let args = call.arguments as? Dictionary<String, Any>,
                let luisAppID = args["luisAppID"] as? String,
            let currentLanguage = args["currentLanguage"] as? String {
                voiceSystem?.togglePipeline(false, currentLanguage: currentLanguage, luisAppID: luisAppID, audioCallback: tableMode!.audioPlayerDidFinishPlaying, synthesisCallback: tableMode!.synthesisCompletedEventHandler, speechCallback: tableMode!.speechRecognitionHandler, intentCallback: tableMode!.handleIntentSpeechRecognized)
                }
            break;
        default:
            break;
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
                self.flutterUIChannel?.notifyClient(toast: "Mic permissions needed.");
            }
        }
        AVCaptureDevice.requestAccess(for: .audio, completionHandler: handleReq)
    }
    
    public func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: Error?) {
        print("[AudioManager] Encountered error during decoding: " + error!.localizedDescription);
    }
    
    func handleReq(bool: Bool) -> Void {
        if(!bool){
            self.flutterUIChannel?.notifyClient(toast: "Cannot operate without permissions.")
        }
    }
    
    private func throwableFunction(str: String) throws {
        throw RuntimeError(str)
    }
    
    /*
     THESE OBSERVERS SHOULD BE REMOVED AFTER PR SELF-REVIEW
    private func notifyFlutter_Transcription(result: @escaping FlutterResult, transcription: String, audioPath: String){
        result(["description":transcription, "audioFile":audioPath])
    }

    /* Callback function for Azure MICROPHONE ASR
     * Notifies all observers of Note Transcript Completion.*/
    private func handleASRResult(result: SPXSpeechRecognitionResult) -> Void {
        guard let transcript = result.text else { print("Error during Microphone ASR Result handling"); return}
        print("[AppDelegate (Thread: " + Thread.current.description + "] Recieved Microphone text from ASR Recognizer: " + transcript.description);
    }
    */
    
}
