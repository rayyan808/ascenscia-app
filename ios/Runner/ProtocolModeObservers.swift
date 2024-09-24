//
//  ProtocolModeObservers.swift
//  Runner
//
//  Created by Rayyan Jafri on 12/05/2024.
//

import Foundation
extension ProtocolMode {
    @objc
    func observeNoteRecorded(_ notification: Notification) -> Void {
        guard let userInfo = notification.userInfo else {return}
        if let recorded = userInfo["recorded"] as? Bool {
            flutterUIChannel.updateStopNoteButton(value: !recorded)
            if(recorded){
                print("[Protocol Mode] Processing your Note..");
                voiceSystem.deactivateAudioSession()
                voiceSystem.speakText(inputText: protocolModeConfig.your_note_has_been_saved)
                
            }
        }
    }
}
