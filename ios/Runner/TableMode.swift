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
    var currentLanguage : String = "en-US"
    var tableModeConfig : TableModeConfig = TableModeConfig()
    var speaker : String = ""
    var autoMode : Bool = false
    init(voiceSystem : VoiceSystem, audioSystem: AudioSystem, methodChannel: FlutterMethodChannel, flutterUIChannel: UIFlutterChannel){
        self.voiceSystem = voiceSystem
        self.audioSystem = audioSystem
        self.tableChannel = methodChannel
        methodChannel.setMethodCallHandler(methodChannelHandler)
        
        speaker = try! parseSpeaker()
        print("CALLING TEST CHANNEL FROM TABLE MODE INIT")
        tableChannel.invokeMethod("test", arguments: true)
    }
    
    func handleIntentSpeechRecognized(result: SPXSpeechRecognitionResult) {
        print("Calling LUIS for utterance: \(String(describing: result.text))")
        if(result.text == ""){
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
    
    func speakText(inputText: String) {
        voiceSystem.speakText(inputText: inputText, speaker: speaker, currentLanguage: currentLanguage)
    }
    
    func callLuisAPI(query: String) {
        print("Calling tableChannel.predictLUIS")
        print(tableChannel.self.description)
        DispatchQueue.main.async {
            self.tableChannel.invokeMethod("predictLUISTable", arguments: query)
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
            voiceSystem.playBleep = PipelineState.recordSpeech
            audioSystem.playBleep(positive: true, callback: audioPlayerDidFinishPlaying)
            break;
        case "startTable":
            print("START TABLE CALLED FROM FLUTTER TO NATIVE")
            break;
        case "TTS":
            let inputSpeech = call.arguments as! String
            print("[Table Mode] \(inputSpeech)")
            speakText(inputText: inputSpeech)
            break;
        case "nextCell":
            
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
    
        if(voiceSystem.makingNote == true){
            print("Starting Stop Note Recognizer..");
            try! voiceSystem.stopNoteRecognizer!.recognizeOnceAsync(voiceSystem.stopNoteInvoked, keywordModel: voiceSystem.stopNoteModel!);
        }
        voiceSystem.toggleTTSActive(v: false)
        if((voiceSystem.lastSpoken.range(of: tableModeConfig.input_cell_phrase)) != nil){
            voiceSystem.playBleep = PipelineState.recordSpeech;
            voiceSystem.lastSpoken = "";
            print("Playing Positive Beep..");
            audioSystem.playBleep(positive: true, callback: audioPlayerDidFinishPlaying)
            return;
        }
        else if(tableModeConfig.negativePhrases.contains(voiceSystem.lastSpoken)){
            voiceSystem.playBleep = PipelineState.listenForWakeword;
            print("Playing Negative Beep..");
            audioSystem.playBleep(positive: false, callback: audioPlayerDidFinishPlaying)
            voiceSystem.lastSpoken = "";
            return;
        } else {
            voiceSystem.playBleep = PipelineState.listenForWakeword;
            try! voiceSystem.startWakeword();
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
        print("Detected cell value \(cellInput)")
        DispatchQueue.main.async {
            self.tableChannel.invokeMethod("inputCellValue", arguments: cellInput)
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
    
