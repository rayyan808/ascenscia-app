//
//  ProtocolMode.swift
//  Runner
//
//  Created by Rayyan Jafri on 09/05/2024.
//

import Foundation
import MicrosoftCognitiveServicesSpeech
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
    var speaker : String = "";
    
    init(voiceSystem: VoiceSystem, methodChannel: FlutterMethodChannel, flutterUIChannel: UIFlutterChannel) throws {
        self.voiceSystem = voiceSystem
        self.flutterUIChannel = flutterUIChannel
        self.protocolChannel = methodChannel
        self.protocolChannel.setMethodCallHandler(methodChannelHandler)
        speaker = try! parseSpeaker()
        voiceSystem.setIntentHandler(handler: handleIntentSpeechRecognized)
        NotificationCenter.default.addObserver(self, selector: #selector(observeNoteRecorded(_:)), name: .audioRecordedNotification, object: nil);
    }
    
    func handleIntentSpeechRecognized(result: SPXSpeechRecognitionResult){
        print("Calling LUIS for utterance: \(String(describing: result.text))")
        if(result.text == ""){
            handleLUISResponse(intentID: "", number: 1, secondNumber: 1)
           
        } else {
            callLuisAPI(query: result.text!);
        }
    }
    
    func callLuisAPI(query: String) {
        var input : Dictionary<String, Any> = [:]
        input["query"] = query
        input["luisAppID"] = voiceSystem.luisAppID
        
        DispatchQueue.main.async {
            self.protocolChannel.invokeMethod("predictLUIS", arguments: input, result: {
                (result:Any?) ->  () in
                
                print("Got LUIS prediction response")
                print(result ?? "[PROTOCOL MODE][FATAL] LUIS RESPONSE IS EMPTY!");
                
                if let object = result as? Dictionary<String, Any>{
                    
                    let intent = object["intent"] as! String
                    let number = object["number"] as? Int
                    let secondNumber: Int? = object["secondNumber"] as? Int
                    
                    self.handleLUISResponse(intentID: intent, number: number, secondNumber: secondNumber);
                }
            });
        }
    }
    
    func speakText(inputText: String) {
        var cleanText = cleanUpTextForSSML(inputText: inputText)
        var ssml = formatIntoSSML(text: inputText)
        
        voiceSystem.speakTextSSML(ssmlText: ssml, rawText: inputText, language: protocolModeConfig.CURRENT_PROTOCOL_TTS_LANGUAGE)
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
    
   
}
