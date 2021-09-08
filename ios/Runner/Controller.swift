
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
    private var noteIterations: Int;
    private var makingNote: Bool;
    private var process: Int; // 0 = nothing, 1 = either audio or transcript, 2 = both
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
    
    public func activate() {
        if(makingNote){
            print("RECORDING NOTE STARTED");
            notifyClient(toast: "Recording your Note.");
        } else {
            print("Pipeline activated.")
            notifyClient(toast: "ASR Activated")
            playEarcon();
            NotificationCenter.default.post(name: .ttsTranscriptNotification, object: nil, userInfo: ["TTS":"What is your Command?"]);
        }
    }

    public func deactivate() {
        print("Pipeline deactivated")
        notifyClient(toast: "ASR Deactivated");
    }

    public func didError(_ error: Error) {
        print("ASR Encountered an error: ")
    }
    private var lastTranscript = "";
    public func didRecognize(_ result: SpeechContext) {
        print("Speech Recognized: " + result.transcript);
        if(!makingNote && result.transcript != lastTranscript){
            nluManager?.classify(utterance: result.transcript);
        } else {
            ///We were making a note, and that note speech has been recognized
            makingNote = false;
            playEarcon();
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
    public func didTimeout() {
        print("ASR Timed-out")
    }
    public func classification(result: NLUResult) {
        print("NLU recognized: " + result.intent);
        switch result.intent {
        /*=========== INTENT: START PROTOCOL ===============*/
        case "invokeProtocol":
            DispatchQueue.main.async {
                activityChannel?.invokeMethod("invokeProtocol", arguments: result.slots?["invoke"]?.value, result: {(result:Any?) -> () in
                    if result as? String {
                        print("[Controller] Callback from invokeProtocol: " + x);
                        NotificationCenter.default.post(name:.ttsTranscriptNotification, object: nil, userInfo: ["TTS":x]);
                    } else {
                        print("[Controller] Callback from invokeProtocol was NOT a string.");
                        notifyClient(toast: "Error: 600-S");
                        NotificationCenter.default.post(name:.ttsTranscriptNotification, object: nil, userInfo: ["TTS":"Error: 600 S"]);
                        throw RuntimeError("Elementa ERROR 600-S: FlutterMethodChannel callback encountered a type mismatch.");
                    }
                });
                /*activityChannel?.invokeMethod("invokeProtocol", arguments: result.slots?["invoke"]?.value,result: {
                    (result:Any?) -> () in
                    if(result is String){
                        let x = result as! String;
                        print("[Controller] Callback from invokeProtocol: " + x);
                        NotificationCenter.default.post(name:.ttsTranscriptNotification, object: nil, userInfo: ["TTS":x]);
                    }else {
                        NotificationCenter.default.post(name: .ttsTranscriptNotification, object: nil, userInfo: ["TTS":"Value wasn't a string"])
                    }
                }); */
            }
            break;
            /* ============= INTENT: MAKE A (STEP) NOTE ==================*/
        case "makeAStepNote":
            if(makingNote == false){ ///We cannot make a step note if note making is in process
                activityChannel?.invokeMethod("makeAStepNote", arguments: nil, result: {(FlutterResult) -> () in
                    if(result is String){
                        let x = result as! String;
                        print("[Controller] Callback from MakeAStepNote: " + x);
                        if(result as! String == "What is your step note?"){
                            print("[INTENT] Record a (Step) Note");
                            self.makingNote = true;
                            NotificationCenter.default.post(name: .makingNoteNotification, object: nil, userInfo: ["makingNote":true])
                        }
                        NotificationCenter.default.post(name: .ttsTranscriptNotification, object: nil, userInfo: ["TTS":x])
                    }
                })
            }
            break;
        case "steps":
            /*======== INTENT: NAVIGATE STEP ===================*/
            DispatchQueue.main.async {
                activityChannel?.invokeMethod("steps", arguments: result.slots?["navigations"]?.value,result: {
                    (result:Any?) -> () in
                    if(result is String){
                        let x = result as! String;
                        print("Callback from step navigation: " + x);
                        NotificationCenter.default.post(name:.ttsTranscriptNotification, object: nil, userInfo: ["TTS":x]);
                    }else {
                        print("[Steps] Callback value wasn't a string.")
                    }
                });
            }
            break;
            /*============ INTENT: JUMP TO A STEP NUMBER =============*/
        case "jump":
            DispatchQueue.main.async {
                activityChannel?.invokeMethod("jump", arguments: result.slots?["stepNr"]?.value,result: {
                    (result:Any?) -> () in
                    if(result is String){
                        let x = result as! String;
                        print("Callback from Jump: " + x);
                        NotificationCenter.default.post(name:.ttsTranscriptNotification, object: result);
                    }else {
                        print("[Jump] Callback value wasn't a string.")
                    }
                });
            }
            break;
            /* =============== INENT: MAKE A NOTE ===============*/
        case "makeANote":
            makingNote = true;
            playEarcon();
            print("Making Note = true, activating pipeline..")
            let packResponse : [String: Bool] = ["makingNote": true];
            NotificationCenter.default.post(name: .makingNoteNotification,object: nil, userInfo: packResponse)
            break;
            /* ================ BASE CASE INTENT NOT RECOGNIZED =============*/
        default:
            print("Intent not recognized.");
            break;
        }
    }
    ///*================================ HELPER FUNCTIONS ===================================*///
    private func playEarcon() -> Void {
        //@TODO: Add Earcon for iOS
    }
    ///*================================ ELEMENTA PIPELINE EVENTS ======================*///
    /* Observe a change in makingNote and reflect that change for ASR manipulation. */
    @objc func observeNoteChange(_ notification: Notification){
        guard let userInfo = notification.userInfo else {return}
        if let newMakingNoteValue = userInfo["makingNote"] as? Bool {
            print("[Controller] makingNote = " + newMakingNoteValue.description);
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
                    //@TODO: Handle Speak TTS global scope issue
                    print("[Controller] FinishNote Callback:");
                    print(result!);
                });
            }
        }
    }
}


