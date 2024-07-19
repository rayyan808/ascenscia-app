//
//  TableMode_Config.swift
//  Runner
//
//  Created by Rayyan Jafri on 26/05/2024.
//

import Foundation
class TableModeConfig {
    var CURRENT_TTS_LANGUAGE : String = "en-US"
    var CURRENT_VOICE_SPEED : String = "+0"
    var LANGUAGE_SPEAKER: [String: String] = ["en-US": "en-US-JennyNeural"]
    var sorry_i_didnt_get_that = "Sorry, I didn't get that"
    var positivePhrases = ["How can I help?", "What is the value?", "... This step contains a table, do you want to open it in table mode?"]
    var negativePhrases = ["Sorry, I didn't get that", "Table Complete", "Auto Mode Paused", "Invalid value", "I can\'t find that cell", "I can\'t find that column", "I can\'t find that row"]
    var input_cell_phrase = "♕"
    func loadTTSResponses() throws -> Void{
     
    }
}
