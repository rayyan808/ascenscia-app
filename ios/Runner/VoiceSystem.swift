import UIKit
import Flutter
import AVFoundation
import MicrosoftCognitiveServicesSpeech
import Network

class VoiceSystem {
    var voiceSystemChannel: FlutterMethodChannel? = nil;
    var flutterUIChannel : UIFlutterChannel;
    var audioSystem: AudioSystem;
    var voiceActivityDetector : VoiceActivityDetector? = nil
    var voiceSystemConfig : VoiceSystemConfig =  VoiceSystemConfig()
    var voiceChannel: FlutterMethodChannel;
    var audioQueueRecorder : AudioQueueRecorder? = nil;
    var isInternetAvailable: Bool = true
    var listeningForWakeword = false;
    var makingNote = false;
    var playingNote = false;
    var noteProcessSpeaker: String = "";
    var noteProcessLanguage: String = "";
    var noteTakingProcess = 0;
    
    var ttsActive : Bool = false
    var lastSpoken = "";
    var intentOverride : Bool = false
    
    /*================= AZURE SDK ====================*/
    var stopTTSRecognizer: SPXKeywordRecognizer? = nil;
    var stopNoteRecognizer: SPXKeywordRecognizer? = nil;
    var noteRecognizer : SPXSpeechRecognizer? = nil
    var speechRecognizer : SPXSpeechRecognizer? = nil
    var stopNoteModel: SPXKeywordRecognitionModel? = nil;
    var stopTTSModel: SPXKeywordRecognitionModel? = nil;
    
    var connectionStatus: Bool = true
    private var transcriptionResult : FlutterResult? = nil;
    var luisAppID : String = "";
    
    //Voice System Interface Variables
    var catchWakeword : Bool  = false
    var playBleep = PipelineState.listenForWakeword;
    var healthyCancel = true
    private var listeningForIntent = false
    var voiceAssistantMode : String = "protocolMode";
    
    /*========= AZURE SDK CONFIG  =========*/
    var speechRecognitionConfig : SPXSpeechConfiguration?;
    var speechSynthesisConfig : SPXSpeechConfiguration?;
    var synthesisCompletedEventHandler: ((SPXSpeechSynthesizer, SPXSpeechSynthesisEventArgs) -> ())? = nil
    var audioPlayerDidFinishPlaying: ((AVAudioPlayer, Bool) -> ())? = nil
    var audioConfiguration: SPXAudioConfiguration? = nil;
    
    /*========= AZURE PROCESSORS =========*/
    var wakewordRecognizer: SPXKeywordRecognizer? = nil;
    var intentRecognizer: SPXSpeechRecognizer? = nil;
    var synthesizer: SPXSpeechSynthesizer? = nil;
    var wakewordModel: SPXKeywordRecognitionModel? = nil;
    
    /*========= AZURE CLOUD CONFIGURATIONS ========*/
    var azureTTSEndpoint : String = "";
    var azureSTTEndpoint : String = "";
    var onPremiseMode : Bool = false;
    var subscriptionKey : String = "";
    var region : String = "";
    
    required init(methodChannel: FlutterMethodChannel, flutterUIChannel: UIFlutterChannel, audioSystem: AudioSystem) {
        print("[Voice System] INIT CALLED")
        self.flutterUIChannel = flutterUIChannel
        self.voiceChannel = methodChannel
        self.audioSystem = audioSystem
        self.voiceChannel.setMethodCallHandler(methodChannelHandler)
        
        
        print("Loading AudioQueueRecorder")
        try! loadAudioQueueRecorder()
        
        NotificationCenter.default.addObserver(self, selector: #selector(requestVADResponse(_:)), name: .audioBufferNotification, object: nil);        NotificationCenter.default.addObserver(self, selector: #selector(observeNoteAudio(_:)), name: .audioPathNotification, object: nil);
        NotificationCenter.default.addObserver(self, selector: #selector(observeNoteTranscribe(_:)), name: .audioRecordedNotification, object: nil);
        
    }
    
    /* Recieve notifications when system wishes to pause*/
    @objc
    func startPipeline(result: @escaping FlutterResult, luisAppID: String, audioCallback: @escaping (AVAudioPlayer, Bool) -> (), synthesisCallback: @escaping (SPXSpeechSynthesizer, SPXSpeechSynthesisEventArgs) -> ()) -> Void {
            print("Loading Azure Resources....")
            synthesisCompletedEventHandler = synthesisCallback
            audioPlayerDidFinishPlaying = audioCallback
            try! _loadAzureResources()
            //speechRecognitionConfig?.enableAudioLogging();
            //speechRecognitionConfig?.endpointId = "abfa373528fe4205aaf3e60e8b1f8d16";
            speechRecognitionConfig!.speechRecognitionLanguage = voiceSystemConfig.VOICE_INPUT_LANGUAGE;
            audioConfiguration = SPXAudioConfiguration(microphone: nil)
            try! loadStopTTSRecognizer();
            try! loadStopNoteRecognizer();
            print("Turning on Wakeword, current val:" + listeningForWakeword.description);
            try! loadWakeword();
            try! loadIntentRecognizer(appID: luisAppID);
        
        return try! startWakeword(flutterResult: result);
    }
    
    @objc
    func stopPipeline(result: @escaping FlutterResult) -> Void {
        print("Turning off Wakeword, current val: " + listeningForWakeword.description);
        synthesisCompletedEventHandler = nil;
        audioPlayerDidFinishPlaying = nil;
        try! releaseAzure(result: result);
    }
    @objc
    func cancelWakeword(result: @escaping FlutterResult) -> Void {
        if(isInternetAvailable){
            try! wakewordRecognizer?.stopRecognitionAsync( {(bool: Bool,err: Error?) -> Void in
                if(!bool){
                    print("Error during release of Wakeword Recognizer: " + err!.localizedDescription);
                } else {
                    self.listeningForWakeword = false;
                    self.healthyCancel = true;
                    print("Stopped listening to WakeWord Recognizer.");
                }
                result(bool);
            });
        }
    }
        
    @objc
    func startWakeword(flutterResult: (@escaping FlutterResult)) throws -> Void {
        if(isInternetAvailable){
            if(playingNote == true){
                ///We cannot activate recognizer during playback. Re-try in a bit
               // perform(#selector(startWakeword), with: nil, afterDelay: 5)
                flutterUIChannel.notifyClient(toast: "Please wait for Note Audio to finish playback.")
            } else {
              if(listeningForWakeword == false){
                    listeningForWakeword = true;
                    do {
                        print("Listening for Wakeword..")
                        configureAudioSessionForRecording()
                        try self.wakewordRecognizer?.recognizeOnceAsync(self.wakewordActivated, keywordModel: self.wakewordModel!)
                        deactivateAudioSession()
                        flutterResult(true)
                        
                    } catch let error {
                        flutterResult(false)
                        throw RuntimeError(error.localizedDescription);
                    }
            } else {
            print("Error: Tried to activate wakeword when already listening..");
            }
            }
        } else {
            //@TODO: Play some Audio file saying "You do not have internet access"
            print("Attempting to Start Wakeword with no internet!");
        }
    }
    
    func recordAudio() {
        playBleep = PipelineState.recordAudio;
        print("Recording your note using the old Audio Queue Recorder system..");
        configureAudioSessionForRecording()
        try! loadAudioQueueRecorder()
        try! audioQueueRecorder?.prepare()
        audioQueueRecorder?.startRecord()
    }
    
    func recordShortSpeech(handler: @escaping (SPXSpeechRecognizer, SPXSpeechRecognitionEventArgs) -> ()){
        playBleep = PipelineState.listenForWakeword;
        configureAudioSessionForRecording()
        speechRecognizer = try! SPXSpeechRecognizer(speechConfiguration: speechRecognitionConfig!, audioConfiguration: audioConfiguration!)
        speechRecognizer?.addRecognizedEventHandler(handler)
        try! speechRecognizer?.recognizeOnce()
    }
    
    func listenForIntents(handler: @escaping (SPXSpeechRecognitionResult) -> ()){
        print("Listening for Intents..");
        configureAudioSessionForRecording()
        ///Assure that wakeword is not activated during our intent recog
        listeningForWakeword = false
        listeningForIntent = true
        try! startIntentRecognizer(intentHandler: handler)
    }
    
    private func startIntentRecognizer(intentHandler: @escaping (SPXSpeechRecognitionResult) -> Void) throws {
        print("starting intent recognizer");
        do {
            try intentRecognizer!.recognizeOnceAsync(intentHandler);
        } catch let error {
            throw RuntimeError(error.localizedDescription)
        }
    }
    
    private func loadAudioQueueRecorder() throws -> Void {
        audioQueueRecorder = AudioQueueRecorder()
        print("Preparing Audio Queue...")
        try audioQueueRecorder!.prepareQueue()
        print("Setting up Audio Queue Buffers..")
        try audioQueueRecorder!.setupBuffer()
    }
    func loadStopNoteRecognizer() throws -> Void {
        do {
            let str = STOP_NOTE_MODEL.components(separatedBy: ".")[0]
            let model = URL(fileURLWithPath:Bundle.main.path(forResource: str, ofType: "table")!);
            stopNoteModel = try SPXKeywordRecognitionModel(fromFile: model.path);
            stopNoteRecognizer = try SPXKeywordRecognizer(audioConfiguration!);
        } catch let error{
            throw RuntimeError("Error during Stop Note Recognizer Note: " + error.localizedDescription)
        }
    }
    func allocateVAD() -> Void {
        voiceActivityDetector = VoiceActivityDetector(sampleRate: Int(SAMPLE_RATE), agressiveness: VAD_AGGRESSION_MAP[VAD_AGGRESSION]!)!
        
    }
    func deallocateVAD() -> Void {
        voiceActivityDetector = nil
    }
    
    /*============== WAKEWORD MANAGEMENT ============ */
    private func wakewordActivated(wakewordResult: SPXKeywordRecognitionResult) -> Void {
        
        switch wakewordResult.reason {
        case SPXResultReason.canceled:
            print("Wakeword successfully cancelled");
            break;
        case SPXResultReason.recognizedKeyword:
            if(listeningForWakeword == true && ttsActive == false){
                if(connectionStatus){
                    print("Wakeword Activated.");
                    listeningForWakeword = false;
                    print("voiceassistant mode");
                    print(voiceAssistantMode);
                    if(voiceAssistantMode == "tableMode"){
                        flutterUIChannel.updateSpinnerTable(value: true);
                    } else {
                        flutterUIChannel.updateSpinner(value: true);
                    }
                    
                    //speakText(inputText: "How can I help?");
                    triggerIntentRecognition();
                } else {
                    if(voiceAssistantMode == "tableMode"){
                        flutterUIChannel.updateSpinnerTable(value: false);
                    } else {
                        flutterUIChannel.updateSpinner(value: false);
                    }
                    
                }
            }
            break;
        default:
            print("Wakeword Recognizer recieved uncaught SPXResultReason.");
        }
        _reloadWakewordRecognizer()
    }
    //Triggers Intent Recognition Cycle
    func triggerIntentRecognition(){
        playBleep = PipelineState.listenForIntent; //Invoke intent listening after finish
        audioSystem.playBleep(positive: true, callback: audioPlayerDidFinishPlaying!)
    }
    
    
    private func releaseAzure(result: @escaping FlutterResult) throws -> Void {
        listeningForWakeword = false;
        print("Stopping All Recognizers and Synthesizers..");
        do {
            
            try! synthesizer?.stopSpeaking();
            try! intentRecognizer?.stopContinuousRecognition()
            try! speechRecognizer?.stopContinuousRecognition()
            try! noteRecognizer?.stopContinuousRecognition()
            try wakewordRecognizer?.stopRecognitionAsync( {(bool: Bool,err: Error?) -> Void in
                if(!bool){
                    print("Error during release of Wakeword Recognizer: " + err!.localizedDescription);
                    result(false)
                } else {
                    self.listeningForWakeword = false;
                    self.healthyCancel = true;
                    print("Stopped listening to WakeWord Recognizer.");
                    try! self.stopNoteRecognizer?.stopRecognitionAsync({(bool: Bool,err: Error?) -> Void in
                        if(!bool){
                            print("Error during release of StopNote Recognizer: " + err!.localizedDescription);
                            result(false)
                        } else {
                            print("Stopped listening to StopNote Recognizer.");
                            try! self.stopTTSRecognizer?.stopRecognitionAsync({(bool: Bool,err: Error?) -> Void in
                                if(!bool){
                                    print("Error during release of TTS Recognizer: " + err!.localizedDescription);
                                } else {
                                    print("Stopped listening to TTS Recognizer.");
                                    result(true)
                                }
                            })
                        }
                    })
                }
            });
           
            listeningForIntent = false
        } catch let error {
            result(false)
            throw RuntimeError("Error during release of Azure resources..: " + error.localizedDescription);
        }
    }
    
    func speakText(inputText: String) {
        configureAudioSessionForPlayback()
        toggleTTSActive(v: true)
        lastSpoken = inputText;
        speechSynthesisConfig!.speechSynthesisLanguage = voiceSystemConfig.CURRENT_TTS_LANGUAGE;
        speechSynthesisConfig!.speechSynthesisVoiceName = voiceSystemConfig.TTS_SPEAKER;
        synthesizer = try! SPXSpeechSynthesizer(speechSynthesisConfig!);
        synthesizer?.addSynthesisCompletedEventHandler(synthesisCompletedEventHandler!);
        print(voiceSystemConfig.CURRENT_TTS_LANGUAGE)
        print(voiceSystemConfig.TTS_SPEAKER)
           
        try! self.stopTTSRecognizer?.recognizeOnceAsync(self.stopTTSInvoked, keywordModel: self.stopTTSModel!);
        print("Stop TTS Recognizer started");
        print("startSpeakingText: " + inputText);
        let result = try! self.synthesizer?.startSpeakingText(inputText)
        if result!.reason == SPXResultReason.canceled
        {
            let cancellationDetails = try! SPXSpeechSynthesisCancellationDetails(fromCanceledSynthesisResult: result!)
            print("cancelled, detail: \(cancellationDetails.errorDetails!) ")
        }
    }
    
    func speakTextSSML(ssmlText: String, rawText: String){
        print("[VoiceSystem] Speaking: " + rawText);
        configureAudioSessionForPlayback()
        toggleTTSActive(v: true)
        lastSpoken = rawText;
        speechSynthesisConfig!.speechSynthesisLanguage = voiceSystemConfig.CURRENT_SSML_LANGUAGE
        print(voiceSystemConfig.CURRENT_SSML_LANGUAGE)
        synthesizer = try! SPXSpeechSynthesizer(speechSynthesisConfig!);
        synthesizer?.addSynthesisCompletedEventHandler(synthesisCompletedEventHandler!);
        
        synthesizer?.addSynthesisCanceledEventHandler({(_,eventArgs: SPXSpeechSynthesisEventArgs) -> () in
            print("SSML Failed!")
            let cancellationDetails = try! SPXSpeechSynthesisCancellationDetails(fromCanceledSynthesisResult: eventArgs.result)
            print("cancelled, detail: \(cancellationDetails.errorDetails!) ")
            print("Error Code: \(cancellationDetails.errorCode)")
            self.speakText(inputText: rawText)
        })
        try! self.stopTTSRecognizer?.recognizeOnceAsync(self.stopTTSInvoked, keywordModel: self.stopTTSModel!);
        print("Stop TTS Recognizer started");
        try! self.synthesizer?.startSpeakingSsml(ssmlText)
     
    }

    func configureAudioSessionForPlayback() {
        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.playAndRecord, mode: .default, options: [.duckOthers,.allowBluetooth, .defaultToSpeaker])
            
            try audioSession.overrideOutputAudioPort(.speaker)
            
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
        } catch let error as NSError {
            print("Error during AudioSession setup for playback: \(error.localizedDescription)")
        }
    }

    func configureAudioSessionForRecording() {
        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.playAndRecord, mode: .default, options: [ .mixWithOthers, .defaultToSpeaker, .allowBluetooth])
            
            
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
        } catch let error as NSError {
            print("Error during AudioSession setup for recording: \(error.localizedDescription)")
        }
    }

    func stopTTSInvoked(result: SPXKeywordRecognitionResult) -> Void {
       
       switch result.reason {
       case SPXResultReason.canceled:
           print("Stop TTS recognizer shutting down..");
           break;
       case SPXResultReason.recognizedKeyword:
           print("Recognized Stop TTS");
           try! self.synthesizer!.stopSpeaking();
       default:
           return;
       }
           
   }
    
    func prepareNoteTaking(language: String){
        print("[Voice System] Preparing Make a Note");
        allocateVAD()
        flutterUIChannel.updateStopNoteButton(value: true)
        makingNote = true
        noteProcessSpeaker = voiceSystemConfig.TTS_SPEAKER
        noteProcessLanguage = language
    }
    
    func stopNoteInvoked(result: SPXKeywordRecognitionResult) -> Void {
       
       switch result.reason {
       case SPXResultReason.canceled:
           print("Stop Note recognizer shutting down..");
           break;
       case SPXResultReason.recognizedKeyword:
           print("Recognized Stop Note");
           audioQueueRecorder!.stopRecord();
           print("Stopping Stop Note Recognizer..")
           try! self.stopNoteRecognizer?.stopRecognitionAsync({(bool: Bool,err: Error?) -> Void in
               if(bool){
                   print("Stop Note Recognizer stopped successfully.")
               } else {
                   print("Stop Note Recognizer FAILED to stop")
                   print(err ?? "Error object is null")
                   print(err?.localizedDescription ?? "Stop Note Recognition error has no localized description")
               }
            })
       default:
           return;
       }
           
   }
    func overrideIntent(callback: @escaping (AVAudioPlayer, Bool) -> ()){
        intentOverride = false
        playBleep = PipelineState.listenForWakeword;
        print("Playing Negative Beep..");
        
        audioSystem.playBleep(positive: false, callback: callback)
        lastSpoken = "";
    }
    
    
    func transcribeNote(audioPath: URL, flutterResult: @escaping FlutterResult) -> Void {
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
    
}
