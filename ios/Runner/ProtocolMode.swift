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
    var timer : Timer? = nil;
    var timerActive :  Bool = false
    var timerCount : Int = 0
    var noProtocolMode : Bool = false
    var protocolModeConfig : ProtocolModeConfig = ProtocolModeConfig()
    var protocolChannel : FlutterMethodChannel
    var flutterUIChannel : UIFlutterChannel
    var voiceSystem : VoiceSystem;
    var audioSystem : AudioSystem;
    var speaker : String = "";
    
    init(voiceSystem: VoiceSystem, audioSystem: AudioSystem, methodChannel: FlutterMethodChannel, flutterUIChannel: UIFlutterChannel) throws {
        self.voiceSystem = voiceSystem
        self.audioSystem = audioSystem
        self.flutterUIChannel = flutterUIChannel
        self.protocolChannel = methodChannel
        self.protocolChannel.setMethodCallHandler(methodChannelHandler)
        speaker = try! parseSpeaker()
        NotificationCenter.default.addObserver(self, selector: #selector(observeNoteRecorded(_:)), name: .audioRecordedNotification, object: nil);
    }
    
    func handleIntentSpeechRecognized(result: SPXSpeechRecognitionResult){
        print("Calling LUIS for utterance: \(String(describing: result.text))")
        if(result.text == ""){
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
        var cleanText = cleanUpTextForSSML(inputText:inputText)
        var ssml = formatIntoSSML(text: inputText, speaker: protocolModeConfig.LANGUAGE_SPEAKER[protocolModeConfig.CURRENT_LANGUAGE]! , currentTTSLanguage: protocolModeConfig.CURRENT_PROTOCOL_TTS_LANGUAGE, currentVoiceSpeed: protocolModeConfig.CURRENT_VOICE_SPEED)
        print("[Protocol Mode] Calling Voice System to Speak: " + inputText)
        voiceSystem.speakTextSSML(ssmlText: ssml, rawText: inputText, language: protocolModeConfig.CURRENT_PROTOCOL_TTS_LANGUAGE)
    }
    
    func synthesisCompletedEventHandler(recognizer: SPXSpeechSynthesizer, results: SPXSpeechSynthesisEventArgs){
        print("TTS Finished speaking.");
        try! voiceSystem.synthesizer?.stopSpeaking();
        print("Stopping Stop TTS Recognizer..")
        try! voiceSystem.stopTTSRecognizer?.stopRecognitionAsync({(bool: Bool,err: Error?) -> Void in print(err?.localizedDescription ?? "Stop TTS Recognition had no localized description")});
        if(voiceSystem.lastSpoken == protocolModeConfig.make_a_note){
            voiceSystem.recordAudio()
            voiceSystem.playBleep = PipelineState.recordAudio
        }
        if(voiceSystem.makingNote == true){
            print("Starting Stop Note Recognizer..");
            try! voiceSystem.stopNoteRecognizer!.recognizeOnceAsync(voiceSystem.stopNoteInvoked, keywordModel: voiceSystem.stopNoteModel!);
        }
        voiceSystem.toggleTTSActive(v: false)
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
    }
     else {
        print("No keywords found in the input string.")
    }
        }
        else {
            voiceSystem.playBleep = PipelineState.listenForWakeword;
            flutterUIChannel.updateSpinner(value: false)
            try! voiceSystem.startWakeword();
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
            try! voiceSystem.startWakeword();
        } else if(voiceSystem.playBleep == PipelineState.recordAudio) {
            voiceSystem.recordAudio()
        } else if(voiceSystem.playBleep == PipelineState.listenForIntent){
            voiceSystem.listenForIntents(handler: handleIntentSpeechRecognized);
        }
    }
    func speechRecognitionHandler(recognizer: SPXSpeechRecognizer, result: SPXSpeechRecognitionEventArgs){
        print("Speech Recognized but not handled:")
        print(result.result.text!)
    }
    func stopTimer() {
        print("[IOS] Stopping timer..")
        timer?.invalidate()
        timer = Timer()
        timerCount = 0;
        timerActive = false;
        DispatchQueue.main.async {
            self.protocolChannel.invokeMethod("updateTimer", arguments: 0);
        }
    }
    
    func _setTimer(number: Int, secondNumber: Int){
        if(!timerActive){
            if number != -1 {
                if secondNumber != -1 {
                    print("Extracted value: \(number)")
                    print("Extracted value: \(secondNumber)")
                    speakText(inputText: "\(protocolModeConfig.starting_timer_for) \(number) \(protocolModeConfig.minutes_text) \(protocolModeConfig.and_text) \(secondNumber) \(protocolModeConfig.seconds_text)")
                } else {
                    print("Extracted value: \(number)")
                    speakText(inputText: "\(protocolModeConfig.starting_timer_for) \(number) \(protocolModeConfig.minutes_text)")
                }
                DispatchQueue.main.async {
                    var timerhasended = self.protocolModeConfig.your_timer_has_ended
                    var count = 60 * number
                    count = count + secondNumber;
                    self.timerActive = true
                    self.timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true, block: { [weak self] timer in
                        count -= 1
                        self?.flutterUIChannel.updateTimerUI(timeLeft: count)
                        self?.timerCount = count
                        if(count == 0){
                            self?.timerActive = false
                            self?.speakText(inputText: timerhasended)
                            timer.invalidate()
                        }
                    })
                }
        } else {
            if let inputText = SORRY_I_DIDNT_GET_THAT[protocolModeConfig.CURRENT_TTS_LANGUAGE] {
            speakText(inputText: inputText)
       }
        }
        } else {
            speakText(inputText: protocolModeConfig.there_is_already_a_timer_running)
        }
    }
    
    func _setTimerInSeconds(number: Int){
        if(!timerActive){
            if number != -1 {
            print("Extracted value: \(number)")
                speakText(inputText: "\(protocolModeConfig.starting_timer_for) \(number) \(protocolModeConfig.seconds_text)")
            DispatchQueue.main.async {
                var timerhasended = self.protocolModeConfig.your_timer_has_ended
                var count = number
                self.timerActive = true
                self.timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true, block: { [weak self] timer in
                    count -= 1
                    self?.flutterUIChannel.updateTimerUI(timeLeft: count)
                    self?.timerCount = count
                    if(count == 0){
                        self?.timerActive = false
                        self?.speakText(inputText: timerhasended)
                        timer.invalidate()
                    }
                })
            }
        } else {
            if let inputText = SORRY_I_DIDNT_GET_THAT[protocolModeConfig.CURRENT_TTS_LANGUAGE] {
            speakText(inputText: inputText)
       }
        }
        } else {
            speakText(inputText: protocolModeConfig.there_is_already_a_timer_running)
        }
    }
    func _updateTimer(){
        if(timerActive){
            if(timerCount > 60){
               var timeinMinutes = timerCount/60
                speakText(inputText: "\(protocolModeConfig.there_are)\(timeinMinutes) \(protocolModeConfig.minutes_and) \(timerCount % 60) \(protocolModeConfig.seconds_left)")
            } else {
                speakText(inputText: "\(protocolModeConfig.there_are) \(timerCount) \(protocolModeConfig.seconds_left)")
            }
        } else {
            speakText(inputText: protocolModeConfig.there_is_no_timer_running)
        }
    }
   
}
