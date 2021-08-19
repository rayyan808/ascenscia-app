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
    private var config : SPXSpeechConfiguration?;
    init() {
        do {
        try  config = SPXSpeechConfiguration.init(subscription: "8a490f415de745bd86b0ba8edb8b1e6e", region: "westeurope");
            config!.speechRecognitionLanguage = "en-US";
        }catch {
            print("Error during MSConfig key-setup.");
        }
        NotificationCenter.default.addObserver(self, selector: #selector(observeAudioPath), name: .audioPathNotification, object: nil);
    }
    deinit {
        NotificationCenter.default.removeObserver(self);
    }
    /* Called from Spokestack Controller once .WAV is generated.
    public func getNoteTranscript(audioPath: String) -> String {
        getText(audioPath: audioPath)
        return outputString!;
    }*/
    private func getText(audioPath: String) -> Void {
        
        guard let audioConfig = SPXAudioConfiguration(wavFileInput: audioPath) else { print("Error during getText audioConfig ini"); return };

        let recognizer = try! SPXSpeechRecognizer(speechConfiguration: config!, audioConfiguration: audioConfig)
        //var result: Future<SPXSpeechRecognitionResult, NSError>;
        
        _ = try! recognizer.recognizeOnceAsync(handleResult)
    
    }
    private func handleResult(result: SPXSpeechRecognitionResult) -> Void {
        guard let transcript = result.text else { print("Error during handleResult Azure"); return}
        print("Handling Result callback from Azure: " + transcript);
        let response : [String : String] = ["transcript" : transcript]
        NotificationCenter.default.post(name: .azureTranscriptNotification, object: nil, userInfo: response)
        
    }
    @objc
    private func observeAudioPath(_ notification: Notification) -> Void {
        guard let userInfo = notification.userInfo else {return}
        if let audioPath = userInfo["audioPath"] as? URL {
            //Send Audio to Azure for transcription
            getText(audioPath: audioPath.absoluteString);
        }
    }
}

/* NOTE FROM DOCS:
 Note: Since recognizeOnceAsync() returns only a single utterance, it is suitable only for single shot recognition like command or query. For long-running multi-utterance recognition, use startContinuousRecognition() instead.*/
