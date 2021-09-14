//
//  AzureConvertor.swift
//  Runner
//
//  Created by Rayyan Jafri on 17/08/2021.
//

import Foundation
import Combine
import MicrosoftCognitiveServicesSpeech
public class AzureManager {
    /*================= MS COGNITIVE ==================*/
    private lazy var synthesizer: SPXSpeechSynthesizer? = nil;
    private var config : SPXSpeechConfiguration?;
    /*====================== INITIALIZATIONS ========================= */
    init() {
        print("AzureManager init");
        do {
        try  config = SPXSpeechConfiguration.init(subscription: "8a490f415de745bd86b0ba8edb8b1e6e", region: "westeurope");
            config!.speechRecognitionLanguage = "en-US";
        }catch {
            print("Error during MSConfig key-setup.");
        }
        synthesizer = try! SPXSpeechSynthesizer(config!);
        NotificationCenter.default.addObserver(self, selector: #selector(observeAudioPath), name: .audioPathNotification, object: nil);
    }
    deinit {
        NotificationCenter.default.removeObserver(self);
    }
    /*===================== AZURE SDK ==============================*/
    /* Azure ASR Function */
    private func getText(audioPath: URL) -> Void {
        
        guard let audioConfig = SPXAudioConfiguration(wavFileInput: audioPath.path) else { print("Error during getText audioConfig ini"); return };
        do {
            let recognizer = try SPXSpeechRecognizer(speechConfiguration: config!, audioConfiguration: audioConfig)
            /* NOTE FROM AZURE SDK DOCS:
             Note: Since recognizeOnceAsync() returns only a single utterance, it is suitable only for single shot recognition like command or query. For long-running multi-utterance recognition, use startContinuousRecognition() instead.*/
            _ = try! recognizer.recognizeOnceAsync(handleResult)
        }
        catch
        {
            print("[AzureManager:getText] Runtime Error: " + error.localizedDescription);
        }
        
    }
    /* Azure TTS Function
     * AppDelegate observes any TTS Notifications and invokes this function MANUALLY. */
    public func speakText(text: String) throws  -> Void {
        do {
            DispatchQueue.main.async {
                print("[Azure Manager] Speaking: " + text);
                try! self.synthesizer?.speakText(text);
            }
        } catch let error {
            print("[AzureManager] Error during speech synthesis: " + error.localizedDescription);
        }
    }
    /* Callback function for Azure ASR
     * Notifies all observers of Note Transcript Completion.*/
    private func handleResult(result: SPXSpeechRecognitionResult) -> Void {
        guard let transcript = result.text else { print("Error during handleResult Azure"); return}
        print("[AzureManager] Result Object from TTS: " + result.properties.debugDescription);
        print("Handling Result callback from Azure: " + transcript.description);
        let response : [String : String] = ["transcript" : transcript]
        NotificationCenter.default.post(name: .azureTranscriptNotification, object: nil, userInfo: response)
        
    }
    /*===================== OBSERVER PATTERN ===========================*/
    /* Recieve notifications when the audio path has been assigned. */
    @objc
    private func observeAudioPath(_ notification: Notification) -> Void {
        guard let userInfo = notification.userInfo else {return}
        if let audioPath = userInfo["audioPath"] as? URL {
            //Send Audio to Azure for transcription
            getText(audioPath: audioPath);
        }
    }
    
    
}
