//
//  ProtocolMode_FlutterChannel.swift
//  Runner
//
//  Created by Rayyan Jafri on 09/05/2024.
//

import Foundation
import Flutter
import ActivityKit
@available(iOS 16.1, *)
extension ProtocolMode {
    
    func methodChannelHandler(call: FlutterMethodCall, result: @escaping FlutterResult) {
        print(call.arguments);
        switch call.method {
        case "filterIntent":
            intentFilter = call.arguments as? String
            break;
        case "setNoProtocolMode":
            noProtocolMode = call.arguments as! Bool
            break;
        case "TTS":
            print("TTS called from flutter")
            let speechText = call.arguments as! String
            speakText(inputText: speechText)
            break;
        case "SSML":
            print("SSML called from flutter")
            let speechText = call.arguments as! String
            speakTextSSML(inputText: speechText)
            break;
        case "setLanguage":
            let str = call.arguments as! String
            print("[iOS] Setting the Voice Input Language to \(str)")
            protocolModeConfig.VOICE_INPUT_LANGUAGE = str;
            break;
        case "startTimer":
            if let args = call.arguments as? [String: String],
               let timerName = args["timerName"],
               let timeLeft = args["timeLeft"] {
                LiveActivityManager.shared.startTimerActivity(result: result, timerName: timerName, timeLeft: timeLeft)
            } else {
                result(FlutterError(code: "INVALID_ARGUMENTS", message: "Invalid or missing timerName/timeLeft", details: nil))
            }
            break;
            
        case "timeLeft":
            if let args = call.arguments as? [String: String],
               let timerName = args["timerName"],
               let timeLeft = args["timeLeft"] {
                LiveActivityManager.shared.updateTimerActivity(timerName: timerName, timeLeft: timeLeft)
            } else {
                result(FlutterError(code: "INVALID_ARGUMENTS", message: "Invalid or missing timerName/timeLeft", details: nil))
            }
            break;
            
        case "stopTimer":
            if let args = call.arguments as? [String: String],
               let timerName = args["timerName"] {
                LiveActivityManager.shared.stopTimerActivity(timerName: timerName)
                result(nil)
            } else {
                result(FlutterError(code: "INVALID_ARGUMENTS", message: "Invalid or missing timerName", details: nil))
            }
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


