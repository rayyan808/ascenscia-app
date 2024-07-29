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
    var questionPhrases: [String] = ["do you want to sync this table with the ELN and go back to the protocol?"];
    var positivePhrases = ["How can I help?", "What is the value?"]
    var negativePhrases = ["Sorry, I didn't get that", "Table Complete", "Auto Mode Paused", "Invalid value", "I can\'t find that cell", "I can\'t find that column", "I can\'t find that row", "Allright, staying here"]
    var input_cell_phrase = "♕"
    func loadTTSResponses() throws -> Void{
     
    }
}
