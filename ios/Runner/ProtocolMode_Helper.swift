//
//  ProtocolMode_Helper.swift
//  Runner
//
//  Created by Rayyan Jafri on 14/05/2024.
//

import Foundation
import AVFAudio
extension ProtocolMode {
    func deactivateAudioSession() {
        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setActive(false, options: .notifyOthersOnDeactivation)
        } catch let error as NSError {
            print("Error deactivating AudioSession: \(error.localizedDescription)")
        }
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
