//
//  AzureConvertor.swift
//  Runner
//
//  Created by Rayyan Jafri on 17/08/2021.
//

import Foundation
import Combine
import MicrosoftCognitiveServicesSpeech
public class AzureConvertor {
    private var wavPath : NSString;
    private var outputString: String?;
    private var config : SPXSpeechConfiguration?;
    init() {
        do {
        try  config = SPXSpeechConfiguration.init(subscription: "8a490f415de745bd86b0ba8edb8b1e6e", region: "westeurope");
            config!.speechRecognitionLanguage = "en-US";
        }catch {
            print("Error during MSConfig key-setup.");
        }
    }
    /* Called from Spokestack Controller once .WAV is generated. */
    public func getNoteTranscript(audioPath: String) -> String {
        getText(audioPath: audioPath)
        return outputString!;
    }
    public func getText(audioPath: String?) -> Void {
        
        let audioConfig = try! SPXAudioConfiguration(wavFileOutput: audioPath!);

        let recognizer = try! SPXSpeechRecognizer(speechConfiguration: config!, audioConfiguration: audioConfig)
        //var result: Future<SPXSpeechRecognitionResult, NSError>;
        
        _ = try! recognizer.recognizeOnceAsync(handleResult)
    
    }
    private func handleResult(result: SPXSpeechRecognitionResult) -> Void {
        print("Handling Result callback from Azure: " + result.text!);
        outputString = result.text!;
        
    }
        
}

/* NOTE FROM DOCS:
 Note: Since recognizeOnceAsync() returns only a single utterance, it is suitable only for single shot recognition like command or query. For long-running multi-utterance recognition, use startContinuousRecognition() instead.*/
