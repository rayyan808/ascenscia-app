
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
    private var nluManager : NLUTensorflow;
    private var noteIterations: Int;
    ///*======================================= INITIALIZATION =================================================*/ / /
    init(){
        noteIterations = 0;
      //@TODO:  NotificationCenter.addObserver(self);
    }
    /* We need a reference to the NLU as we manually perform classification*/
    public func setNLU(nlu: NLUTensorflow){
        self.nluManager = nlu;
    }
    public func getNLU() -> NLUTensorflow {
        return self.nluManager;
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
    }

    public func didError(_ error: Error) {
        print("ASR Encountered an error: ")
    }

    public func didRecognize(_ result: SpeechContext) {
        print("Speech Recognized");
            //@TODO: Add MakingNote constraints
        nluManager.classify(utterance: result.transcript);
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
                        NotificationCenter.default.post(name:ttsTranscriptNotification, object: result);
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
                        NotificationCenter.default.post(name:ttsTranscriptNotification, object: result);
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
                        NotificationCenter.default.post(name:ttsTranscriptNotification, object: result);
                    }else {
                        print("[Jump] Callback value wasn't a string.")
                    }
                });
            }
            break;
        case "makeANote":
            //@TODO: Implement Make a Note
           
            break;
        default:
            <#code#>
        }
    }
}

///*================================ NLU EVENTS ===================================*///
       

