//
//  ProtocolMode.swift
//  Runner
//
//  Created by Rayyan Jafri on 09/05/2024.
//

import Foundation
import MicrosoftCognitiveServicesSpeech
import Flutter
import AVFAudio
class ProtocolMode : VoiceSystemImplementer {
    
    var intentFilter : String? = nil
      
    var noProtocolMode : Bool = false
    var protocolModeConfig : ProtocolModeConfig = ProtocolModeConfig()
    var protocolChannel : FlutterMethodChannel
    var flutterUIChannel : UIFlutterChannel
    var voiceSystem : VoiceSystem;
    var audioSystem : AudioSystem;
    
    init(voiceSystem: VoiceSystem, audioSystem: AudioSystem, methodChannel: FlutterMethodChannel, flutterUIChannel: UIFlutterChannel) throws {
        self.voiceSystem = voiceSystem
        self.audioSystem = audioSystem
        self.flutterUIChannel = flutterUIChannel
        self.protocolChannel = methodChannel
        self.protocolChannel.setMethodCallHandler(methodChannelHandler)
        
        NotificationCenter.default.addObserver(self, selector: #selector(observeNoteRecorded(_:)), name: .audioRecordedNotification, object: nil);
    }
    
    func handleIntentSpeechRecognized(result: SPXSpeechRecognitionResult){
        print("Calling LUIS for utterance: \(String(describing: result.text))")
        if(result.text == nil || result.text == ""){
            noIntentFound()
        } else {
            callLuisAPI(query: result.text!);
        }
        voiceSystem.playBleep = PipelineState.listenForWakeword;
    }
    
    func noIntentFound(){
        if(voiceSystem.intentOverride){
            voiceSystem.overrideIntent(callback: audioPlayerDidFinishPlaying)
        } else {
            speakText(inputText: protocolModeConfig.sorry_i_didnt_get_that);
        }
    }
    
    func callLuisAPI(query: String) {
        print("Calling protocolChannel.predictLUIS")
        DispatchQueue.main.async {
            self.protocolChannel.invokeMethod("predictLUIS", arguments: query)
        }
    }
    func speakText(inputText: String) {
        voiceSystem.speakText(inputText: inputText)
    }
    func speakTextSSML(inputText: String) {
        var cleanText = cleanUpTextForSSML(inputText:inputText)
        var ssml = voiceSystem.formatIntoSSML(text: cleanText)
        print(ssml);
        print("[Protocol Mode] Calling Voice System to Speak: " + inputText)
        voiceSystem.speakTextSSML(ssmlText: ssml, rawText: inputText)
    }
    
    func synthesisCompletedEventHandler(recognizer: SPXSpeechSynthesizer, results: SPXSpeechSynthesisEventArgs){
        print("TTS Finished speaking.");
        voiceSystem.toggleTTSActive(v: false)
        try! voiceSystem.synthesizer?.stopSpeaking();
        print("Stopping Stop TTS Recognizer..")
        try? voiceSystem.stopTTSRecognizer?.stopRecognitionAsync({(bool: Bool,err: Error?) -> Void in
            if(bool){
                print("Stop TTS Recognizer was stopped successfully")
            } else {
                print("Stop TTS Recognizer FAILED to stop")
                print(err ?? "Error object was null")
                print(err?.localizedDescription ?? "Error object has no message to show")
            }
        });
        if(voiceSystem.speechCancelled == true){
            voiceSystem.speechCancelled = false;
            voiceSystem.playBleep = PipelineState.listenForWakeword;
            audioSystem.playBleep(positive: false, callback: audioPlayerDidFinishPlaying)
            voiceSystem.lastSpoken = "";
            flutterUIChannel.updateSpinner(value: false)
            return;
        }
        if(voiceSystem.lastSpoken == protocolModeConfig.make_a_note || voiceSystem.lastSpoken == protocolModeConfig.make_a_step_note){
            voiceSystem.playBleep = PipelineState.recordAudio
            audioSystem.playBleep(positive: true, callback: audioPlayerDidFinishPlaying)
            return;
        }
        if(voiceSystem.lastSpoken == protocolModeConfig.what_is_the_new_value){
            voiceSystem.playBleep = PipelineState.recordSpeech
            voiceSystem.lastSpoken = ""
            print("Playing Positive Beep..");
            audioSystem.playBleep(positive: true, callback: audioPlayerDidFinishPlaying)
            return
        }
        if(protocolModeConfig.positivePhrases.contains(voiceSystem.lastSpoken)){
            voiceSystem.playBleep = PipelineState.listenForIntent;
            voiceSystem.lastSpoken = "";
            print("Playing Positive Beep..");
            audioSystem.playBleep(positive: true, callback: audioPlayerDidFinishPlaying)
            return;
        }
        else if(protocolModeConfig.negativePhrases.contains(voiceSystem.lastSpoken)){
            voiceSystem.playBleep = PipelineState.listenForWakeword;
            print("Playing Negative Beep..");
            audioSystem.playBleep(positive: false, callback: audioPlayerDidFinishPlaying)
            voiceSystem.lastSpoken = "";
            flutterUIChannel.updateSpinner(value: false)
            return;
        } else if(protocolModeConfig.nuetralPhrases.contains(voiceSystem.lastSpoken)){
            return
        } else if protocolModeConfig.questionPhrases.contains(where: { voiceSystem.lastSpoken.range(of: $0, options: .caseInsensitive) != nil }) {
            if let foundQuestionPhrase = protocolModeConfig.questionPhrases.first(where: { voiceSystem.lastSpoken.range(of: $0, options: .caseInsensitive) != nil }) {
                if foundQuestionPhrase == "... This step contains a table, do you want to open it in table mode?" {
                    DispatchQueue.main.async {
                        self.protocolChannel.invokeMethod("intentFilter", arguments: ["lastIntent": "openTable", "intentFilter": "confirmYesNo"])
                    }
                    voiceSystem.playBleep = PipelineState.listenForIntent;
                    voiceSystem.lastSpoken = "";
                    print("Playing Positive Beep..");
                    audioSystem.playBleep(positive: true, callback: audioPlayerDidFinishPlaying)
                    return;
                }
               if foundQuestionPhrase == "There is no cycle tracker active, do you want me to open one now?" {
                DispatchQueue.main.async {
                        self.protocolChannel.invokeMethod("intentFilter", arguments: ["lastIntent": "openCycleTracker", "intentFilter": "confirmYesNo"])
                    }
                    voiceSystem.playBleep = PipelineState.listenForIntent;
                    voiceSystem.lastSpoken = "";
                    print("Playing Positive Beep..");
                    audioSystem.playBleep(positive: true, callback: audioPlayerDidFinishPlaying)
                    return;
               }
               if foundQuestionPhrase == "... This step contains a timer, do you want to start it now?" {
                    DispatchQueue.main.async {
                        self.protocolChannel.invokeMethod("intentFilter", arguments: ["lastIntent": "startTimer", "intentFilter": "confirmYesNo"])
                    }
                    voiceSystem.playBleep = PipelineState.listenForIntent;
                    voiceSystem.lastSpoken = "";
                    print("Playing Positive Beep..");
                    audioSystem.playBleep(positive: true, callback: audioPlayerDidFinishPlaying)
                    return;
                }
            }
            else {
                print("No keywords found in the input string.")
            }
        }
        else {
            voiceSystem.playBleep = PipelineState.listenForWakeword;
            flutterUIChannel.updateSpinner(value: false)
            try! voiceSystem.startWakeword(flutterResult: { _ in return });
        }
        
    }
    
    func audioPlayerDidFinishPlaying(audioPlayer: AVAudioPlayer, successfully flag: Bool) 
    {
        if(voiceSystem.playingNote){
            voiceSystem.playingNote = false;
            playbackChannel?.invokeMethod("audioFinished", arguments: nil)
            print("Note finished playing.");
            return;
        } else {
            print("[Protocol Mode] Beep finished.");
            print("Bleep Value \(voiceSystem.playBleep)")
        }
        if(voiceSystem.playBleep == PipelineState.listenForWakeword) {
            try! voiceSystem.startWakeword(flutterResult: { _ in return });
        } else if(voiceSystem.playBleep == PipelineState.recordAudio) {
            voiceSystem.prepareNoteTaking(language: protocolModeConfig.VOICE_INPUT_LANGUAGE)
            voiceSystem.recordAudio()
            print("Starting Stop Note Recognizer..");
            try! voiceSystem.stopNoteRecognizer!.recognizeOnceAsync(voiceSystem.stopNoteInvoked, keywordModel: voiceSystem.stopNoteModel!);
        } else if(voiceSystem.playBleep == PipelineState.listenForIntent){
            voiceSystem.listenForIntents(handler: handleIntentSpeechRecognized);
        } else if(voiceSystem.playBleep == PipelineState.recordSpeech){
            print("[Protocol Mode] Calling Record Short Speech on Voice System")
            voiceSystem.recordShortSpeech(handler: speechRecognitionHandler)
        }
    }
    func speechRecognitionHandler(recognizer: SPXSpeechRecognizer, result: SPXSpeechRecognitionEventArgs){
        var changeValueInput = result.result.text
        //Call Flutter with Cell input
        print("Detected change value input \(changeValueInput ?? "NO SPEECH RECOGNIZED")")
        if(changeValueInput != nil){
                    DispatchQueue.main.async {
                        self.protocolChannel.invokeMethod("changeValue", arguments: changeValueInput)
                    }
        }
    }
   
}
