//
//  VoiceSystemConfig.swift
//  Runner
//
//  Created by Rayyan Jafri on 09/05/2024.
//

import Foundation
class VoiceSystemConfig {
    var CURRENT_TTS_LANGUAGE : String = "en-US"
    var CURRENT_PROTOCOL_TTS_LANGUAGE : String = "en-US"
    var CURRENT_LANGUAGE : String = "en-US"
    
    var your_note_has_been_saved = "Your note has been saved";
    var errorMessages = ["Sorry I didn't get that", "You can't make a step note until you start the protocol.","I can't recognize this number.","I can't find a step with this number","This experiment doesn't have a protocol","There are no steps before this one.","There are no steps after this one.",
                                 "This was not the intent you should speak.", "You did not start the protocol yet.","You did not start a timer.","You already have a timer active"];
    var positivePhrases = ["How can I help?", "What is your note?", "What is your step note?", "¿Cuál es su nota?", "Wie lautet Ihre Notiz?", "Quelle est votre note?", "¿Cuál es su nota de paso?", "Wie lautet Ihre Schrittnotiz", "Quelle est votre note d'étape ?"]
    var negativePhrases = ["Sorry I didn't get that", "This was not the intent you should speak.", "Starting timer", "Your note has been saved", "Invalid sample number", "There is already a timer running",
    "Número de muestra no válido", " Ungültige Musternummer", "Numéro d'échantillon non valide",
    "Ya hay un temporizador en marcha", "Es läuft bereits ein Timer", "Une minuterie est déjà en cours",
    "Désolé, je n'ai pas compris.", "Entschuldigung, das habe ich nicht verstanden.", "Perdón, no lo entendí",
    "Tu nota ha sido guardada", "Ihre Notiz wurde gespeichert", "Votre note a été enregistrée"]
    var nuetralPhrases = ["Your timer has ended", "Su temporizador ha terminado", " Ihr Timer ist abgelaufen", "Votre minuterie est terminée"]
    
}
