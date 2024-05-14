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
            try! startWakeword();
            break;
        case SPXCancellationReason.cancelledByUser:
            print("Wakeword Recognizer ended by User.");
            try! startWakeword();
            break;
        case SPXCancellationReason.endOfStream:
            print("Wakeword Recognizer read endOfStream.");
            if(!self.healthyCancel) {
                notifyClient(toast: "Error: Restarting Wakeword Engine..")
                try! startWakeword();
                healthyCancel = true;
            }
            break;
        default:
            print("wakewordCancelled default..restarting wakeword cycle")
            notifyClient(toast: "Error: Restarting Wakeword Engine..")
            try! startWakeword();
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
            if(labOperatorMode){
                    luisAppID = "b2c76734-0400-4dba-a53f-a4268d3c97bb";
            } else {
                    luisAppID = appID;
                    //luisAppID = LANGUAGE_APPIDS[CURRENT_LANGUAGE]!;
            }
        }
    }
    func _initAudioSession(){
        do {
            //try audioSession.automaticallyConfiguresApplicationAudioSession = false
            try AVAudioSession.sharedInstance().setCategory(AVAudioSession.Category.playAndRecord, mode: AVAudioSession.Mode.default,
                                         options: [AVAudioSession.CategoryOptions.defaultToSpeaker,
                                                   AVAudioSession.CategoryOptions.duckOthers,
                                                   AVAudioSession.CategoryOptions.mixWithOthers,
                                            AVAudioSession.CategoryOptions.allowBluetooth, AVAudioSession.CategoryOptions.allowAirPlay])
            
            try AVAudioSession.sharedInstance().setActive(true, options: AVAudioSession.SetActiveOptions.notifyOthersOnDeactivation)
            
        } catch let error as NSError {
            print("Error during AudioSession setup:" + error.localizedDescription)
        }
        //audioSession = AVAudioSession.sharedInstance()
    }
    
    func _loadAssets() throws -> Void {
        do {
            let pos = URL(fileURLWithPath:Bundle.main.path(forResource: "positive-beep", ofType: "wav")!);
            let neg = URL(fileURLWithPath:Bundle.main.path(forResource: "negative-beep", ofType: "wav")!);
            positiveBeep = try AVAudioPlayer(contentsOf: pos);
            positiveBeep?.delegate = self;
            positiveBeep?.enableRate = true;
            positiveBeep?.rate = 2.0;
            positiveBeep?.prepareToPlay();
            negativeBeep = try AVAudioPlayer(contentsOf: neg);
            negativeBeep?.delegate = self;
            negativeBeep?.enableRate = true;
            negativeBeep?.rate = 2.0;
            negativeBeep?.prepareToPlay();
        } catch let error {
            throw RuntimeError("Elementa Beep assets failed to load from bundle: " + error.localizedDescription)
        }
    }
    
    func _loadAzureResources(currentLanguage: String) throws -> Void {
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
                speechRecognitionConfig!.speechRecognitionLanguage = currentLanguage;
                self.speechRecognitionConfig!.setPropertyTo(sttLogFilePath!.absoluteString, by: SPXPropertyId.speechLogFilename)
                self.speechSynthesisConfig!.setPropertyTo(ttsLogFilePath!.absoluteString, by: SPXPropertyId.speechLogFilename)
            } catch let error {
                throw RuntimeError("Error during Azure Model and Configuration loading: " + error.localizedDescription)
            }
    }
    
}
