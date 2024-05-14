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
    var starting_timer_for = "Starting timer for ";
    var minutes_text = "minutes";
    var seconds_text: String = "seconds";
    var your_note_has_been_saved = "Your note has been saved";
    var invalid_sample_number = "Invalid sample number";
    var there_is_no_timer_running = "There is no timer running";
    var your_timer_has_ended = "Your timer has ended";
    var there_is_already_a_timer_running = "There is already a timer running";
    var there_are = "There are ";
    var minutes_and = "minutes & ";
    var seconds_left = "Seconds left";
    var sorry_i_didnt_get_that = "Sorry, I didn't get that";
    var and_text : String = "and ";
    
    var luisAppID : String = "";
    
    var CURRENT_TTS_LANGUAGE : String = "en-US"
    var CURRENT_PROTOCOL_TTS_LANGUAGE : String = "en-US"
    var CURRENT_LANGUAGE : String = "en-US"
    var CURRENT_VOICE_SPEED : String = "+0"
    var LANGUAGE_SPEAKER: [String: String] = ["en-US": "en-US-JennyNeural", "es-ES": "es-ES-ElviraNeural", "de-DE": "de-DE-ElkeNeural", "fr-FR": "fr-FR-DeniseNeural"]
    
    private func loadTTSResponses() throws -> Void{
      if let text = WHAT_IS_YOUR_STEP_NOTE[CURRENT_TTS_LANGUAGE]{
          make_a_step_note = text
      } else{
          throw RuntimeError("Error loading in WHAT_IS_YOUR_STEP_NOTE")
      }
      if let text = WHAT_IS_YOUR_NOTE[CURRENT_TTS_LANGUAGE]{
          make_a_note = text
      }else{
        throw RuntimeError("Error loading in WHAT_IS_YOUR_NOTE")
      }
      if let text = STARTING_TIMER_FOR[CURRENT_TTS_LANGUAGE]{
          starting_timer_for = text
      }else{
        throw RuntimeError("Error loading in STARTING_TIMER_FOR")
      }
      if let text = MINUTES[CURRENT_TTS_LANGUAGE]{
          minutes_text = text
      }else{
        throw RuntimeError("Error loading in MINUTES")
      }
      if let text = YOUR_NOTE_HAS_BEEN_SAVED[CURRENT_TTS_LANGUAGE]{
          your_note_has_been_saved = text
      }else{
        throw RuntimeError("Error loading in YOUR_NOTE_HAS_BEEN_SAVED")
      }
      if let text = INVALID_SAMPLE_NUMBER[CURRENT_TTS_LANGUAGE]{
          invalid_sample_number = text
      }else{
        throw RuntimeError("Error loading in INVALID_SAMPLE_NUMBER")
      }
      if let text = THERE_IS_NO_TIMER_RUNNING[CURRENT_TTS_LANGUAGE]{
          there_is_no_timer_running = text
      }else{
        throw RuntimeError("Error loading in THERE_IS_NO_TIMER_RUNNING")
      }
      if let text = YOUR_TIMER_HAS_ENDED[CURRENT_TTS_LANGUAGE]{
          your_timer_has_ended = text
      }else{
        throw RuntimeError("Error loading in YOUR_TIMER_HAS_ENDED")
      }
      if let text = THERE_IS_ALREADY_A_TIMER_RUNNING[CURRENT_TTS_LANGUAGE]{
          there_is_already_a_timer_running = text
      }else{
        throw RuntimeError("Error loading in THERE_IS_ALREADY_A_TIMER_RUNNING")
      }
      if let text = THERE_ARE[CURRENT_TTS_LANGUAGE]{
          there_are = text
      }else{
        throw RuntimeError("Error loading in THERE_ARE")
      }
      if let text = MINUTES_AND[CURRENT_TTS_LANGUAGE]{
          minutes_and = text
      }else{
        throw RuntimeError("Error loading in MINUTES_AND")
      }
      if let text = SECONDS_LEFT[CURRENT_TTS_LANGUAGE]{
          seconds_left = text
      }else{
        throw RuntimeError("Error loading in SECONDS_LEFT")
      }
      if let text = SORRY_I_DIDNT_GET_THAT[CURRENT_TTS_LANGUAGE]{
          sorry_i_didnt_get_that = text
      }else{
        throw RuntimeError("Error loading in SORRY_I_DIDNT_GET_THAT")
      }
      if let text = AND[CURRENT_TTS_LANGUAGE]{
          and_text = text
      }else{
        throw RuntimeError("Error loading in AND")
      }
       if let text = SECONDS[CURRENT_TTS_LANGUAGE]{
           seconds_text = text
      }else{
        throw RuntimeError("Error loading in SECONDS")
      }
    }
    
}
