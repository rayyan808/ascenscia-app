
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
    override public func didInit() {
        
    }
    
    override public func didTrace(_ trace: String) {
        print(trace)
    }
}
    ///*================================ SPOKESTACK EVENTS ===========================*/ / /


    override public func didInit() {
        print("Pipeline initialized.")
    }

    override public func didStart() {
        print("Pipeline started.")
    }

    override public func didStop() {
        print("Pipeline stopped.")
    }

    override public func setupFailed(_ error: String) {
        print("Pipeline failed to setup: " + error)
    }
    override public func failure(error: Error){
        print("Pipeline failure due to: " + error.localizedDescription)
    }
    
    
    override public func activate() {
        print("Pipeline activated.")
    }

    override public func deactivate() {
        print("Pipeline deactivated")
    }

    override public func didError(_ error: Error) {
        print("ASR Encountered an error: ")
    }

    override public func didRecognize(_ result: SpeechContext) {
        print("Speech Recognized")
    }

    override public func didTimeout() {
        print("ASR Timed-out")
    }
    extension SpokestackController: NLUService {
        ///*================================ NLU EVENTS ===================================*/ / /
        override public func classification(result: NLUResult){
            
        }
    }
    
    extension SpokestackController: SpeechPipeline {
        public func activate() {
            <#code#>
        }
        
        public func deactivate() {
            <#code#>
        }
        
        public func didError(_ error: Error) {
            <#code#>
        }
        
        public func didRecognize(_ result: SpeechContext) {
            <#code#>
        }
        
        public func didTimeout() {
            <#code#>
        }
    }

    ///*================================ ASR EVENTS ===================================*/ / /
    extension SpokestackController: PipelineDelegate {
        public func didInit() {
            <#code#>
        }
        
        public func didStart() {
            <#code#>
        }
        
        public func didStop() {
            <#code#>
        }
        
        public func setupFailed(_ error: String) {
            <#code#>
        }
    }
}
