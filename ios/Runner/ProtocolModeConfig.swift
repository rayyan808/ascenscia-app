//
//  ProtocolMode_swift
//  Runner
//
//  Created by Rayyan Jafri on 09/05/2024.
//

import Foundation
class ProtocolModeConfig {
    var make_a_step_note = "What is your step note?";
    var make_a_note = "What is your note?";
    var what_is_the_new_value: String = "What is the new value?";
    var your_note_has_been_saved = "Your note has been saved";
    var invalid_sample_number = "Invalid sample number";
    var sorry_i_didnt_get_that = "Sorry, I didn't get that";
    var questionPhrases: [String] = ["... This step contains a table, do you want to open it in table mode?", "... This step contains a timer, do you want to start it now?", "There is no cycle tracker active, do you want me to open one now?"];
    var errorMessages = ["Sorry, I didn't get that", "You can't make a step note until you start the protocol.","I can't recognize this number.","I can't find a step with this number","This experiment doesn't have a protocol","There are no steps before this one.","There are no steps after this one.",
                                 "This was not the intent you should speak.", "You did not start the protocol yet."];
    var positivePhrases = ["How can I help?", "What is your note?", "What is your step note?", "¿Cuál es su nota?", "Wie lautet Ihre Notiz?", "Quelle est votre note?", "¿Cuál es su nota de paso?", "Wie lautet Ihre Schrittnotiz", "Quelle est votre note d'étape ?", "What is the new value?", "¿Cuál es el nuevo valor?", "Wie lautet der neue Wert?", "Quelle est la nouvelle valeur?"]
    var negativePhrases = ["Sorry, I didn't get that", "This was not the intent you should speak.","Your note has been saved", "Invalid sample number", "Allright, staying here", "Ok, I won\'t start the timer", "This step does not have a timer"]
    var nuetralPhrases = [""]

    var VOICE_INPUT_LANGUAGE : String = "en-US"
    
    
    func loadTTSResponses(language: String) throws -> Void{
    print("Loading TTS Responses with: \(language)")
      if let text = WHAT_IS_YOUR_STEP_NOTE[language]{
          make_a_step_note = text
      } else{
          throw RuntimeError("Error loading in WHAT_IS_YOUR_STEP_NOTE")
      }
      if let text = WHAT_IS_YOUR_NOTE[language]{
          make_a_note = text
      }else{
        throw RuntimeError("Error loading in WHAT_IS_YOUR_NOTE")
      }
      if let text = WHAT_IS_THE_NEW_VALUE[language]{
          what_is_the_new_value = text
      }else{
        throw RuntimeError("Error loading in WHAT_IS_YOUR_NOTE")
      }
      if let text = YOUR_NOTE_HAS_BEEN_SAVED[language]{
          your_note_has_been_saved = text
      }else{
        throw RuntimeError("Error loading in YOUR_NOTE_HAS_BEEN_SAVED")
      }
      if let text = INVALID_SAMPLE_NUMBER[language]{
          invalid_sample_number = text
      }else{
        throw RuntimeError("Error loading in INVALID_SAMPLE_NUMBER")
      }
      if let text = SORRY_I_DIDNT_GET_THAT[language]{
          sorry_i_didnt_get_that = text
      }else{
        throw RuntimeError("Error loading in SORRY_I_DIDNT_GET_THAT")
      }
    }
    
}
