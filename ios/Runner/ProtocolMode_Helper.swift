//
//  ProtocolMode_Helper.swift
//  Runner
//
//  Created by Rayyan Jafri on 14/05/2024.
//

import Foundation
extension ProtocolMode {
    
    func cleanUpTextForSSML(inputText: String) -> String {
        return inputText.replacingOccurrences(of: "_", with: " ").replacingOccurrences(of: "&", with: "&amp;").replacingOccurrences(of: "'", with: "&apos;").replacingOccurrences(of: ">", with: "&gt;").replacingOccurrences(of: "<", with: "&lt;").replacingOccurrences(of: "\"", with: "&quot;")
    }
    
    func formatIntoSSML(text: String) -> String {
        return """
            <speak version="1.0" xmlns="http://www.w3.org/2001/10/synthesis" xml:lang="\(protocolModeConfig.CURRENT_PROTOCOL_TTS_LANGUAGE)">
                <voice name="\(speaker)">
                    <lexicon uri="https://lexiconssml.blob.core.windows.net/lexicon/lexicon.xml"/>
                    <prosody rate="\(protocolModeConfig.CURRENT_VOICE_SPEED).00%" pitch="+0Hz">
                        \(text)
                    </prosody>
                </voice>
            </speak>
            """;
    }
    
    func parseSpeaker() throws -> String {
        if let extractedValue = protocolModeConfig.LANGUAGE_SPEAKER[protocolModeConfig.CURRENT_PROTOCOL_TTS_LANGUAGE] {
            return extractedValue;
        } else {
            throw RuntimeError("[Protocol Mode] Failed to initialize without LANGUAGE_SPEAKER");
        }
    }
}
