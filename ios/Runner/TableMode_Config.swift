//
//  TableMode_Config.swift
//  Runner
//
//  Created by Rayyan Jafri on 26/05/2024.
//

import Foundation
class TableModeConfig {
    var CURRENT_TTS_LANGUAGE : String = "en-US"
    var LANGUAGE_SPEAKER: [String: String] = ["en-US": "en-US-JennyNeural"]
    var sorry_i_didnt_get_that = "Sorry, I didn't get that"
    var positivePhrases = ["How can I help?", "what is the"]
    var negativePhrases = ["Sorry I didn't get that", "Table finished"]
    var input_cell_phrase = "what is the"
    func loadTTSResponses() throws -> Void{
     
    }
}
