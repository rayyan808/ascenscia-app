//
//  VoiceSystem_Helper.swift
//  Runner
//
//  Created by Rayyan Jafri on 14/05/2024.
//

import Foundation

import AVFoundation
import MicrosoftCognitiveServicesSpeech
extension VoiceSystem {
    func deactivateAudioSession() {
        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setActive(false, options: .notifyOthersOnDeactivation)
        } catch let error as NSError {
            print("Error deactivating AudioSession: \(error.localizedDescription)")
        }
    }
    func formatIntoSSML(text: String) -> String {
        return """
            <speak version="1.0" xmlns="http://www.w3.org/2001/10/synthesis" xml:lang="\(voiceSystemConfig.CURRENT_SSML_LANGUAGE)">
                <voice name="\(voiceSystemConfig.SSML_SPEAKER)">
                    <lexicon uri="https://lexiconssml.blob.core.windows.net/lexicon/lexicon.xml"/>
                    <prosody rate="\(voiceSystemConfig.CURRENT_VOICE_SPEED).00%" pitch="+0Hz">
                        \(text)
                    </prosody>
                </voice>
            </speak>
            """;
    }
    func loadWakeword() throws -> Void {
        do {
            let str = WAKEWORD_MODEL.components(separatedBy: ".")[0]
            let model = URL(fileURLWithPath:Bundle.main.path(forResource: str, ofType: "table")!);
            wakewordModel = try SPXKeywordRecognitionModel(fromFile: model.path);
            _reloadWakewordRecognizer()
        } catch let error{
            throw RuntimeError("Error during Wakeword Load: " + error.localizedDescription)
        }
    }
    private func wakewordCancelled(recog: SPXKeywordRecognizer, eventArg: SPXKeywordRecognitionCanceledEventArgs) {
        
        listeningForWakeword = false;
        switch eventArg.reason {
        case SPXCancellationReason.error:
            print("Error during Wakeword Listen: " + eventArg.errorDetails!);
            try! startWakeword(flutterResult: { _ in return });
            break;
        case SPXCancellationReason.cancelledByUser:
            print("Wakeword Recognizer ended by User.");
            try! startWakeword(flutterResult: { _ in return });
            break;
        case SPXCancellationReason.endOfStream:
            print("Wakeword Recognizer read endOfStream.");
            if(!self.healthyCancel) {
                flutterUIChannel.notifyClient(toast: "Error: Restarting Wakeword Engine..")
                try! startWakeword(flutterResult: { _ in return });
                healthyCancel = true;
            }
            break;
        default:
            print("wakewordCancelled default..restarting wakeword cycle")
            flutterUIChannel.notifyClient(toast: "Error: Restarting Wakeword Engine..")
            try! startWakeword(flutterResult: { _ in return });
            break;
        }
    }
    func _reloadWakewordRecognizer() {
        wakewordRecognizer = try! SPXKeywordRecognizer(self.audioConfiguration!);
        wakewordRecognizer?.addCanceledEventHandler(wakewordCancelled)
    }
    func loadStopTTSRecognizer() throws -> Void {
        do {
            let str = STOP_TTS_MODEL.components(separatedBy: ".")[0]
            let model = URL(fileURLWithPath:Bundle.main.path(forResource: str, ofType: "table")!);
            stopTTSModel = try SPXKeywordRecognitionModel(fromFile: model.path);
            stopTTSRecognizer = try SPXKeywordRecognizer(audioConfiguration!);
        } catch let error{
            throw RuntimeError("Error during Stop TTS Recognizer Load: " + error.localizedDescription)
        }
    }
    
    func loadIntentRecognizer(appID: String) throws -> Void {
        do {
            intentRecognizer = try SPXSpeechRecognizer(speechConfiguration: speechRecognitionConfig!, audioConfiguration: audioConfiguration!);
                    luisAppID = appID;
        }
    }
    
    func _loadAzureResources() throws -> Void {
            do {
                
                        /*========== AZURE LOGGING ============*/
                let documentsDirectoryPathString = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true).first!
                let documentsDirectoryPath = NSURL(string: documentsDirectoryPathString)!
                let sttLogFilePath = documentsDirectoryPath.appendingPathComponent("stt-log.log")
                let ttsLogFilePath = documentsDirectoryPath.appendingPathComponent("tts-log.log")
                let nluLogFilePath = documentsDirectoryPath.appendingPathComponent("nlu-log.log")
                let model = URL(fileURLWithPath:Bundle.main.path(forResource: "ascenscia", ofType: "table")!);
                wakewordModel = try SPXKeywordRecognitionModel(fromFile: model.path);
                if(onPremiseMode){
                    print("Spooling up Config with On Premise Configs")
                    speechRecognitionConfig = try SPXSpeechConfiguration.init(host: azureSTTEndpoint);
                    speechSynthesisConfig = try SPXSpeechConfiguration.init(host: azureTTSEndpoint);
                } else {

                    print("Spooling up Config with Cloud Config")
                    speechRecognitionConfig = try SPXSpeechConfiguration(subscription: subscriptionKey, region: region)
                    speechSynthesisConfig = try SPXSpeechConfiguration(subscription: subscriptionKey, region: region)
                }
                speechRecognitionConfig!.speechRecognitionLanguage = voiceSystemConfig.VOICE_INPUT_LANGUAGE;
                self.speechRecognitionConfig!.setPropertyTo(sttLogFilePath!.absoluteString, by: SPXPropertyId.speechLogFilename)
                self.speechSynthesisConfig!.setPropertyTo(ttsLogFilePath!.absoluteString, by: SPXPropertyId.speechLogFilename)
            } catch let error {
                throw RuntimeError("Error during Azure Model and Configuration loading: " + error.localizedDescription)
            }
    }
    
}
