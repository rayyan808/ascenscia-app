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
        /*====================== TIMER ========================*/
     var timer : Timer? = nil;
     var timerTwo : Timer? = nil;
     var timerThree : Timer? = nil;

     var timerRunning :  Bool = false
     var timerTwoRunning :  Bool = false
     var timerThreeRunning :  Bool = false

     var timerNotification :  Bool = false
     var timerNotificationTwo :  Bool = false
     var timerNotificationThree :  Bool = false

     var timeLeft : Int = 0
     var timeLeftTwo : Int = 0
     var timeLeftThree : Int = 0
      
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
        var ssml = voiceSystem.formatIntoSSML(text: inputText)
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
        if(voiceSystem.lastSpoken == protocolModeConfig.make_a_note || voiceSystem.lastSpoken == protocolModeConfig.make_a_step_note){
            voiceSystem.playBleep = PipelineState.recordAudio
            audioSystem.playBleep(positive: true, callback: audioPlayerDidFinishPlaying)
            return;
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
                if foundQuestionPhrase == "... This step contains a calculation, shall i calculate it for you?" {
                    DispatchQueue.main.async {
                        self.protocolChannel.invokeMethod("intentFilter", arguments: ["lastIntent": "conferenceTableStep", "intentFilter": "confirmYesNo"])
                    }
                    voiceSystem.playBleep = PipelineState.listenForIntent;
                    voiceSystem.lastSpoken = "";
                    print("Playing Positive Beep..");
                    audioSystem.playBleep(positive: true, callback: audioPlayerDidFinishPlaying)
                    return;
                }
                if foundQuestionPhrase ==  "... Do you want me to set a timer?" {
                    DispatchQueue.main.async {
                        self.protocolChannel.invokeMethod("intentFilter", arguments: ["lastIntent": "conferenceTimerStep", "intentFilter": "confirmYesNo"])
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
        }
    }
    func speechRecognitionHandler(recognizer: SPXSpeechRecognizer, result: SPXSpeechRecognitionEventArgs){
        print("Speech Recognized but not handled:")
        print(result.result.text!)
    }
    
    
    func setTimer(number: Int, secondNumber: Int, timerNumber: Int, inSeconds: Bool) {
        if number != -1{
            if secondNumber != -1 {
                print("Extracted value: \(number)")
                print("Extracted value: \(secondNumber)")
                speakText(inputText: "Timer \(timerNumber) : \(protocolModeConfig.starting_timer_for) \(number) \(protocolModeConfig.minutes_text) \(protocolModeConfig.and_text) \(secondNumber) \(protocolModeConfig.seconds_text)")
            } else {
                print("Extracted value: \(number)")
                if(inSeconds){
                    speakText(inputText: "Timer \(timerNumber) : \(protocolModeConfig.starting_timer_for) \(number) \(protocolModeConfig.seconds_text)")
                } else {
                    speakText(inputText: "Timer \(timerNumber) : \(protocolModeConfig.starting_timer_for) \(number) \(protocolModeConfig.minutes_text)")
                }
            }

            DispatchQueue.main.async {
                if(timerNumber == 1){
                    var timerhasended = self.protocolModeConfig.timer_one_has_ended
                    var count = 0
                    if(inSeconds){
                        count = number
                    } else {
                        count = 60 * number
                        // ONLY ADD SECOND NUMBER IF ITS MINUTES AND SECONDS
                        if secondNumber != -1 {
                        count = count + secondNumber;
                        }
                    }

                    self.timerRunning = true
                    self.timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true, block: { [weak self] timer in
                        count -= 1
                        self?.timeLeft = count
                        self?.flutterUIChannel.updateTimerUI(timeLeft: count, timerNumber: 1)
                        if(count == 0){
                            self?.timerRunning = false
                            if(self?.voiceSystem.ttsActive == true){
                                self?.timerNotification = true;
                            }else{
                                self?.speakText(inputText: timerhasended)
                            }
                            timer.invalidate()
                        }
                    })
                }
                if(timerNumber == 2){
                    var timerhasended = self.protocolModeConfig.timer_two_has_ended
                    var count = 0
                    if(inSeconds){
                        count = number
                    } else {
                        count = 60 * number
                        // ONLY ADD SECOND NUMBER IF ITS MINUTES AND SECONDS
                        if secondNumber != -1 {
                        count = count + secondNumber;
                        }
                    }
                    self.timerTwoRunning = true
                    self.timerTwo = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true, block: { [weak self] timerTwo in
                        count -= 1
                        self?.timeLeftTwo = count
                        self?.flutterUIChannel.updateTimerUI(timeLeft: count, timerNumber: 2)
                        if(count == 0){
                            self?.timerTwoRunning = false
                            if(self?.voiceSystem.ttsActive == true){
                                self?.timerNotificationTwo = true;
                            } else {
                                self?.speakText(inputText: timerhasended)
                            }
                            timerTwo.invalidate()
                        }
                    })
                }
                if(timerNumber == 3){
                    var count = 0
                    var timerhasended = self.protocolModeConfig.timer_three_has_ended
                    if(inSeconds){
                        count = number
                    } else {
                        count = 60 * number
                        // ONLY ADD SECOND NUMBER IF ITS MINUTES AND SECONDS
                        if secondNumber != -1 {
                        count = count + secondNumber;
                        }
                    }
                    self.timerThreeRunning = true
                    self.timerThree = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true, block: { [weak self] timerThree in
                        count -= 1
                        self?.timeLeftThree = count
                        self?.flutterUIChannel.updateTimerUI(timeLeft: count, timerNumber: 3)
                        if(count == 0){
                            self?.timerThreeRunning = false
                            if(self?.voiceSystem.ttsActive == true){
                                self?.timerNotificationThree = true
                            }else{
                                self?.speakText(inputText: timerhasended)
                            }
                            timerThree.invalidate()
                        }
                    })
                }
                }
        } else {
            speakText(inputText: protocolModeConfig.sorry_i_didnt_get_that)
        }
    }

     func stopTimer(number: Int, silentKill: Bool) {
         print("Stop timer called");
        DispatchQueue.main.async {
            switch number {
            case 1:
                if self.timerRunning {
                    self.timeLeft = 0
                    self.timerRunning = false
                    self.timer?.invalidate()
                    self.flutterUIChannel.updateTimerUI(timeLeft: 0, timerNumber: 1)
                    if !silentKill {
                        self.speakText(inputText: self.protocolModeConfig.timer_one_cancelled)
                        }
                }
                else{
                    self.speakText(inputText: self.protocolModeConfig.invalid_timer_number)
                }
            case 2:
                if self.timerTwoRunning {
                    self.timeLeftTwo = 0
                    self.timerTwoRunning = false
                    self.timerTwo?.invalidate()
                    self.flutterUIChannel.updateTimerUI(timeLeft: 0, timerNumber: 2)
                    if !silentKill {
                        self.speakText(inputText: self.protocolModeConfig.timer_two_cancelled)
                        }
                }
                else{
                    self.speakText(inputText: self.protocolModeConfig.invalid_timer_number)
                }
            case 3:
                if self.timerThreeRunning {
                    self.timeLeftThree = 0
                    self.timerThreeRunning = false
                    self.timerThree?.invalidate()
                    self.flutterUIChannel.updateTimerUI(timeLeft: 0, timerNumber: 3)
                    if !silentKill {
                        self.speakText(inputText: self.protocolModeConfig.timer_three_cancelled)
                        }
                }
                else{
                    self.speakText(inputText: self.protocolModeConfig.invalid_timer_number)
                }
            default:
                break
            }
        }
    }
   
}
