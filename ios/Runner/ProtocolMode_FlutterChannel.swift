//
//  ProtocolMode_FlutterChannel.swift
//  Runner
//
//  Created by Rayyan Jafri on 09/05/2024.
//

import Foundation
import Flutter
extension ProtocolMode {
    
    func methodChannelHandler(call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "makeANote":
            print("Flutter called makeANote")
            voiceSystem.playBleep = PipelineState.recordAudio;
            voiceSystem.makeANote(speechText: protocolModeConfig.make_a_note, speaker: speaker, language: protocolModeConfig.CURRENT_LANGUAGE);
            speakText(inputText: protocolModeConfig.make_a_note);
            
            break;
        case "makeAStepNote":
            voiceSystem.allocateVAD()
            var speechText = call.arguments as! String
            self.voiceSystem.makingNote = true
            self.flutterUIChannel.updateStopNoteButton(value: true)
            self.speakText(inputText: speechText);
            break;
        case "setTimer":
            if let args = call.arguments as? Dictionary<String, Any>,
               let number = args["number"] as? Int,
               let secondNumber = args["secondNumber"] as? Int{
                if(!timerRunning){
                    self.setTimer(number: number, secondNumber: secondNumber, timerNumber: 1, inSeconds: false)
                } else{
                    if(!timerTwoRunning){
                        self.setTimer(number: number, secondNumber: secondNumber, timerNumber: 2, inSeconds: false)
                        } else{
                            if(!timerThreeRunning){
                                self.setTimer(number: number, secondNumber: secondNumber, timerNumber: 3, inSeconds: false)
                            } else {
                                    speakText(inputText: protocolModeConfig.maximum_timers_reached)
                            }
                        }
                    }
        } 
            break;
        case "setTimerSeconds":
             if let args = call.arguments as? Dictionary<String, Any>,
               let number = args["number"] as? Int {
            if(!timerRunning){
                self.setTimer(number: number, secondNumber: -1, timerNumber: 1, inSeconds: true)
                } else{
                    if(!timerTwoRunning){
                        self.setTimer(number: number, secondNumber: -1, timerNumber: 2, inSeconds: true)
                        } else{
                            if(!timerThreeRunning){
                                self.setTimer(number: number, secondNumber: -1, timerNumber: 3, inSeconds: true)
                            } else {
                                    speakText(inputText: protocolModeConfig.maximum_timers_reached)
                            }
                        }
                    } 
               }
            break;
        case "timerUpdate":
            var timerUpdate = ""
            print("\(timerRunning), \(timerTwoRunning)")
            if timerRunning {
                var timeLeftInMinutes = timeLeft/60
                var timeLeftInSeconds = timeLeft % 60
                if timeLeftInMinutes > 0 {
                    timerUpdate += "Timer 1: \(protocolModeConfig.there_are) \(timeLeftInMinutes) \(protocolModeConfig.minutes_and) \(timeLeftInSeconds) \(protocolModeConfig.seconds_left). "
                } else{
                    timerUpdate += "Timer 1: \(protocolModeConfig.there_are) \(timeLeftInSeconds) \(protocolModeConfig.seconds_left). "
                }
            }
        
            if timerTwoRunning {
                var timeLeftInMinutes = timeLeftTwo/60
                var timeLeftInSeconds = timeLeftTwo % 60
                if timeLeftInMinutes > 0 {
                    timerUpdate += "Timer 2: \(protocolModeConfig.there_are) \(timeLeftInMinutes) \(protocolModeConfig.minutes_and) \(timeLeftInSeconds) \(protocolModeConfig.seconds_left). "
                } else{
                    timerUpdate += "Timer 2: \(protocolModeConfig.there_are) \(timeLeftInSeconds) \(protocolModeConfig.seconds_left). "
                }
            }
            
            if timerThreeRunning {
                var timeLeftInMinutes = timeLeftThree/60
                var timeLeftInSeconds = timeLeftThree % 60
                if timeLeftInMinutes > 0 {
                    timerUpdate += "Timer 3: \(protocolModeConfig.there_are) \(timeLeftInMinutes) \(protocolModeConfig.minutes_and) \(timeLeftInSeconds) \(protocolModeConfig.seconds_left). "
                } else{
                    timerUpdate += "Timer 3: \(protocolModeConfig.there_are) \(timeLeftInSeconds) \(protocolModeConfig.seconds_left). "
                }
            }
            
            if !timerUpdate.isEmpty {
                voiceSystem.speakText(inputText: timerUpdate, speaker: speaker, currentLanguage: protocolModeConfig.CURRENT_LANGUAGE)
            } else {
                speakText(inputText: protocolModeConfig.there_is_no_timer_running)
            }
            break;
        case "stopTimer":
            if let args = call.arguments as? Dictionary<String, Any>,
               let number = args["number"] as? Int {
                if number > 0 && number < 4{
                    if(timerRunning || timerTwoRunning || timerThreeRunning){
                        stopTimer(number: number, silentKill: false)
                    } else {
                        speakText(inputText: protocolModeConfig.there_is_no_timer_running)
                    }
                } else{
                    speakText(inputText: protocolModeConfig.invalid_timer_number);
                }
            }
        break;
        case "cancelTimer":
        if let args = call.arguments as? Dictionary<String, Any> {
                print(args);
                let index = args["index"] as! Int 
                let silentKill = args["silentKill"] as! Bool
            try! stopTimer(number: index, silentKill: silentKill)
            }
        break;
        case "filterIntent":
            intentFilter = call.arguments as? String
            break;
        case "setNoProtocolMode":
            noProtocolMode = call.arguments as! Bool
            break;
        case "TTS":
            let speechText = call.arguments as! String
            speakText(inputText: speechText)
            break;
        case "setLanguageTTS":
            let str = call.arguments as! String
            print("[iOS] Setting the tts language to \(str)")
            protocolModeConfig.CURRENT_TTS_LANGUAGE = str
            try! protocolModeConfig.loadTTSResponses()
            break;
        case "setProtocolLanguageTTS":
            let str = call.arguments as! String
            print("[iOS] Setting the protocol tts language to \(str)")
            protocolModeConfig.CURRENT_PROTOCOL_TTS_LANGUAGE = str
            break;
        case "setLanguage":
            let str = call.arguments as! String
            print("[iOS] Setting the language to \(str)")
            protocolModeConfig.CURRENT_LANGUAGE = str;
            break;
        case "None":
                noIntentFound()
            break;
        default:
                noIntentFound()
            break;
        }
    }
}
