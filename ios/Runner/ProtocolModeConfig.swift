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
    var your_note_has_been_saved = "Your note has been saved";
    var invalid_sample_number = "Invalid sample number";
    var sorry_i_didnt_get_that = "Sorry, I didn't get that";
    var questionPhrases: [String] = ["... This step contains a table, do you want to open it in table mode?", "... Este paso contiene una tabla, ¿quieres abrirla en modo tabla?", "... Cette étape contient un tableau, voulez-vous l'ouvrir en mode tableau ?", "... Dieser Schritt enthält eine Tabelle, möchten Sie sie im Tabellenmodus öffnen?", "... Tämä vaihe sisältää taulukon, haluatko avata sen taulukkotilassa?", "... Deze stap bevat een tabel, wil je die openen in tabelmodus?", "... This step contains a timer, do you want to start it now?", "... Este paso contiene un temporizador, ¿quieres iniciarlo ahora?", "... Cette étape contient un minuteur, voulez-vous le démarrer maintenant ?", "... Dieser Schritt enthält einen Timer, möchten Sie ihn jetzt starten?", "... Tämä vaihe sisältää ajastimen, haluatko käynnistää sen nyt?", "... Deze stap bevat een timer, wil je die nu starten?"];
    var errorMessages = ["Sorry, I didn't get that", "You can't make a step note until you start the protocol.","I can't recognize this number.","I can't find a step with this number","This experiment doesn't have a protocol","There are no steps before this one.","There are no steps after this one.",
                                 "This was not the intent you should speak.", "You did not start the protocol yet."];
    var positivePhrases = ["How can I help?", "What is your note?", "What is your step note?", "¿Cuál es su nota?", "Wie lautet Ihre Notiz?", "Quelle est votre note?", "¿Cuál es su nota de paso?", "Wie lautet Ihre Schrittnotiz", "Quelle est votre note d'étape ?"]
    var negativePhrases = ["Sorry, I didn't get that", "Sorry, dat begrijp ik niet.", "Tu nota ha sido guardada", "Ihre Notiz wurde gespeichert", "Votre note a été enregistrée", "Je notitie is opgeslagen.", "This was not the intent you should speak.","Your note has been saved", "Invalid sample number", "Allright, staying here", "Ok, I won\'t start the timer", "This step does not have a timer", "Este paso no tiene un temporizador", "Cette étape n'a pas de minuteur", "Dieser Schritt hat keinen Timer", "Tässä vaiheessa ei ole ajastinta", "Deze stap heeft geen timer",  "Ok, I won't start the timer", "Ok, no iniciaré el temporizador", "D'accord, je ne vais pas démarrer le minuteur", "Okay, ich werde den Timer nicht starten", "Ok, en käynnistä ajastinta", "Oké, ik zal de timer niet starten",
    "This step does not have a timer", "Este paso no tiene un temporizador", "Cette étape n'a pas de minuteur", "Dieser Schritt hat keinen Timer", "Tässä vaiheessa ei ole ajastinta", "Deze stap heeft geen timer", "Allright. When you are ready, wake me up and say start step timer!", "Muy bien. Cuando estés listo, despiértame y di iniciar temporizador de paso!", "D'accord. Quand tu es prêt, réveille-moi et dis démarrer le minuteur de l'étape !", "In Ordnung. Wenn du bereit bist, weck mich auf und sage Schritt-Timer starten!", "Selvä. Kun olet valmis, herätä minut ja sano aloita vaiheen ajastin!", "Oké. Wanneer je klaar bent, maak me wakker en zeg start stap timer!"]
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
