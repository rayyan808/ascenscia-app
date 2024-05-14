import UIKit
import Flutter
import AVFoundation
import MicrosoftCognitiveServicesSpeech
import Firebase ///Not sure if native implementation needed?
import Network

class VoiceSystem : NSObject, AVAudioPlayerDelegate {
    
    var intentOverride : Bool = false
    var intentHandler : (SPXSpeechRecognitionResult) -> ()
    var voiceActivityDetector : VoiceActivityDetector? = nil
    var voiceSystemConfig : VoiceSystemConfig =  VoiceSystemConfig()
    private var audioQueueRecorder : AudioQueueRecorder? = nil;
    private var isInternetAvailable: Bool = true
    var listeningForWakeword = false;
    var makingNote = false;
    private var playingNote = false;
    var noteProcessSpeaker: String;
    var noteProcessLanguage: String;
    private var noteTakingProcess = 0;
    
    private var ttsActive : Bool = false
    var lastSpoken = "";
    
    /*================= AZURE SDK ====================*/
    var stopTTSRecognizer: SPXKeywordRecognizer? = nil;
    var stopNoteRecognizer: SPXKeywordRecognizer? = nil;
    var noteRecognizer : SPXSpeechRecognizer? = nil
    var stopNoteModel: SPXKeywordRecognitionModel? = nil;
    var stopTTSModel: SPXKeywordRecognitionModel? = nil;
    
    private var connectionStatus: Bool = true
    private var transcriptionResult : FlutterResult? = nil;
    var labOperatorMode : Bool = false
    private var noProtocolMode : Bool = false
    var luisAppID : String = "";
    
    //Voice System Interface Variables
    private var CURRENT_VOICE_SPEED : String = "+0"
    var catchWakeword : Bool  = false
    var playBleep = 0;
    var healthyCancel = true
    private var listeningForIntent = false
    
    /*========= AZURE SDK CONFIG  =========*/
    var speechRecognitionConfig : SPXSpeechConfiguration?;
    var speechSynthesisConfig : SPXSpeechConfiguration?;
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
    
    /*=============== AVAudio Configs   ======================*/
    var positiveBeep: AVAudioPlayer? = nil;
    var negativeBeep: AVAudioPlayer? = nil;
    var notePlayer: AVAudioPlayer? = nil;
    
    var pipelineState: Bool = false
    
    override init() {
        super.init()
        _initAudioSession()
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
    
    
    
    var noteTranscribed = "emptyAudioFilePath" {
        didSet {
            DispatchQueue.main.async {
                activityChannel?.invokeMethod("updateTranscript", arguments: ["description":self.transcribeNote, "audioFile": self.noteTranscribed])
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
    func setIntentHandler(handler: @escaping (SPXSpeechRecognitionResult) -> ()) {
        intentHandler = handler;
    }
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        if(playingNote){
            playingNote = false;
            playbackChannel?.invokeMethod("audioFinished")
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
                    try! startIntentRecognizer(intentHandler: intentHandler)
                }
        }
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
    func overrideIntent(){
        intentOverride = false
        playBleep = -1;
        print("Playing Negative Beep..");
        playAudio(negativeBeep!);
        lastSpoken = "";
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
