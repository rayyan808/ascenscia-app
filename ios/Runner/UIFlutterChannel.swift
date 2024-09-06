//
//  UIFlutterChannel.swift
//  Runner
//
//  Created by Rayyan Jafri on 15/05/2024.
//

import Foundation
class UIFlutterChannel {
    
    private var UIChannel: FlutterMethodChannel;
    
    init(channel: FlutterMethodChannel) {
        self.UIChannel = channel
    }
    
    func updateSpinner(value: Bool){
         DispatchQueue.main.async {
             self.UIChannel.invokeMethod("toggleSpinner", arguments: value);
         }
    }

    func updateSpinnerTable(value: Bool){
         DispatchQueue.main.async {
             self.UIChannel.invokeMethod("toggleSpinnerTable", arguments: value);
         }
    }
    
    func notifyClient(toast: String) -> Void {
        DispatchQueue.main.async {
            self.UIChannel.invokeMethod("notifyClient", arguments: toast);
        }
    }
    
    func updateStopNoteButton(value: Bool) {
        DispatchQueue.main.async {
            self.UIChannel.invokeMethod("toggleStopButton", arguments: value);
        }
    }
    func updateTimerUI(timeLeft: Int, timerNumber: Int){
        if(timerNumber == 1){
            DispatchQueue.main.async {
                self.UIChannel.invokeMethod("updateTimer", arguments: timeLeft);
            }
        }
        if (timerNumber == 2){
            DispatchQueue.main.async {
                self.UIChannel.invokeMethod("updateTimerTwo", arguments: timeLeft);
            }
        }
        if (timerNumber == 3){
            DispatchQueue.main.async {
                self.UIChannel.invokeMethod("updateTimerThree", arguments: timeLeft);
            }
        }
       
    }
}
