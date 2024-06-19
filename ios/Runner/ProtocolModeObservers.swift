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
                
                print("Processing your Note..");
                if let speaker = protocolModeConfig.LANGUAGE_SPEAKER[protocolModeConfig.CURRENT_PROTOCOL_TTS_LANGUAGE] {
                    
                    voiceSystem.speakText(inputText: protocolModeConfig.your_note_has_been_saved, speaker: speaker, currentLanguage: protocolModeConfig.CURRENT_LANGUAGE)
                } else {
                    print("[ProtocolMode] ObserveNoteRecorded called but speaker was null")
                }
                
            }
        }
    }
}
