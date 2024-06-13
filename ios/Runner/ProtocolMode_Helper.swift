//
//  ProtocolMode_Helper.swift
//  Runner
//
//  Created by Rayyan Jafri on 14/05/2024.
//

import Foundation
extension ProtocolMode {
    
    func parseSpeaker() throws -> String {
        if let extractedValue = protocolModeConfig.LANGUAGE_SPEAKER[protocolModeConfig.CURRENT_PROTOCOL_TTS_LANGUAGE] {
            return extractedValue;
        } else {
            throw RuntimeError("[Protocol Mode] Failed to initialize without LANGUAGE_SPEAKER");
        }
    }
}
