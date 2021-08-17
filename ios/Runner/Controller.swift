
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
    
    ///*======================================= INITIALIZATION =================================================*/ / /
    private var spokestack: Spokestack
    init(){
        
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
        print("Speech Recognized")
    }

    public func didTimeout() {
        print("ASR Timed-out")
    }
    public func classification(result: NLUResult) {
        print("NLU recognized: " + result.description)
    }
}

///*================================ NLU EVENTS ===================================*///
extension SpokestackController: NLUService {
    public var configuration: SpeechConfiguration {
        get {
            <#code#>
        }
        set(newValue) {
            <#code#>
        }
    }
    
    public var delegates: [SpokestackDelegate] {
        get {
            <#code#>
        }
        set(newValue) {
            <#code#>
        }
    }
    
    public func classify(utterance: String, context: [String : Any]) {
        <#code#>
    }
}
       

