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
        case "None":
                noIntentFound()
            break;
        default:
                noIntentFound()
            break;
        }
    }
}
