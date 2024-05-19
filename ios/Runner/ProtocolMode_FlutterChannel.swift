//
//  ProtocolMode_FlutterChannel.swift
//  Runner
//
//  Created by Rayyan Jafri on 09/05/2024.
//

import Foundation
extension ProtocolMode {
    
    func methodChannelHandler(call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "filterIntent":
            intentFilter = call.arguments as? String
            break;
        case "setNoProtocolMode":
            noProtocolMode = call.arguments as! Bool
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
        default:
            
            break;
        }
    }
    
    func handleLUISResponse(intentID: String, number: Int?, secondNumber: Int?){
        print("Intent Recognized: " + intentID);
        if(intentFilter != nil){
            if(intentID != intentFilter){
                //Filter is enabled and the intent given was invalid
               
                speakText(inputText: "This was not the intent you should speak.");
            } else {
                DispatchQueue.main.async {
                    self.protocolChannel.invokeMethod("intentCaught", arguments: nil)
                }
                //Filter is enabled and the intent is valid
                if(intentFilter == "makeANote"){
                    voiceSystem.makeANote(speechText: protocolModeConfig.make_a_note, speaker: speaker, language: protocolModeConfig.CURRENT_LANGUAGE);
                }
                intentFilter = nil;
            }
            return; //Exit routine
        }
        switch intentID {
            case "startProtocol":
                DispatchQueue.main.async {
                    self.protocolChannel.invokeMethod("startProtocol", arguments: nil, result: {(result:Any?) -> () in
                        if let x = result as? String{
                            print("speaking started");
                            self.speakText(inputText: x);
                        }
                    });
                }
                break;
            /* ============= INTENT: HELP ==================*/
            case "help":
                speakText(inputText: "I can help you in a lot of ways.. First you have to start your experiment by saying Start Protocol" +
                                    "Navigate your protocol with the commands Next Previous and Repeat..." +
                                    "You can also jump to a step by saying Jump to.. followed by the step you want to navigate to" +
                                    " Make notes by saying Make a note... or Make a note on a certain step by saying" +
                                    "Make a step note.. You can always check the help section, which is on the top right of this screen." +
                            "I hope you have a wonderful experiment!");
                break;
            /* ============= LAB OPERATOR COMMANDS ==================*/
            case "weiter":
                speakText(inputText: "Wir gehen jetzt weiter in das protokoll");
                DispatchQueue.main.async {
                        self.protocolChannel.invokeMethod("labOperatorCommand", arguments: "print")
                    }
                break;
            case "uberspringen":
                speakText(inputText: "OK, ich überspringe diese sub-step");
                DispatchQueue.main.async {
                        self.protocolChannel.invokeMethod("labOperatorCommand", arguments: "next")
                    }
                break;
            case "bestatigen":
                speakText(inputText: "Bestätigen");
                DispatchQueue.main.async {
                        self.protocolChannel.invokeMethod("labOperatorCommand", arguments: "print")
                    }
                break;
            case "pause":
                    speakText(inputText: "Ich pausiere diese workflow");
                    DispatchQueue.main.async {
                        self.protocolChannel.invokeMethod("labOperatorWorkflowRunStatePatch", arguments: false)
                    }
                break;
            case "start":
                    speakText(inputText: "Ich starte diese workflow");
                    DispatchQueue.main.async {
                        self.protocolChannel.invokeMethod("labOperatorWorkflowRunStatePatch", arguments: true)
                    }
                break;
            case "done":
                speakText(inputText: "performing done command for this substep");
                DispatchQueue.main.async {
                        self.protocolChannel.invokeMethod("labOperatorCommand", arguments: "done")
                    }
                break;
            case "eln":
                speakText(inputText: "sending to notebook");
                DispatchQueue.main.async {
                        self.protocolChannel.invokeMethod("labOperatorCommand", arguments: "eln")
                    }
                break;
            case "print":
                speakText(inputText: "performing print command for this substep");
                DispatchQueue.main.async {
                        self.protocolChannel.invokeMethod("labOperatorCommand", arguments: "print")
                    }
                break;
            case "update":
                speakText(inputText: "syncing with laboperator");
                DispatchQueue.main.async {
                        self.protocolChannel.invokeMethod("laboperatorSync", arguments: "print")
                    }
                break;
            case "setTimer":
                if(!timerActive){
                    if number != -1{
                        if secondNumber != -1 {
                            print("Extracted value: \(number!)")
                            print("Extracted value: \(secondNumber!)")
                            speakText(inputText: "\(protocolModeConfig.starting_timer_for) \(number!) \(protocolModeConfig.minutes_text) \(protocolModeConfig.and_text) \(secondNumber!) \(protocolModeConfig.seconds_text)")
                        } else {
                            print("Extracted value: \(number!)")
                            speakText(inputText: "\(protocolModeConfig.starting_timer_for) \(number!) \(protocolModeConfig.minutes_text)")
                        }
                    DispatchQueue.main.async {
                        var timerhasended = self.protocolModeConfig.your_timer_has_ended
                        var count = 60 * number!
                        if secondNumber != nil {
                            count = count + secondNumber!;
                        }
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
                break;
                case "setTimerSeconds":
                if(!timerActive){
                    if number != -1 {
                    print("Extracted value: \(number!)")
                        speakText(inputText: "\(protocolModeConfig.starting_timer_for) \(number!) \(protocolModeConfig.seconds_text)")
                    DispatchQueue.main.async {
                        var timerhasended = self.protocolModeConfig.your_timer_has_ended
                        var count = number!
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
                break;
            case "timerUpdate":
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
            case "stopTimer":
                if(timerActive){
                   stopTimer()
                    speakText(inputText: protocolModeConfig.your_timer_has_ended)
                } else {
                    speakText(inputText: protocolModeConfig.there_is_no_timer_running)
                }
            /*============== INTENT: SAMPLE SEARCH      ==================*/
            case "sampleSearch":
                if number != -1 {
                    print("Extracted value: \(number!)")
                    let indexAdjustedResult = number! - 1
                    if(indexAdjustedResult > -1) {
                        DispatchQueue.main.async {
                            self.protocolChannel.invokeMethod("sampleSearch", arguments: indexAdjustedResult, result: {(result:Any?) -> () in
                                if let x = result as? String{
                                    if(x != self.protocolModeConfig.invalid_sample_number){
                                        self.speakText(inputText: x);
                                    } else {
                                        self.speakText(inputText: self.protocolModeConfig.invalid_sample_number);
                                    }
                                }
                            });
                        }
                    } else { //Index out of bound
                        speakText(inputText: protocolModeConfig.invalid_sample_number );
                    }
                } else {
                    speakText(inputText: protocolModeConfig.invalid_sample_number );
                }
                break;
            /* ============= INTENT: SWITCH PROTOCOL ==================*/
            case "switchProtocol":
                if number != -1 {
                    print("Extracted intent value \(number!)")
                    let indexAdjustedResult = number! - 1
                    print(indexAdjustedResult)
                    DispatchQueue.main.async {
                        self.protocolChannel.invokeMethod("switchProtocol", arguments: indexAdjustedResult);
                    }
                } else {
                    speakText(inputText: protocolModeConfig.invalid_sample_number );
                }
                break;
            /* ============= INTENT: MAKE A (STEP) NOTE ==================*/
            case "makeAStepNote":
                voiceSystem.allocateVAD()
                DispatchQueue.main.async {
                    self.protocolChannel.invokeMethod("makeAStepNote", arguments: nil, result: {(result:Any?) -> () in
                    if let x = result as? String{
                        if(x == self.protocolModeConfig.make_a_step_note){
                            self.voiceSystem.makingNote = true
                            self.flutterUIChannel.updateStopNoteButton(value: true)
                        }
                        self.speakText(inputText: x);
                        }
                });
            }
            break;
        case "next":
            /*======== INTENT: NEXT STEP ===================*/
            DispatchQueue.main.async {
                self.protocolChannel.invokeMethod("next", arguments: nil,result: {
                    (result:Any?) -> () in
                    if let x = result as? String{
                        self.speakText(inputText: x);
                        
                    }
                });
            }
            break;
        case "previous":
            /*======== INTENT: PREVIOUS STEP ===================*/
            DispatchQueue.main.async {
                self.protocolChannel.invokeMethod("previous", arguments: nil,result: {
                    (result:Any?) -> () in
                    if let x = result as? String{
                        self.speakText(inputText: x);
                    }
                });
            }
            break;
        case "repeat":
            DispatchQueue.main.async {
            /*======== INTENT: NAVIGATE STEP ===================*/
                self.protocolChannel.invokeMethod("repeat", arguments: nil,result: {
                    (result:Any?) -> () in
                    if let x = result as? String{
                        self.speakText(inputText: x);
                        
                    }
                });
            }
            break;
            /*============ INTENT: JUMP TO A STEP NUMBER =============*/
        case "jump":
            print("in the jump intent");
            DispatchQueue.main.async {
                self.protocolChannel.invokeMethod("jump", arguments: number, result: {
                    (result:Any?) -> () in
                    if let x = result as? String{
                        self.speakText(inputText: x);
                    }
                })
            }
            break;
            /* =============== INENT: MAKE A NOTE ===============*/
        case "makeANote":
                voiceSystem.makeANote(speechText: protocolModeConfig.make_a_note, speaker: speaker, language: protocolModeConfig.CURRENT_LANGUAGE);
            break;
            /* ================ BASE CASE INTENT NOT RECOGNIZED =============*/
        case "None":
                if(voiceSystem.intentOverride){
                    voiceSystem.overrideIntent()
                } else {
                    speakText(inputText: protocolModeConfig.sorry_i_didnt_get_that);
                }
            break;
                /*
                 I found two cases, I don't thnk we use this one so i removed
               case "None":
                    speakText(inputText: protocolModeConfig.sorry_i_didnt_get_that);
                    break;*/
        default:
                if(voiceSystem.intentOverride){
                    voiceSystem.overrideIntent()
                } else {
                    speakText(inputText: protocolModeConfig.sorry_i_didnt_get_that);
                }
            break;
            }
        }
}
