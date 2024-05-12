import UIKit
import Flutter
import AVFoundation
import MicrosoftCognitiveServicesSpeech
import Firebase ///Not sure if native implementation needed?
import Network

class VoiceSystem {
    
    var voiceActivityDetector : VoiceActivityDetector? = nil
    var voiceSystemConfig : VoiceSystemConfig =  VoiceSystemConfig()
    private var audioQueueRecorder : AudioQueueRecorder? = nil;
    private var isInternetAvailable: Bool = true
    private var listeningForWakeword = false;
    var makingNote = false;
    private var playingNote = false;
    var noteProcessSpeaker: String;
    var noteProcessLanguage: String;
    private var noteTakingProcess = 0;
    
    private var ttsActive : Bool = false
    var lastSpoken = "";
    /*================= AZURE SDK ====================*/
    private var stopTTSRecognizer: SPXKeywordRecognizer? = nil;
    private var stopNoteRecognizer: SPXKeywordRecognizer? = nil;
    private var stopNoteModel: SPXKeywordRecognitionModel? = nil;
    private var stopTTSModel: SPXKeywordRecognitionModel? = nil;
    
    private var connectionStatus: Bool = true
    private var transcriptionResult : FlutterResult? = nil;
    private var labOperatorMode : Bool = false
    private var noProtocolMode : Bool = false
    private var luisAppID : String = "";
    
    //Voice System Interface Variables
    private var CURRENT_VOICE_SPEED : String = "+0"
    private var catchWakeword : Bool  = false
    private var intentOverride : Bool = false
    var playBleep = 0;
    private var healthyCancel = true
    private var listeningForIntent = false
    /*========= AZURE SDK CONFIG  =========*/
    private var speechRecognitionConfig : SPXSpeechConfiguration?;
    private var speechSynthesisConfig : SPXSpeechConfiguration?;
    private var audioConfiguration: SPXAudioConfiguration? = nil;
    /*========= AZURE PROCESSORS =========*/
    private var wakewordRecognizer: SPXKeywordRecognizer? = nil;
    private var intentRecognizer: SPXSpeechRecognizer? = nil;
    var synthesizer: SPXSpeechSynthesizer? = nil;
    private var wakewordModel: SPXKeywordRecognitionModel? = nil;
    /*========= AZURE CLOUD CONFIGURATIONS ========*/
    private lazy var azureTTSEndpoint : String = "";
    private lazy var azureSTTEndpoint : String = "";
    private lazy var onPremiseMode : Bool = false;
    private lazy var subscriptionKey : String = "";
    private lazy var region : String = "";
    /*=============== AVAudio Configs   ======================*/
    private lazy var audioSession: AVAudioSession? = nil;
    private lazy var positiveBeep: AVAudioPlayer? = nil;
    private lazy var negativeBeep: AVAudioPlayer? = nil;
    private lazy var notePlayer: AVAudioPlayer? = nil;
    
    var pipelineState: Bool = false
    
    init() {
        audioSession = AVAudioSession.sharedInstance()
        do {
            //try audioSession.automaticallyConfiguresApplicationAudioSession = false
            try audioSession?.setCategory(AVAudioSession.Category.playAndRecord, mode: AVAudioSession.Mode.default,
                                         options: [AVAudioSession.CategoryOptions.defaultToSpeaker,
                                                   AVAudioSession.CategoryOptions.duckOthers,
                                                   AVAudioSession.CategoryOptions.mixWithOthers,
                                            AVAudioSession.CategoryOptions.allowBluetooth, AVAudioSession.CategoryOptions.allowAirPlay])
            
            try audioSession?.setActive(true, options: AVAudioSession.SetActiveOptions.notifyOthersOnDeactivation)
            
        } catch let error as NSError {
            print("Error during AudioSession setup:" + error.localizedDescription)
        }
        
        try! _loadAssets()
        print("Loading AudioQueueRecorder")
        try! loadAudioQueueRecorder()
               /*============ OBSERVER INI ===========*/
        NotificationCenter.default.addObserver(self, selector: #selector(requestVADResponse(_:)), name: .audioBufferNotification, object: nil);        NotificationCenter.default.addObserver(self, selector: #selector(observeNoteAudio(_:)), name: .audioPathNotification, object: nil);
        NotificationCenter.default.addObserver(self, selector: #selector(observeNoteTranscribe(_:)), name: .audioRecordedNotification, object: nil);
    }
    /* Recieve notifications when system wishes to pause*/
    @objc
    func togglePipeline(_ pipelineToggle: Bool, currentLanguage: String, luisAppID: String, intentHandler: () -> Void) -> Void {
        if(pipelineToggle != pipelineState){
            pipelineState = pipelineToggle
            if(pipelineToggle){
                print("Loading Azure Resources....")
                try! loadAzureResources(currentLanguage: currentLanguage)
                //speechRecognitionConfig?.enableAudioLogging();
                //speechRecognitionConfig?.endpointId = "abfa373528fe4205aaf3e60e8b1f8d16";
                speechRecognitionConfig!.speechRecognitionLanguage = currentLanguage;
                audioConfiguration = SPXAudioConfiguration(microphone: nil);
                try! loadStopTTSRecognizer();
                try! loadStopNoteRecognizer();
                print("Turning on Wakeword, current val:" + listeningForWakeword.description);
                try! loadWakeword();
                try! startWakeword();
                try! loadIntentRecognizer(appID: luisAppID);
            } else {
            
                print("Turning off Wakeword, current val: " + listeningForWakeword.description);
                try! releaseAzure();
            }
        }
    }
    private func _loadAssets() throws -> Void {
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
    func loadWakeword() throws -> Void {
        do {
            let str = WAKEWORD_MODEL.components(separatedBy: ".")[0]
            let model = URL(fileURLWithPath:Bundle.main.path(forResource: str, ofType: "table")!);
            wakewordModel = try SPXKeywordRecognitionModel(fromFile: model.path);
            _reloadWakewordRecognizer()
        } catch let error{
            throw RuntimeError("Error during Wakeword Load: " + error.localizedDescription)
        }
    }
    
    func loadStopTTSRecognizer() throws -> Void {
        do {
            let str = STOP_TTS_MODEL.components(separatedBy: ".")[0]
            let model = URL(fileURLWithPath:Bundle.main.path(forResource: str, ofType: "table")!);
            stopTTSModel = try SPXKeywordRecognitionModel(fromFile: model.path);
            stopTTSRecognizer = try SPXKeywordRecognizer(audioConfiguration!);
        } catch let error{
            throw RuntimeError("Error during Stop TTS Recognizer Load: " + error.localizedDescription)
        }
    }
    func loadAzureResources(currentLanguage: String) throws -> Void {
            do {
                
                        /*========== AZURE LOGGING ============*/
                let documentsDirectoryPathString = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true).first!
                let documentsDirectoryPath = NSURL(string: documentsDirectoryPathString)!
                let sttLogFilePath = documentsDirectoryPath.appendingPathComponent("stt-log.log")
                let ttsLogFilePath = documentsDirectoryPath.appendingPathComponent("tts-log.log")
                let nluLogFilePath = documentsDirectoryPath.appendingPathComponent("nlu-log.log")
                let model = URL(fileURLWithPath:Bundle.main.path(forResource: "ascenscia", ofType: "table")!);
                wakewordModel = try SPXKeywordRecognitionModel(fromFile: model.path);
                if(onPremiseMode){
                    print("Spooling up Config with On Premise Configs")
                    speechRecognitionConfig = try SPXSpeechConfiguration.init(host: azureSTTEndpoint);
                    speechSynthesisConfig = try SPXSpeechConfiguration.init(host: azureTTSEndpoint);
                } else {

                    print("Spooling up Config with Cloud Config")
                    speechRecognitionConfig = try SPXSpeechConfiguration(subscription: subscriptionKey, region: region)
                    speechSynthesisConfig = try SPXSpeechConfiguration(subscription: subscriptionKey, region: region)
                }
                speechRecognitionConfig!.speechRecognitionLanguage = currentLanguage;
                self.speechRecognitionConfig!.setPropertyTo(sttLogFilePath!.absoluteString, by: SPXPropertyId.speechLogFilename)
                self.speechSynthesisConfig!.setPropertyTo(ttsLogFilePath!.absoluteString, by: SPXPropertyId.speechLogFilename)
            } catch let error {
                throw RuntimeError("Error during Azure Model and Configuration loading: " + error.localizedDescription)
            }
    }
    func loadIntentRecognizer(appID: String) throws -> Void {
        do {
            intentRecognizer = try SPXSpeechRecognizer(speechConfiguration: speechRecognitionConfig!, audioConfiguration: audioConfiguration!);
            if(labOperatorMode){
                    luisAppID = "b2c76734-0400-4dba-a53f-a4268d3c97bb";
            } else {
                    luisAppID = appID;
                    //luisAppID = LANGUAGE_APPIDS[CURRENT_LANGUAGE]!;
            }
        }
    }
    @objc
    func startWakeword() throws -> Void {
        if(isInternetAvailable){
            if(playingNote == true){
                ///We cannot activate recognizer during playback. Re-try in a bit
                /////FIX THISSSS
                //perform(#selector(startWakeword), with: nil, afterDelay: 5)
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
        } else {
            //@TODO: Play some Audio file saying "You do not have internet access"
            print("Attempting to Start Wakeword with no internet!");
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
        print("starting intent recognizer");
        do {
            try intentRecognizer!.recognizeOnceAsync(handleIntentSpeechRecognized);
        } catch let error {
            throw RuntimeError(error.localizedDescription)
        }
    }
    private func handleIntentSpeechRecognized(result: SPXSpeechRecognitionResult){
        print("Calling LUIS for utterance: \(String(describing: result.text))")
        if(result.text == ""){
            handleIntentRecognized(intentID: "", number: nil, secondNumber: nil)
        } else {
            callLuisAPI(query: result.text!);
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
    /*===================== ACTIVITY-UI PATTERN ========================*/
    private func updateSpinner(value: Bool){
     DispatchQueue.main.async {
                activityChannel?.invokeMethod("toggleSpinner", arguments: value);
            }
    }
    /*===================== ACTIVITY-UI PATTERN ========================*/
    
    /* Check if both assets have been sent to flutter, and call finalization "FinishNote" */
    func checkProcess() -> Void {
        if(noteTakingProcess == 2){
            noteTakingProcess = 0;
            
            self.speakText(inputText: "Your note was added.", speaker: noteProcessSpeaker, currentLanguage: noteProcessLanguage);
            print("Sending Transcript + Audio to Flutter...")
            DispatchQueue.main.async {
                activityChannel?.invokeMethod("finishNote", result: {(result) -> () in
                    print("Note has been sent to UI")
                });
            }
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
        if let x = result.text{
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
    /*============== WAKEWORD MANAGEMENT ============ */
    private func wakewordActivated(wakewordResult: SPXKeywordRecognitionResult) -> Void {
        
        switch wakewordResult.reason {
        case SPXResultReason.canceled:
            print("Wakeword was cancelled..");
            break;
        case SPXResultReason.recognizedKeyword:
            if(listeningForWakeword == true && ttsActive == false){
                if(connectionStatus){
                    print("Wakeword Activated.");
                    listeningForWakeword = false;
                    updateSpinner(value: true);
                    //speakText(inputText: "How can I help?");
                    triggerIntentRecognition();
                } else {
                    updateSpinner(value: false);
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
        playBleep = 1; //Invoke intent listening after finish
        playAudio(positiveBeep!);
    }
    func playAudio(_ audioPlayer: AVAudioPlayer){
        
        audioPlayer.play();
        if(playingNote){
            print("[AudioManager (Thread: " + Thread.current.description + "] Playing Note.. ");
        } else {
            print("[AudioManager (Thread: " + Thread.current.description + "] Playing Bleep.. ");
        }
        
    }
    private func _reloadWakewordRecognizer() {
        wakewordRecognizer = try! SPXKeywordRecognizer(self.audioConfiguration!);
        wakewordRecognizer?.addCanceledEventHandler(wakewordCancelled)
    }
    
    private func wakewordCancelled(recog: SPXKeywordRecognizer, eventArg: SPXKeywordRecognitionCanceledEventArgs) {
        
        listeningForWakeword = false;
        switch eventArg.reason {
        case SPXCancellationReason.error:
            print("Error during Wakeword Listen: " + eventArg.errorDetails!);
            try! startWakeword();
            break;
        case SPXCancellationReason.cancelledByUser:
            print("Wakeword Recognizer ended by User.");
            try! startWakeword();
            break;
        case SPXCancellationReason.endOfStream:
            print("Wakeword Recognizer read endOfStream.");
            if(!self.healthyCancel) {
                notifyClient(toast: "Error: Restarting Wakeword Engine..")
                try! startWakeword();
                healthyCancel = true;
            }
            break;
        default:
            print("wakewordCancelled default..restarting wakeword cycle")
            notifyClient(toast: "Error: Restarting Wakeword Engine..")
            try! startWakeword();
            break;
        }
    }
    private func releaseAzure() throws -> Void {
        listeningForWakeword = false;
        print("Stopping All Recognizers and Synthesizers..");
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
            try! intentRecognizer?.stopContinuousRecognition()
            listeningForIntent = false
            try! synthesizer?.stopSpeaking();
        } catch let error {
            throw RuntimeError("Error during release of Azure resources..: " + error.localizedDescription);
        }
    }
    func speakText(inputText: String, speaker: String, currentLanguage: String) {
        
        toggleTTSActive(v: true)
        lastSpoken = inputText;
        print("Speaking: " + inputText);
        speechSynthesisConfig!.speechSynthesisLanguage = currentLanguage;
        speechSynthesisConfig!.speechSynthesisVoiceName = speaker;
        synthesizer = try! SPXSpeechSynthesizer(speechSynthesisConfig!);
        synthesizer?.addSynthesisCompletedEventHandler(synthesisCompletedEventHandler);
        try! self.stopTTSRecognizer?.recognizeOnceAsync(self.stopTTSInvoked, keywordModel: self.stopTTSModel!);
        let result = try! self.synthesizer?.startSpeakingText(inputText)
        if result!.reason == SPXResultReason.canceled
        {
            let cancellationDetails = try! SPXSpeechSynthesisCancellationDetails(fromCanceledSynthesisResult: result!)
            print("cancelled, detail: \(cancellationDetails.errorDetails!) ")
        }
    }
    func speakTextSSML(ssmlText: String, rawText: String, language: String){
        print("[VoiceSystem] Speaking: " + rawText);
        toggleTTSActive(v: true)
        lastSpoken = rawText;
        speechSynthesisConfig!.speechSynthesisLanguage = language
        synthesizer = try! SPXSpeechSynthesizer(speechSynthesisConfig!);
        synthesizer?.addSynthesisCompletedEventHandler(synthesisCompletedEventHandler);
        
        try! self.stopTTSRecognizer?.recognizeOnceAsync(self.stopTTSInvoked, keywordModel: self.stopTTSModel!);
        let result = try! self.synthesizer?.startSpeakingSsml(ssmlText)
        if result!.reason == SPXResultReason.canceled
        {
            let cancellationDetails = try! SPXSpeechSynthesisCancellationDetails(fromCanceledSynthesisResult: result!)
            print("cancelled, detail: \(cancellationDetails.errorDetails!) ")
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
    
    func makeANote(speechText: String, speaker: String, language: String){
        print("[INTENT] Make a Note");
        allocateVAD()
        self.updateStopNoteButton(value: true)
        makingNote = true;
        noteProcessSpeaker = speaker
        noteProcessLanguage = language
        speakText(inputText: speechText, speaker: speaker, currentLanguage: language)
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
           try! self.stopNoteRecognizer?.stopRecognitionAsync({(bool: Bool,err: Error?) -> Void in print(err?.localizedDescription)});
       default:
           return;
       }
           
   }
    
    func synthesisCompletedEventHandler(recognizer: SPXSpeechSynthesizer, results: SPXSpeechSynthesisEventArgs){
        print("TTS Finished speaking.");
        try! synthesizer?.stopSpeaking();
        print("Stopping Stop TTS Recognizer..")
        try! self.stopTTSRecognizer?.stopRecognitionAsync({(bool: Bool,err: Error?) -> Void in print(err?.localizedDescription)});
        
        if(makingNote == true){
            print("Starting Stop Note Recognizer..");
            try! self.stopNoteRecognizer!.recognizeOnceAsync(self.stopNoteInvoked, keywordModel: self.stopNoteModel!);
        }
        toggleTTSActive(v: false)
        if(voiceSystemConfig.positivePhrases.contains(lastSpoken)){
            playBleep = 1;
            lastSpoken = "";
            print("Playing Positive Beep..");
            playAudio(positiveBeep!);
            return;
        }
        else if(voiceSystemConfig.negativePhrases.contains(lastSpoken)){
            playBleep = -1;
            print("Playing Negative Beep..");
            playAudio(negativeBeep!);
            lastSpoken = "";
            return;
        } else if(voiceSystemConfig.nuetralPhrases.contains(lastSpoken)){
            return
        }else {
            try! startWakeword();
        }
        
    }
    
}
