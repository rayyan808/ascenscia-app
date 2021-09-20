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
    private lazy var recognizer: SPXSpeechRecognizer? = nil;
    private var config : SPXSpeechConfiguration?;
    private var noteQuery = false;
    /*====================== INITIALIZATIONS ========================= */
    init() {
        print("AzureManager init");
        do {
        try  config = SPXSpeechConfiguration.init(subscription: "8a490f415de745bd86b0ba8edb8b1e6e", region: "westeurope");
            config!.speechRecognitionLanguage = "en-US";
            synthesizer = try! SPXSpeechSynthesizer(config!);
            synthesizer?.addSynthesisCompletedEventHandler(speechEventHandler);
            recognizer = try SPXSpeechRecognizer(speechConfiguration: config!, audioConfiguration: audioConfig);
            recognizer?.addRecognizedEventHandler(handleResult)
        }catch {
            print("Error during MSConfig key-setup.");
        }
    
        NotificationCenter.default.addObserver(self, selector: #selector(observeAudioPath), name: .audioPathNotification, object: nil);
    }
    deinit {
        NotificationCenter.default.removeObserver(self);
    }
    /*===================== AZURE SDK ==============================*/
    /* Azure ASR Function */
    private func getText(audioPath: URL) -> Void {
        /*Thread_Group_Note.enter();
        Thread_Group_Note.notify(queue: , execute: {*/
            
        guard let audioConfig = SPXAudioConfiguration(wavFileInput: audioPath.path) else { print("Error during getText audioConfig ini"); return };
        do {
            /* NOTE FROM AZURE SDK DOCS:
             Note: Since recognizeOnceAsync() returns only a single utterance, it is suitable only for single shot recognition like command or query. For long-running multi-utterance recognition, use startContinuousRecognition() instead.*/
            _ = try! recognizer?.recognizeOnceAsync(handleResult)
        }
        catch
        {
            print("[AzureManager:getText] Runtime Error: " + error.localizedDescription);
        }
            
        //Thread_Group_Note.leave
        //});
    }
    /* Azure TTS Function
     * AppDelegate observes any TTS Notifications and invokes this function MANUALLY. */
    public func speakText(text: String)  throws  -> Void {
        //*============= ENTRY POINT OF TTS OBJECT =============*/
        Thread_Group_TTS.enter();
        print("[AzureManager (Thread: " + Thread.current.description + "] Entering TTS Thread..");
        print("[AzureManager (Thread: " + Thread.current.description + "] Speaking: " + text);
                do {
                    ///Speak the Text and wait for result
                    let result = try! self.synthesizer?.startSpeakingText(text);
                } catch let error {
                    throw RuntimeError("[AzureManager (Thread: " + Thread.current.description + "] Error during Speech Synthesis. : " + error.localizedDescription);
                }
    }
    /* Callback function for Azure TTS Synthesis
     * Used for invoking activation of pipeline and thread management */
    private func speechEventHandler(synth: SPXSpeechSynthesizer, eventArgs: SPXSpeechSynthesisEventArgs){
        print("[AzureManager (Thread: " + Thread.current.description + "] Synthesis Result Handler got: " + eventArgs.result.properties?.getPropertyBy(SPXPropertyId.speechServiceResponseJsonResult));
        print("[AzureManager (Thread: " + Thread.current.description + "] Synthesis Result Handler again got: " + eventArgs.result.properties?.getPropertyBy(SPXPropertyId.pronunciationAssessment_Json));
        
        print("[AzureManager (Thread: " + Thread.current.description + "] Exiting TTS Thread..");
        //*=========== EXIT POINT OF TTS OBJECT ===========*/
        Thread_Group_TTS.leave();
        
    }
    /* Callback function for Azure ASR
     * Notifies all observers of Note Transcript Completion.*/
    private func handleResult(result: SPXSpeechRecognitionResult) -> Void {
        guard let transcript = result.text else { print("Error during handleResult Azure"); return}
        print("[AzureManager (Thread: " + Thread.current.description + "] Handling Result callback from Azure Cloud: " + transcript.description);
        let response : [String : String] = ["transcript" : transcript]
        NotificationCenter.default.post(name: .azureTranscriptNotification, object: nil, userInfo: response)
        
    }
    /* Dedicated observer for Speech Recognition Results*/
    private func speechRecognitionHandler(result: SPXSpeechRecognizer, eventArgs: SPXSpeechRecognitionEventArgs){
        //@TODO: Do we need this function?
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
