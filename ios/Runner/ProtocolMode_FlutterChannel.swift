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
               let secondNumber = args["secondNumber"] as? Int {
                _setTimer(number: number, secondNumber: secondNumber)
            }
            break;
        case "setTimerSeconds":
            var number = call.arguments as! Int
            _setTimerInSeconds(number: number)
            break;
        case "timerUpdate":
            _updateTimer()
            break;
        case "stopTimer":
            if(timerActive){
                stopTimer()
                speakText(inputText: protocolModeConfig.your_timer_has_ended)
            } else {
                speakText(inputText: protocolModeConfig.there_is_no_timer_running)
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
