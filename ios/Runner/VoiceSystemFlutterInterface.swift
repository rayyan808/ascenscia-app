//
//  VoiceSystemFlutterInterface.swift
//  Runner
//
//  Created by Rayyan Jafri on 12/05/2024.
//

import Foundation
import Flutter
extension VoiceSystem {
    
    func toggleTTSActive(v: Bool){
        ttsActive = v;
        DispatchQueue.main.async {
         activityChannel?.invokeMethod("toggleSpeechActive", arguments: v)
         }
    }
    func updateStopNoteButton(value: Bool) {
        DispatchQueue.main.async {
            activityChannel?.invokeMethod("toggleStopButton", arguments: value);
        }
    }
    
    func activityHandler(call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "catchWakeword":
            catchWakeword = call.arguments as! Bool
            break;
        case "stopTTS":
            try! synthesizer?.stopSpeaking()
            break;
        case "stopASR":
            print("Stop ASR called")
            intentOverride = true
            try! intentRecognizer?.stopContinuousRecognition()
            break;
        case "setAzureConfig":
            if let args = call.arguments as? Dictionary<String, Any> {
                print(args);
                onPremiseMode = args["onPremiseMode"] as! Bool
                if(!onPremiseMode){
                    subscriptionKey = args["subscriptionKey"] as! String
                    region = args["region"] as! String
                } else {
                    azureTTSEndpoint = args["azureTTSEndpoint"] as! String
                    azureSTTEndpoint = args["azureSTTEndpoint"] as! String
                }
            }
            result(true);
            break;
        case "setSTTEndpoint":
            break;
        case "setVoiceSpeed":
            let str = call.arguments as! String
            print("[iOS] Setting the voice speed to \(str)")
            CURRENT_VOICE_SPEED = str;
            break;
        case "setLanguageTTS":
            let str = call.arguments as! String
            print("[iOS] Setting the tts language to \(str)")
            CURRENT_TTS_LANGUAGE = str
            try! loadTTSResponses()
            break;
        case "stopNote":
            audioQueueRecorder?.stopRecord()
            print("Stopping Stop Note Recognizer..")
            try! self.stopNoteRecognizer?.stopRecognitionAsync({(bool: Bool,err: Error?) -> Void in print(err?.localizedDescription)});
            break;
        case "releaseResources":
            print("Release Resource function is empty..")
            //try! synthesizer?.stopSpeaking()
            break;
        case "setWakeword":
            do {
                WAKEWORD_MODEL = call.arguments as! String
                let str = (call.arguments as! String).components(separatedBy: ".")[0]
                let model = URL(fileURLWithPath:Bundle.main.path(forResource: str, ofType: "table")!);
                wakewordModel = try SPXKeywordRecognitionModel(fromFile: model.path);
                result(true);
            } catch let error {
                print("Error during Custom wakeword set: " + error.localizedDescription);
                result(false);
            }
            break;
            //@TODO: Move both of these to ProtocolModeFlutterChannel
        case "startVoiceAssistant":
            if let args = call.arguments as? Dictionary<String, Any>,
            let speaker = args["speaker"] as? String,
                let luisAppID = args["luisAppID"] as? String,
            let currentLanguage = args["currentLanguage"] as? String {
                    togglePipeline(true, currentLanguage: currentLanguage, luisAppID: luisAppID, intentHandler: {})
                }
            break;
        case "stopVoiceAssistant":
            print("Stop voice assistant called..")
            if let args = call.arguments as? Dictionary<String, Any>,
            let speaker = args["speaker"] as? String,
                let luisAppID = args["luisAppID"] as? String,
            let currentLanguage = args["currentLanguage"] as? String {
                    togglePipeline(false, currentLanguage: currentLanguage, luisAppID: luisAppID, intentHandler: {})
                    stopTimer();
                }
            break;
        case "transcribeNote":
            let str = call.arguments as! String
            print("Transcribing File @ \(str)")
            let audioPath : URL = URL(fileURLWithPath: str, isDirectory: false)
            transcribeNote(audioPath: audioPath, flutterResult: result)
            break;
        case "deleteFile":
            let path = call.arguments as! String
            print("Deleting File @ \(path)")
            let audioURL : URL = URL.init(fileURLWithPath: path)
            do {
                    try FileManager.default.removeItem(atPath: path)
            } catch {
                result(false)
                break;
            }
            result(true)
            break;
        case "overrideWakeword":
            if(connectionStatus && ttsActive == false){
                print("Manually overriding wakeword..");
                 if(listeningForWakeword == true){
                    print("Stopping wakeword...");
                    listeningForWakeword = false;
                    self.healthyCancel = true
                    try! wakewordRecognizer?.stopRecognitionAsync({(bool: Bool,err: Error?) -> Void in print(err?.localizedDescription)})
                    //speakText(inputText: "How can I help?")
                    triggerIntentRecognition()
                } else {
                    //speakText(inputText: "How can I help?")
                    triggerIntentRecognition()
                }
            } else {
                updateSpinner(value: false)
            }
            break;
        case "TTS":
            print("[AppDelegate] TTS called from Flutter");
            ///Try to play audio for given string (if exists), else forward to TTS as last resort
            let x = call.arguments as! String;
            speakText(inputText: x);
            break;
        default:
            print("Method not implemented. ")
        }
        
    }
    /*===================== ACTIVITY-UI PATTERN ========================*/
    func updateSpinner(value: Bool){
     DispatchQueue.main.async {
         self.activityChannel?.invokeMethod("toggleSpinner", arguments: value);
            }
    }
    /*===================== ACTIVITY-UI PATTERN ========================*/
    
    /* Check if both assets have been sent to flutter, and call finalization "FinishNote" */
    func checkProcess() -> Void {
        if(noteTakingProcess == 2){
            noteTakingProcess = 0;
            
            self.speakText(inputText: "Your note was added.", speaker: noteProcessSpeaker, currentLanguage: noteProcessLanguage);
            print("Sending Transcript + Audio to Flutter...")
            DispatchQueue.main.async {
                self.activityChannel?.invokeMethod("finishNote", arguments: nil, result: {(result) -> () in
                    print("Note has been sent to UI")
                });
            }
        }
    }
}
