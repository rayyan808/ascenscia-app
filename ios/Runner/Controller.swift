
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
    /* We need a reference to the NLU as we manually perform classification*/
    public func setNLU(nlu: NLUTensorflow){
        self.nluManager = nlu;
    }
    public func getNLU() -> NLUTensorflow {
        return self.nluManager!;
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
        print("Pipeline activated.")
    }

    public func deactivate() {
        print("Pipeline deactivated")
        if(makingNote && noteIterations == 1){
            //Stop Recording Note
            playEarcon();
            notifyClient(toast: "Note recording stopped");
            noteIterations = 0;
        } else {
            notifyClient(toast: "ASR Deactivated.")
        }
    }

    public func didError(_ error: Error) {
        print("ASR Encountered an error: ")
    }

    public func didRecognize(_ result: SpeechContext) {
        print("Speech Recognized");
            //@TODO: Add MakingNote constraints
        if(makingNote && noteIterations == 0){
            noteIterations = 1;
        } else if(makingNote && noteIterations == 1){
            print("Stopping Pipeline due to bad NoteIteration. ")
            NotificationCenter.default.post(name: .pipelineToggleNotification, object: nil, userInfo: ["pipeline": false]);
        } else {
            let speech = "What is your command?"
            NotificationCenter.default.post(name: .ttsTranscriptNotification, object: nil, userInfo: ["TTS":speech])
            //@TODO: Add earcon
            notifyClient(toast: "ASR Activated")
        }
        nluManager?.classify(utterance: result.transcript);
    }

    public func didTimeout() {
        print("ASR Timed-out")
    }
    public func classification(result: NLUResult) {
        print("NLU recognized: " + result.intent);
        switch result.intent {
        case "invokeProtocol":
            DispatchQueue.main.async {
                activityChannel?.invokeMethod("invokeProtocol", arguments: result.slots?["invoke"]?.value,result: {
                    (result:Any?) -> () in
                    if(result is String){
                        NotificationCenter.default.post(name:.ttsTranscriptNotification, object: result);
                    }else {
                        print("[invokeProtocol] Callback value wasn't a string.")
                    }
                });
            }
            break;
        case "makeAStepNote":
            //@TODO: Implemenet make a step note
            print("Make a Step-Note not implemented.");
            break;
        case "steps":
            DispatchQueue.main.async {
                activityChannel?.invokeMethod("steps", arguments: result.slots?["navigations"]?.value,result: {
                    (result:Any?) -> () in
                    if(result is String){
                        NotificationCenter.default.post(name:.ttsTranscriptNotification, object: result);
                    }else {
                        print("[Steps] Callback value wasn't a string.")
                    }
                });
            }
            break;
        case "jump":
            DispatchQueue.main.async {
                activityChannel?.invokeMethod("jump", arguments: result.slots?["StepNr"]?.value,result: {
                    (result:Any?) -> () in
                    if(result is String){
                        NotificationCenter.default.post(name:.ttsTranscriptNotification, object: result);
                    }else {
                        print("[Jump] Callback value wasn't a string.")
                    }
                });
            }
            break;
        case "makeANote":
            //@TODO: Implement Make a Note
            makingNote = true;
            let packResponse : [String: Bool] = ["makingNote": true];
            let packResponse2 : [String: Bool] = ["startRecording": true]
            NotificationCenter.default.post(name: .makingNoteNotification,object: nil, userInfo: packResponse)
            NotificationCenter.default.post(name: .startRecordingNotification,object: nil, userInfo:packResponse2)
            break;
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
    @objc func observeTranscriptChange(_ notification: Notification){
        guard let userInfo = notification.userInfo else {return}
        if let transcript = userInfo["transcript"] as? URL {
            //Notify Flutter of the new URL
            DispatchQueue.main.async {
                activityChannel?.invokeMethod("getNoteText", arguments: transcript);
                self.process+=1;
                self.checkProcess();
            }
        }
    }
    /* Check if both assets have been sent to flutter, and call finalization*/
    func checkProcess() -> Void {
        if(process == 2){
            process = 0;
            DispatchQueue.main.async {
                activityChannel?.invokeMethod("finishNote", arguments: nil);
            }
        }
    }
    func notifyClient(toast: String) -> Void {
        DispatchQueue.main.async {
            activityChannel?.invokeMethod("notifyClient", arguments: toast);
        }
    }
}


