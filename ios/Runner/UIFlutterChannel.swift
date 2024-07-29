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
    func updateTimerUI(timeLeft: Int){
       // self.timerCount = timeLeft
     DispatchQueue.main.async {
                self.UIChannel.invokeMethod("updateTimer", arguments: timeLeft);
            }
    }
}
