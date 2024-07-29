//
//  TableMode.swift
//  Runner
//
//  Created by Rayyan Jafri on 26/05/2024.
//

import Foundation
import MicrosoftCognitiveServicesSpeech
import Flutter
import AVFAudio

class TableMode : VoiceSystemImplementer {
    var voiceSystem : VoiceSystem
    var audioSystem : AudioSystem
    var tableChannel : FlutterMethodChannel
    var flutterUIChannel : UIFlutterChannel
    var currentLanguage : String = "en-US"
    var tableModeConfig : TableModeConfig = TableModeConfig()
    var speaker : String = ""
    var autoMode : Bool = false
    var emptyVoiceInputCounter : Int = 0;
    init(voiceSystem : VoiceSystem, audioSystem: AudioSystem, methodChannel: FlutterMethodChannel, flutterUIChannel: UIFlutterChannel){
        self.voiceSystem = voiceSystem
        self.audioSystem = audioSystem
        self.tableChannel = methodChannel
        self.flutterUIChannel = flutterUIChannel
        methodChannel.setMethodCallHandler(methodChannelHandler)
        
        speaker = try! parseSpeaker()
        print("CALLING TEST CHANNEL FROM TABLE MODE INIT")
        tableChannel.invokeMethod("test", arguments: true)
    }
    
    func handleIntentSpeechRecognized(result: SPXSpeechRecognitionResult) {
        print("Calling LUIS for utterance: \(String(describing: result.text))")
        if(result.text == "" || result.text == nil){
            noIntentFound()
        } else {
            callLuisAPI(query: result.text!);
        }
    }
    func noIntentFound(){
        if(voiceSystem.intentOverride){
            voiceSystem.overrideIntent(callback: audioPlayerDidFinishPlaying)
        } else {
            speakText(inputText: tableModeConfig.sorry_i_didnt_get_that);
        }
    }
    
    /*func speakText(inputText: String) {
        voiceSystem.speakText(inputText: inputText, speaker: speaker, currentLanguage: currentLanguage)
    }*/
    
    func speakText(inputText: String) {
        var cleanText = cleanUpTextForSSML(inputText:inputText)
        var ssml = formatIntoSSML(text: inputText, speaker: speaker , currentTTSLanguage: currentLanguage, currentVoiceSpeed: tableModeConfig.CURRENT_VOICE_SPEED)
        print("[Table Mode] Calling Voice System to Speak: " + inputText)
        voiceSystem.speakTextSSML(ssmlText: ssml, rawText: inputText, language: currentLanguage)
    }
    
    func callLuisAPI(query: String) {
        print("Calling tableChannel.predictLUIS")
        print(tableChannel.self.description)
        DispatchQueue.main.async {
            self.tableChannel.invokeMethod("predictLUIS", arguments: query)
        }
    }
    
    func methodChannelHandler(call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "setTableLanguageTTS":
            let str = call.arguments as! String
            print("[iOS] Setting the tts language to \(str)")
            tableModeConfig.CURRENT_TTS_LANGUAGE = str
            try! tableModeConfig.loadTTSResponses()
            break;
        case "recordCellValue":
            print("[Table Mode] Playing Positive Beep")
            speakText(inputText: "What is the value?")
            break;
        case "startTable":
            print("START TABLE CALLED FROM FLUTTER TO NATIVE")
            break;
        case "TTS":
            let inputSpeech = call.arguments as! String
            print("[Table Mode] \(inputSpeech)")
            speakText(inputText: inputSpeech)
            break;
        case "startWakeword":
            voiceSystem.playBleep = PipelineState.listenForWakeword;
            try! voiceSystem.startWakeword();
            result(true)
            break;
        default:
            break;
            
        }
    }
    
    func synthesisCompletedEventHandler(recognizer: SPXSpeechSynthesizer, results: SPXSpeechSynthesisEventArgs){
        print("TTS Finished speaking.");
        try! voiceSystem.synthesizer?.stopSpeaking();
        print("Stopping Stop TTS Recognizer..")
        try! voiceSystem.stopTTSRecognizer?.stopRecognitionAsync({(bool: Bool,err: Error?) -> Void in print(err?.localizedDescription ?? "Stop TTS Recognition had no localized description")});

        voiceSystem.toggleTTSActive(v: false)
        if((voiceSystem.lastSpoken.range(of: tableModeConfig.input_cell_phrase)) != nil){
            voiceSystem.playBleep = PipelineState.recordSpeech
            voiceSystem.lastSpoken = ""
            print("Playing Positive Beep..");
            audioSystem.playBleep(positive: true, callback: audioPlayerDidFinishPlaying)
            return
        }
        else if(tableModeConfig.negativePhrases.contains(voiceSystem.lastSpoken)){
            voiceSystem.playBleep = PipelineState.listenForWakeword;
            print("Playing Negative Beep..")
            audioSystem.playBleep(positive: false, callback: audioPlayerDidFinishPlaying)
            voiceSystem.lastSpoken = ""
            flutterUIChannel.updateSpinnerTable(value: false)
            return
        }
        else if(tableModeConfig.positivePhrases.contains(voiceSystem.lastSpoken)){
            voiceSystem.playBleep = PipelineState.recordSpeech
            voiceSystem.lastSpoken = ""
            print("Playing Positive Beep..");
            audioSystem.playBleep(positive: true, callback: audioPlayerDidFinishPlaying)
            return;
        } else if tableModeConfig.questionPhrases.contains(where: { voiceSystem.lastSpoken.range(of: $0, options: .caseInsensitive) != nil }) {
            if let foundQuestionPhrase = protocolModeConfig.questionPhrases.first(where: { voiceSystem.lastSpoken.range(of: $0, options: .caseInsensitive) != nil }) {
                if foundQuestionPhrase == "do you want to sync this table with the ELN and go back to the protocol?" {
                    DispatchQueue.main.async {
                        self.protocolChannel.invokeMethod("intentFilter", arguments: ["lastIntent": "syncTable", "intentFilter": "confirmYesNo"])
                    }
                    voiceSystem.playBleep = PipelineState.listenForIntent;
                    voiceSystem.lastSpoken = "";
                    print("Playing Positive Beep..");
                    audioSystem.playBleep(positive: true, callback: audioPlayerDidFinishPlaying)
                    return;
        }
            }
        }
        else {
            voiceSystem.playBleep = PipelineState.listenForWakeword
            flutterUIChannel.updateSpinnerTable(value: false)
            try! voiceSystem.startWakeword()
        }
        
    }
    
    func audioPlayerDidFinishPlaying(audioPlayer: AVAudioPlayer, successfully flag: Bool)
    {
        print("[Table Mode] Beep finished.");
        print("Bleep Value \(voiceSystem.playBleep)")
        if(voiceSystem.playBleep == PipelineState.listenForIntent) {
            print("[Table Mode] Listening for Intents")
            voiceSystem.listenForIntents(handler: handleIntentSpeechRecognized);
        } else if(voiceSystem.playBleep == PipelineState.recordSpeech) {
            print("[Table Mode] Calling Record Short Speech on Voice System")
            voiceSystem.recordShortSpeech(handler: speechRecognitionHandler)
        } else if(voiceSystem.playBleep == PipelineState.listenForWakeword){
            print("[Table Mode] Listening for Wakeword")
            try! voiceSystem.startWakeword()
        }
    }
    
    func speechRecognitionHandler(recognizer: SPXSpeechRecognizer, result: SPXSpeechRecognitionEventArgs){
        var cellInput = result.result.text
        //Call Flutter with Cell input
        print("Detected cell value \(cellInput ?? "NO SPEECH INPUT RECOGNIZED")")
        if(cellInput == nil || cellInput == ""){
                if(emptyVoiceInputCounter == 0){
                    emptyVoiceInputCounter += 1
                    voiceSystem.playBleep = PipelineState.recordSpeech
                    audioSystem.playBleep(positive: true, callback: audioPlayerDidFinishPlaying)
                } else {
                    emptyVoiceInputCounter = 0
                    DispatchQueue.main.async {
                        self.tableChannel.invokeMethod("inputCellValue", arguments: cellInput)
                    }
                }
                return
        } else if(cellInput?.lowercased().replacingOccurrences(of: ".", with: "") == "pause"){
            DispatchQueue.main.async {
                self.tableChannel.invokeMethod("pause", arguments: nil)
            }
        } else {
            DispatchQueue.main.async {
                self.tableChannel.invokeMethod("inputCellValue", arguments: cellInput)
            }
        }
        
    }
    
    func parseSpeaker() throws -> String {
        if let extractedValue = tableModeConfig.LANGUAGE_SPEAKER[tableModeConfig.CURRENT_TTS_LANGUAGE] {
            return extractedValue;
        } else {
            throw RuntimeError("[Protocol Mode] Failed to initialize without LANGUAGE_SPEAKER");
        }
    }
}
    
