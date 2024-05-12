//
//  ProtocolMode_FlutterChannel.swift
//  Runner
//
//  Created by Rayyan Jafri on 09/05/2024.
//

import Foundation
extension ProtocolMode {
    
    private func updateTimerUI(timeLeft: Int){
        self.timerCount = timeLeft
     DispatchQueue.main.async {
                activityChannel?.invokeMethod("updateTimer", arguments: timeLeft);
            }
    }
    func handleIntentRecognized(intentID: String, number: Int?, secondNumber: Int?){
        print("Intent Recognized: " + intentID);
        if(intentFilter != nil){
            if(intentID != intentFilter){
                //Filter is enabled and the intent given was invalid
                speakText(inputText: "This was not the intent you should speak.");
            } else {
                DispatchQueue.main.async {
                    activityChannel?.invokeMethod("intentCaught", arguments: nil)
                }
                //Filter is enabled and the intent is valid
                if(intentFilter == "makeANote"){
                    makeANote();
                }
                intentFilter = nil;
            }
            return; //Exit routine
        }
        switch intentID {
       case "None":
            speakText(inputText: protocolModeConfig.sorry_i_didnt_get_that);
            break;
        case "startProtocol":
            DispatchQueue.main.async {
                activityChannel?.invokeMethod("startProtocol", arguments: nil, result: {(result:Any?) -> () in
                    if let x = result as? String{
                        print("speaking started");
                        self.speakTextProtocol(inputText: x);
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
                    activityChannel?.invokeMethod("labOperatorCommand", arguments: "print")
                }
            break;
        case "uberspringen":
            speakText(inputText: "OK, ich überspringe diese sub-step");
            DispatchQueue.main.async {
                    activityChannel?.invokeMethod("labOperatorCommand", arguments: "next")
                }
            break;
        case "bestatigen":
            speakText(inputText: "Bestätigen");
            DispatchQueue.main.async {
                    activityChannel?.invokeMethod("labOperatorCommand", arguments: "print")
                }
            break;
        case "pause":
                speakText(inputText: "Ich pausiere diese workflow");
                DispatchQueue.main.async {
                    activityChannel?.invokeMethod("labOperatorWorkflowRunStatePatch", arguments: false)
                }
            break;
        case "start":
                speakText(inputText: "Ich starte diese workflow");
                DispatchQueue.main.async {
                    activityChannel?.invokeMethod("labOperatorWorkflowRunStatePatch", arguments: true)
                }
            break;
        case "done":
            speakText(inputText: "performing done command for this substep");
            DispatchQueue.main.async {
                    activityChannel?.invokeMethod("labOperatorCommand", arguments: "done")
                }
            break;
        case "eln":
            speakText(inputText: "sending to notebook");
            DispatchQueue.main.async {
                    activityChannel?.invokeMethod("labOperatorCommand", arguments: "eln")
                }
            break;
        case "print":
            speakText(inputText: "performing print command for this substep");
            DispatchQueue.main.async {
                    activityChannel?.invokeMethod("labOperatorCommand", arguments: "print")
                }
            break;
        case "update":
            speakText(inputText: "syncing with laboperator");
            DispatchQueue.main.async {
                    activityChannel?.invokeMethod("laboperatorSync", arguments: "print")
                }
            break;
        case "setTimer":
            if(!timerActive){
                if number != -1{
                    if secondNumber != -1 {
                        print("Extracted value: \(number!)")
                        print("Extracted value: \(secondNumber!)")
                        speakText(inputText: "\(starting_timer_for) \(number!) \(minutes_text) \(and_text) \(secondNumber!) \(seconds_text)")
                    } else {
                        print("Extracted value: \(number!)")
                        speakText(inputText: "\(starting_timer_for) \(number!) \(minutes_text)")
                    }
                DispatchQueue.main.async {
                    var timerhasended = protocolModeConfig.your_timer_has_ended
                    var count = 60 * number!
                    if secondNumber != nil {
                        count = count + secondNumber!;
                    }
                    self.timerActive = true
                    self.timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true, block: { [weak self] timer in
                        count -= 1
                        self?.updateTimerUI(timeLeft: count)
                        if(count == 0){
                            self?.timerActive = false
                            self?.speakText(inputText: timerhasended)
                            timer.invalidate()
                        }
                    })
                }
            } else {
                if let inputText = SORRY_I_DIDNT_GET_THAT[CURRENT_TTS_LANGUAGE] {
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
                    speakText(inputText: "\(protocolModeConfig.starting_timer_for) \(number!) \(seconds_text)")
                DispatchQueue.main.async {
                    var timerhasended = protocolModeConfig.your_timer_has_ended
                    var count = number!
                    self.timerActive = true
                    self.timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true, block: { [weak self] timer in
                        count -= 1
                        self?.updateTimerUI(timeLeft: count)
                        if(count == 0){
                            self?.timerActive = false
                            self?.speakText(inputText: timerhasended)
                            timer.invalidate()
                        }
                    })
                }
            } else {
                if let inputText = SORRY_I_DIDNT_GET_THAT[CURRENT_TTS_LANGUAGE] {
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
                        activityChannel?.invokeMethod("sampleSearch", arguments: indexAdjustedResult, result: {(result:Any?) -> () in
                            if let x = result as? String{
                                if(x != protocolModeConfig.invalid_sample_number){
                                    self.speakText(inputText: x);
                                } else {
                                    self.speakText(inputText: self.invalid_sample_number);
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
                    activityChannel?.invokeMethod("switchProtocol", arguments: indexAdjustedResult);
                }
            } else {
                speakText(inputText: protocolModeConfig.invalid_sample_number );
            }
            break;
        /* ============= INTENT: MAKE A (STEP) NOTE ==================*/
        case "makeAStepNote":
            allocateVAD()
            DispatchQueue.main.async {
            activityChannel?.invokeMethod("makeAStepNote", arguments: nil, result: {(result:Any?) -> () in
                if let x = result as? String{
                    if(x == protocolModeConfig.make_a_step_note){
                        self.makingNote = true;
                        self.updateStopNoteButton(value: true)
                    }
                    self.speakText(inputText: x);
                    }
            });
        }
        break;
    case "next":
        /*======== INTENT: NEXT STEP ===================*/
        DispatchQueue.main.async {
            activityChannel?.invokeMethod("next", arguments: nil,result: {
                (result:Any?) -> () in
                if let x = result as? String{
                    self.speakTextProtocol(inputText: x);
                    
                }
            });
        }
        break;
    case "previous":
        /*======== INTENT: PREVIOUS STEP ===================*/
        DispatchQueue.main.async {
            activityChannel?.invokeMethod("previous", arguments: nil,result: {
                (result:Any?) -> () in
                if let x = result as? String{
                    self.speakTextProtocol(inputText: x);
                }
            });
        }
        break;
    case "repeat":
        DispatchQueue.main.async {
        /*======== INTENT: NAVIGATE STEP ===================*/
            activityChannel?.invokeMethod("repeat", arguments: nil,result: {
                (result:Any?) -> () in
                if let x = result as? String{
                    self.speakTextProtocol(inputText: x);
                    
                }
            });
        }
        break;
        /*============ INTENT: JUMP TO A STEP NUMBER =============*/
    case "jump":
        print("in the jump intent");
        DispatchQueue.main.async {
            activityChannel?.invokeMethod("jump", arguments: number, result: {
                (result:Any?) -> () in
                if let x = result as? String{
                    self.speakTextProtocol(inputText: x);
                }
            })
        }
        break;
        /* =============== INENT: MAKE A NOTE ===============*/
    case "makeANote":
        makeANote();
        break;
        /* ================ BASE CASE INTENT NOT RECOGNIZED =============*/
    case "None":
            if(intentOverride){
                intentOverride = false
                playBleep = -1;
                print("Playing Negative Beep..");
                playAudio(negativeBeep!);
                lastSpoken = "";
            }else {
                speakText(inputText: protocolModeConfig.sorry_i_didnt_get_that);
            }
        break;
    default:
            if(intentOverride){
                intentOverride = false
                playBleep = -1;
                print("Playing Negative Beep..");
                playAudio(negativeBeep!);
                lastSpoken = "";
            }else {
                if let inputText = SORRY_I_DIDNT_GET_THAT[CURRENT_TTS_LANGUAGE] {
                speakText(inputText: inputText)
           }
            }
        break;
        }
    }
}
