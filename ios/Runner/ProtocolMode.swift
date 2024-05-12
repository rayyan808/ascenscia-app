//
//  ProtocolMode.swift
//  Runner
//
//  Created by Rayyan Jafri on 09/05/2024.
//

import Foundation
class ProtocolMode : VoiceSystemImplementer {
    var intentFilter : String? = nil
    var timer : Timer? = nil;
    var timerActive :  Bool = false
    var timerCount : Int = 0
    var protocolModeConfig : ProtocolModeConfig = ProtocolModeConfig()
    var voiceSystem : VoiceSystem;
    func speakText(inputText: String) {
        <#code#>
    }
    
    init(voiceSystem: VoiceSystem) {
        self.voiceSystem = voiceSystem
        
        NotificationCenter.default.addObserver(self, selector: #selector(observeNoteRecorded(_:)), name: .audioRecordedNotification, object: nil);
    }
    
    func stopTimer() {
        print("[IOS] Stopping timer..")
        timer?.invalidate()
        timer = Timer()
        timerCount = 0;
        timerActive = false;
        DispatchQueue.main.async {
                activityChannel?.invokeMethod("updateTimer", arguments: 0);
        }
    }
    
    func speakTextProtocol(inputText: String) {
        if let speaker = protocolModeConfig.LANGUAGE_SPEAKER[protocolModeConfig.CURRENT_PROTOCOL_TTS_LANGUAGE] {
        // Remove underscores, and special characters
        var cleanText = inputText.replacingOccurrences(of: "_", with: " ").replacingOccurrences(of: "&", with: "&amp;").replacingOccurrences(of: "'", with: "&apos;").replacingOccurrences(of: ">", with: "&gt;").replacingOccurrences(of: "<", with: "&lt;").replacingOccurrences(of: "\"", with: "&quot;")
        var ssml = """
            <speak version="1.0" xmlns="http://www.w3.org/2001/10/synthesis" xml:lang="\(protocolModeConfig.CURRENT_PROTOCOL_TTS_LANGUAGE)">
                <voice name="\(speaker)">
                    <lexicon uri="https://lexiconssml.blob.core.windows.net/lexicon/lexicon.xml"/>
                    <prosody rate="\(protocolModeConfig.CURRENT_VOICE_SPEED).00%" pitch="+0Hz">
                        \(cleanText)
                    </prosody>
                </voice>
            </speak>
            """;
            
            voiceSystem.speakTextSSML(ssmlText: ssml, rawText: inputText, language: protocolModeConfig.CURRENT_PROTOCOL_TTS_LANGUAGE)
        }
        else {
            print("[ProtocolMode] LANGUAGE_SPEAKER not found!")
        }
    }
}
