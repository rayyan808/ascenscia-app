
//  Created by Rayyan Jafri on 16/08/2021.
//

//  SpokestackController.swift
//  Runner
//
//

import Foundation
import Spokestack
import Speech
public class SpokestackController : SpokestackDelegate {
    private lazy var nluManager : NLUTensorflow? = nil;
    private lazy var elementaPipeline : SpeechPipeline? = nil;
    private var noteIterations: Int;
    private var makingNote: Bool;
    private var process: Int; // 0 = nothing, 1 = either audio or transcript, 2 = both
    private var awaitingCommand: Bool = false;
    private var audioManager: AudioManager? = nil;
    ///*======================================= INITIALIZATION =================================================*/ / /
    init(){
        noteIterations = 0;
        process = 0;
        makingNote = false;
        NotificationCenter.default.addObserver(self, selector: #selector(observeNoteChange(_:)),name: .makingNoteNotification, object: nil);
        NotificationCenter.default.addObserver(self, selector: #selector(observeTranscriptChange(_:)),name: .azureTranscriptNotification, object: nil);        
        NotificationCenter.default.addObserver(self, selector: #selector(observeAudioPathChange(_:)),name: .audioPathNotification, object: nil);
    }
    deinit {
        NotificationCenter.default.removeObserver(self);
    }
    ///*================================ SPOKESTACK EVENTS ===========================*/ / /
    public func didInit() {
        print("Pipeline initialized.")
    }

    public func didStart() {
        print("Pipeline started.")
    }

    public func didStop() {
        print("Pipeline stopped.")
    }
    public func setupFailed(_ error: String) {
        print("Pipeline failed to setup: " + error)
    }
    public func failure(error: Error){
        print("Pipeline failure due to: " + error.localizedDescription)
    }
    
    public func didActivate() {
        print("Pipeline activated.")
        if(makingNote){
            print("[Controller] Recording Note...");
            notifyClient(toast: "Recording your Note.");
        } else if(!awaitingCommand) {
            /*============ PIPELINE DEACTIVATION POINT ===========*/
            DispatchQueue.global(qos: .background).async {
                self.elementaPipeline?.deactivate();
            }
            audioManager?.parseAudioTTS("How can I help?");
            awaitingCommand = true;
        }
    }

    public func didDeactivate() {
        print("Pipeline deactivated")
        notifyClient(toast: "ASR Deactivated");
    }

    public func didError(_ error: Error) {
        print("ASR Encountered an error: ")
    }
    private var lastTranscript = "";
    public func didRecognize(_ result: SpeechContext) {
        if(!makingNote && result.transcript != lastTranscript){
            ///Run NLU System on background thread to prevent main thread clustering
            DispatchQueue.global(qos: .background).async {
                print("calling NLU on thread: " + Thread.current.description);
                self.nluManager?.classify(utterance: result.transcript);
            }
        } else {
            ///We were making a note, and that note speech has been recognized
            makingNote = false;
            notifyClient(toast: "Processing your Note..");
            let packResponse : [String: Bool] = ["makingNote": false];
            NotificationCenter.default.post(name: .makingNoteNotification,object: nil, userInfo: packResponse)
        }
        lastTranscript = result.transcript;
    }
    /* We need a reference to the NLU as we manually perform classification*/
    public func setNLU(nlu: NLUTensorflow){
           self.nluManager = nlu;
    }
    public func getNLU() -> NLUTensorflow {
           return self.nluManager!;
    }
    /* We need a reference to the Audio Manager as we manually perform TTS audio in some instances*/
    public func setAudioManager(manager: AudioManager){
           self.audioManager = manager;
    }
    /* We need a reference to the NLU as we manually perform classification*/
    public func setPipeline(pipe: SpeechPipeline){
           self.elementaPipeline = pipe;
    }
    public func getPipeline(pipe: SpeechPipeline){
           self.elementaPipeline = pipe;
    }
    public func didTimeout() {
        print("ASR Timed-out")
    }
    public func classification(result: NLUResult) {
        ///Handle NLU Results on the UI Thread for prompt responsiveness with Flutter UI
        print("NLU recognized: " + result.intent);
        var throwError = false;
        switch result.intent {
        /*=========== INTENT: START PROTOCOL ===============*/
        case "invokeProtocol":
            self.awaitingCommand = false;
            DispatchQueue.main.async {
                activityChannel?.invokeMethod("invokeProtocol", arguments: result.slots?["invoke"]?.value, result: {(result:Any?) -> () in
                    if let x = result as? String{
                        let y = self.audioManager!.parseErrorMessages(x);
                        if(!y){
                            print("[Controller] Callback for TTS from invokeProtocol: " + x);
                            NotificationCenter.default.post(name:.ttsTranscriptNotification, object: nil, userInfo: ["TTS":x]);
                        }
                    } else {
                        throwError = true;
                    }
                });
            }
            break;
            /* ============= INTENT: MAKE A (STEP) NOTE ==================*/
        case "makeAStepNote":
            self.awaitingCommand = false;
            if(self.makingNote == false){ ///We cannot make a step note if note making is in process
                
                DispatchQueue.main.async {
                activityChannel?.invokeMethod("makeAStepNote", arguments: nil, result: {(result:Any?) -> () in
                    if let x = result as? String{
                        let y = self.audioManager!.parseErrorMessages(x);
                        if(!y){
                            self.audioManager?.parseAudioTTS(x);
                        }
                    } else {
                        throwError = true;
                    }
                });
                }
            }
            break;
        case "next":
            self.awaitingCommand = false;
            /*======== INTENT: NEXT STEP ===================*/
            DispatchQueue.main.async {
                activityChannel?.invokeMethod("next", arguments: nil,result: {
                    (result:Any?) -> () in
                    if let x = result as? String{
                        let y = self.audioManager!.parseErrorMessages(x);
                        if(!y){
                            print("Callback for TTS from next: " + x);
                            NotificationCenter.default.post(name:.ttsTranscriptNotification, object: nil, userInfo: ["TTS":x]);
                        }
                    }else {
                        throwError = true;
                    }
                });
            }
            break;
        case "previous":
            self.awaitingCommand = false;
            /*======== INTENT: PREVIOUS STEP ===================*/
            DispatchQueue.main.async {
                activityChannel?.invokeMethod("previous", arguments: nil,result: {
                    (result:Any?) -> () in
                    if let x = result as? String{
                        let y = self.audioManager!.parseErrorMessages(x);
                        if(!y){
                            print("Callback for TTS from previous: " + x);
                            NotificationCenter.default.post(name:.ttsTranscriptNotification, object: nil, userInfo: ["TTS":x]);
                        }
                    }else {
                        throwError = true;
                    }
                });
            }
            break;
        case "repeat":
            self.awaitingCommand = false;
            DispatchQueue.main.async {
            /*======== INTENT: NAVIGATE STEP ===================*/
                activityChannel?.invokeMethod("repeat", arguments: nil,result: {
                    (result:Any?) -> () in
                    if let x = result as? String{
                            print("Callback for TTS from repeat: " + x);
                            NotificationCenter.default.post(name:.ttsTranscriptNotification, object: nil, userInfo: ["TTS":x]);
                    }else {
                        throwError = true;
                    }
                });
            }
            break;
            /*============ INTENT: JUMP TO A STEP NUMBER =============*/
        case "jump":
            DispatchQueue.main.async {
            self.awaitingCommand = false;
                activityChannel?.invokeMethod("jump", arguments: result.slots?["stepNr"]?.value,result: {
                    (result:Any?) ->  () in
                    if let x = result as? String{
                        let y = self.audioManager!.parseErrorMessages(x);
                        if(!y){
                            print("Callback for TTS from Jump: " + x);
                            NotificationCenter.default.post(name:.ttsTranscriptNotification, object: result, userInfo: ["TTS":x]);
                        }
                    }else {
                        throwError = true;
                    }
                });
            }
            break;
            /* =============== INENT: MAKE A NOTE ===============*/
        case "makeANote":
            self.makingNote = true;
            self.awaitingCommand = false;
            print("[INTENT] Make a Note");
            self.audioManager?.parseAudioTTS("What is your note?");
            break;
            /* ================ BASE CASE INTENT NOT RECOGNIZED =============*/
        case "fallback":
            let _ = self.audioManager?.parseErrorMessages("Sorry I didn't get that");
            self.awaitingCommand = false;
        default:
            let _ = self.audioManager?.parseErrorMessages("Sorry I didn't get that");
            self.awaitingCommand = false;
            break;
        }
        if(throwError){
            print("[Controller] Callback from FlutterMethodChannel was NOT a string.");
            notifyClient(toast: "Error: 600-S");
            NotificationCenter.default.post(name:.ttsTranscriptNotification, object: nil, userInfo: ["TTS":"Error: 600 S"]);
            //throw RuntimeError("Elementa ERROR 600-S: FlutterMethodChannel callback encountered a type mismatch. (Was not a String)"); //@TODO: Confirm throw technique
        }
        
    }
    /* wdndsnd n*/
    ///*================================ ELEMENTA PIPELINE EVENTS ======================*///
    /* Observe a change in makingNote and reflect that change for ASR manipulation. */
    @objc func observeNoteChange(_ notification: Notification){
        guard let userInfo = notification.userInfo else {return}
        if let newMakingNoteValue = userInfo["makingNote"] as? Bool {
            if(newMakingNoteValue != makingNote){
                print("[Controller] makingNote = " + newMakingNoteValue.description);
            }
            self.makingNote = newMakingNoteValue;
        }
    }
    /* Observe a change in AudioPath and reflect that change for Flutter */
    @objc func observeAudioPathChange(_ notification: Notification) {
        guard let userInfo = notification.userInfo else {return}
        if let newAudioPath = userInfo["audioPath"] as? URL {
            //Notify Flutter of the new URL
            DispatchQueue.main.async {
                activityChannel?.invokeMethod("getNoteAudioPath", arguments: newAudioPath.absoluteString);
                self.process += 1;
                self.checkProcess();
            }
        }
    }
    /* Observe a change in Transcript and reflect that change to Flutter */
    @objc func observeTranscriptChange(_ notification: Notification){
        guard let userInfo = notification.userInfo else { print("[Transcript Observer] Recieved empty userInfo"); return}
        if let transcript = userInfo["transcript"] as? String {
            //Notify Flutter of the new URL
            DispatchQueue.main.async {
                activityChannel?.invokeMethod("getNoteText", arguments: transcript);
                self.process+=1;
                self.checkProcess();
            }
        }
    }
    /* Check if both assets have been sent to flutter, and call finalization "FinishNote" */
    func checkProcess() -> Void {
        if(process == 2){
            process = 0;
            print("Transcript + Audio sent to Flutter, Finalizing note..")
            DispatchQueue.main.async {
                activityChannel?.invokeMethod("finishNote", arguments: nil, result: {(result) -> () in
                   
                    print("[Controller] FinishNote Callback:");
                    print(result!);
                    NotificationCenter.default.post(name: .ttsTranscriptNotification, object: nil, userInfo: ["TTS":result!]);
                });
            }
        }
    }
}


