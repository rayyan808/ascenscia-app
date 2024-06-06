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
    var methodChannel : FlutterMethodChannel
    var currentLanguage : String = "en-US"
    var tableModeConfig : TableModeConfig = TableModeConfig()
    var speaker : String = ""
    var autoMode : Bool = false
    init(voiceSystem : VoiceSystem, audioSystem: AudioSystem, methodChannel: FlutterMethodChannel, flutterUIChannel: UIFlutterChannel){
        self.voiceSystem = voiceSystem
        self.audioSystem = audioSystem
        self.methodChannel = methodChannel
        methodChannel.setMethodCallHandler(methodChannelHandler)
        
        speaker = try! parseSpeaker()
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
        
    }
    
    func methodChannelHandler(call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "setTableLanguageTTS":
            let str = call.arguments as! String
            print("[iOS] Setting the tts language to \(str)")
            tableModeConfig.CURRENT_TTS_LANGUAGE = str
            try! tableModeConfig.loadTTSResponses()
            break;
        case "startTable":
            
            break;
        case "nextCell":
            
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
            voiceSystem.playBleep = PipelineState.listenForWakeword;
            try! voiceSystem.startWakeword();
        } else if(voiceSystem.playBleep == PipelineState.recordSpeech) {
            voiceSystem.recordShortSpeech(handler: speechRecognitionHandler)
        } else {
            voiceSystem.playBleep = PipelineState.listenForIntent
            voiceSystem.listenForIntents(handler: handleIntentSpeechRecognized);
        }
    }
    
    func speechRecognitionHandler(recognizer: SPXSpeechRecognizer, result: SPXSpeechRecognitionEventArgs){
        var cellInput = result.result.text
        //Call Flutter with Cell input
        methodChannel.invokeMethod("inputCellValue", arguments: cellInput)
        if(autoMode){
            //Call Flutter 'nextCell'
            //We can keep AutoMode knowldge on Flutter side? Better to keep VSI agonstic
            methodChannel.invokeMethod("nextCell", arguments: nil)
        } else {
            //Call listen for intent
            voiceSystem.listenForIntents(handler: handleIntentSpeechRecognized)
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
    
