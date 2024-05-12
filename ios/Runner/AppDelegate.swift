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

    
    /*==================== ELEMENTA =======================*/
    private var transcriptionResult : FlutterResult? = nil;
    private var labOperatorMode : Bool = false
    private var noProtocolMode : Bool = false
    private var luisAppID : String = "";
    private var catchWakeword : Bool  = false
    private var intentOverride : Bool = false
    /*=====================================================*/
    //Updates Flutter UI with the note transcription
    var noteTranscribed = "emptyAudioFilePath" {
        didSet {
            DispatchQueue.main.async {
                activityChannel?.invokeMethod("updateTranscript", arguments: ["description":self.transcribeNote, "audioFile": self.noteTranscribed])
            }
        }
    }
    
    private var noteQuery = false;    
  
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
      GeneratedPluginRegistrant.register(withRegistry: self)
    
       
    super.application(application, didFinishLaunchingWithOptions: launchOptions)
    return true;
  }
    /*============================== ACTIVITY CHANNEL API ==========================*/
 
    /* Main Activity Communicator */
    func platformHandler(call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "isInternetAvailable":
            isInternetAvailable = call.arguments as! Bool;
            break;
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
                        if let timer = self?.timer {
                                timer.invalidate()
                                self?.timer = nil
                            }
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
    
    private func throwableFunction(str: String) throws {
        throw RuntimeError(str)
    }

    var noteRecognizer : SPXSpeechRecognizer? = nil
    private func transcribeNote(audioPath: URL, flutterResult: @escaping FlutterResult) -> Void {
        guard let audioConfig = SPXAudioConfiguration(wavFileInput: audioPath.path) else { print("Error during getText audioConfig ini"); return};
        do {
            var concatTranscription : String = ""
            print("Transcribing Note Audio File..");
            noteRecognizer = try SPXSpeechRecognizer(speechConfiguration: speechRecognitionConfig!, audioConfiguration: audioConfig);
            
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
   /* private func handleSpeechStart(recognizer: SPXRecognizer, eventArgs: SPXRecognitionEventArgs){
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
    }*/
    
    private func handleRecognized(recognizer: SPXSpeechRecognizer, eventArgs: SPXSpeechRecognitionEventArgs){
        print("Recognized utterance: \(String(describing: eventArgs.result.text))")
        currentNoteTranscriptConcat += (eventArgs.result.text)!;
    }

    /* Callback function for Azure MICROPHONE ASR
     * Notifies all observers of Note Transcript Completion.*/
    private func handleASRResult(result: SPXSpeechRecognitionResult) -> Void {
        guard let transcript = result.text else { print("Error during Microphone ASR Result handling"); return}
        print("[AppDelegate (Thread: " + Thread.current.description + "] Recieved Microphone text from ASR Recognizer: " + transcript.description);
    }
    
    func callLuisAPI(query: String) {
        var input : Dictionary<String, Any> = [:]
        input["query"] = query
        input["luisAppID"] = luisAppID
        DispatchQueue.main.async {
            activityChannel?.invokeMethod("predictLUIS", arguments: input, result: {
                (result:Any?) ->  () in
                print("Got LUIS prediction response")
                print(result);
                if let object = result as? Dictionary<String, Any>{
                    let intent = object["intent"] as! String
                    let number = object["number"] as? Int
                    let secondNumber: Int? = object["secondNumber"] as? Int
                    self.handleIntentRecognized(intentID: intent, number: number, secondNumber: secondNumber);
                }
            });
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
    
    public func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: Error?) {
        print("[AudioManager] Encountered error during decoding: " + error!.localizedDescription);
    }
    
    func handleReq(bool: Bool) -> Void {
        if(!bool){
            notifyClient(toast: "Cannot operate without permissions.")
        }
    }
    
}
