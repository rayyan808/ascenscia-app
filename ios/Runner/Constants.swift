//
//  NoteObject.swift
//  Runner
//
//  Created by Rayyan Jafri on 18/08/2021.
//

/*** THIS FILE SHOULD ONLY CONTAIN VARIABLES FOR APPDELEGATE AND THE CARE CASES THAT MUST BE  SHARED BY ALL COMPONENT CONFIG CLASSES */

import Foundation

func cleanUpTextForSSML(inputText: String) -> String {
    // Perform initial replacements for SSML escape characters
    var cleanedText = inputText
        .replacingOccurrences(of: "_", with: " ")
        .replacingOccurrences(of: "&", with: "&amp;")
        .replacingOccurrences(of: "'", with: "&apos;")
        .replacingOccurrences(of: ">", with: "&gt;")
        .replacingOccurrences(of: "<", with: "&lt;")
        .replacingOccurrences(of: "\"", with: "&quot;")
    
    // Define replacements for number + space + unit format
    let replacements: [String: String] = [
        #"(\d+)\sµl"# : "$1 microliters",
        #"(\d+)\s°C"# : "$1 degrees Celsius",
        #"(\d+)\smg"# : "$1 milligrams",
        #"(\d+)\sml"# : "$1 milliliters",
        #"(\d+)\sμl"# : "$1 microliters", // Alternative micro symbol
        #"(\d+)\sng"# : "$1 nanograms",
        #"(\d+)\sµg"# : "$1 micrograms",
        #"(\d+)\sμg"# : "$1 micrograms", // Alternative micro symbol
        #"(\d+)\sg(?=\s|$)"# : "$1 grams", // Ensure space or end after grams
        #"(\d+)\sM"# : "$1 molar",
        #"(\d+)\snM"# : "$1 nanomolar",
        #"(\d+)\sµM"# : "$1 micromolar",
        #"(\d+)\sμM"# : "$1 micromolar", // Alternative micro symbol
        #"(\d+)\spmol"# : "$1 picomoles",
        #"(\d+)\ss(?=\s|$)"# : "$1 seconds", // Ensure space or end after seconds
        #"(\d+)\smin(?=\s|$)"# : "$1 minutes", // Ensure space or end after minutes
        #"(\d+)\sh(?=\s|$)"# : "$1 hours" // Ensure space or end after hours
    ]
    
    // Apply replacements for units
    for (pattern, replacement) in replacements {
        let regex = try! NSRegularExpression(pattern: pattern)
        cleanedText = regex.stringByReplacingMatches(
            in: cleanedText,
            options: [],
            range: NSRange(location: 0, length: cleanedText.utf16.count),
            withTemplate: replacement
        )
    }
    
    return cleanedText
}





import Foundation
enum PipelineState {
    case listenForWakeword; //0
    case recordSpeech;
    case recordAudio;
    case listenForIntent;
}
extension Notification.Name {
static let makingNoteNotification = Notification.Name("co.elementa.makingNote")
static let ttsTranscriptNotification = Notification.Name("co.elementa.ttsTranscript")
static let audioPathNotification = Notification.Name("co.elementa.audioPath")
static let audioRecordedNotification = Notification.Name("co.elementa.recorded")
static let azureTranscriptNotification = Notification.Name("co.elementa.azureTranscript")
static let pipelineToggleNotification = Notification.Name("co.elementa.pipelineToggle")
static let voiceActivityNotification = Notification.Name("co.elemeneta.voiceActivity")
static let transcribeNotification = Notification.Name("co.elemeneta.transcribe")
static let audioBufferNotification = Notification.Name("co.elementa.audioBuffer")
}
let Thread_Group_TTS = DispatchGroup();
let Thread_Group_Command = DispatchGroup();
let Thread_Group_Note = DispatchGroup();

struct LuisPOSTMessage: Encodable {

    let appId: String
    let q: String

}

struct RuntimeError: Error {
    let message: String;
    init(_ message: String){
        self.message = message;
    }
    public var localizedDescription: String {
        return message;
    }
}
var playbackChannel: FlutterMethodChannel? = nil;
var platformChannel: FlutterMethodChannel? = nil;
/* Any class should be able to communicate with the user at a given instance. Hence,
 Global usage. */
var IS_INTERNET_AVAILABLE = true
//public class VADConfig {
var SAMPLE_RATE: Double = 48000
var GAP_LIMIT: Int = 3 //How many 1's needed to break a silenceCount streak
var NOTE_CUTOFF: Int = 7 //How many zeroes till the note ends
var VAD_AGGRESSION: String = "veryAggressive"
var VAD_AGGRESSION_MAP : [String:VoiceActivityDetector.DetectionAggressiveness] = ["quality":VoiceActivityDetector.DetectionAggressiveness.quality, "aggressive":VoiceActivityDetector.DetectionAggressiveness.aggressive,"lowBitRate":VoiceActivityDetector.DetectionAggressiveness.lowBitRate, "veryAggressive":VoiceActivityDetector.DetectionAggressiveness.veryAggressive]
var WAKEWORD_MODEL : String = "ascenscia.table"
var STOP_NOTE_MODEL : String = "stop_note_wakeword.table";
var STOP_TTS_MODEL : String = "stop_tts_wakeword.table";

var INTENTS_PROTOCOLMODE : [String] = ["Test","makeANote", "makeAStepNote", "startProtocol", "next", "previous", "jump", "repeat", "setTimer", "setTimerSeconds", "help", "secretSalsa", "sampleSearch", "stopTimer", "switchProtocol", "None"]
var INTENTS_LABOPERATORMODE : [String] = ["uberspringen", "weiter", "bestatigen", "start", "pause", "makeAStepNote"]
var INTENTS_NOPROTOCOLMODE : [String] = ["makeANote", "setTimer", "setTimerSeconds", "help", "sampleSearch", "stopTimer", "None"]




// Different responses for different langs
var SORRY_I_DIDNT_GET_THAT: [String: String] = [
    "en-US": "Sorry, I didn't get that",
    "es-ES": "Perdón, no lo entendí",
    "de-DE": "Entschuldigung, das habe ich nicht verstanden.",
    "fr-FR": "Désolé, je n'ai pas compris.",
    "nl-NL": "Sorry, dat begrijp ik niet."
]

var WHAT_IS_YOUR_NOTE: [String: String] = [
    "en-US": "What is your note?",
    "es-ES": "¿Cuál es su nota?",
    "de-DE": "Wie lautet Ihre Notiz?",
    "fr-FR": "Quelle est votre note?",
    "nl-NL": "Wat is je notitie?"
]

var WHAT_IS_YOUR_STEP_NOTE: [String: String] = [
    "en-US": "What is your step note?",
    "es-ES": "¿Cuál es su nota de paso?",
    "de-DE": "Wie lautet Ihre Schrittnotiz",
    "fr-FR": "Quelle est votre note d'étape ?",
    "nl-NL": "Wat is je stap notitie?"
]

var YOUR_NOTE_HAS_BEEN_SAVED: [String: String] = [
    "en-US": "Your note has been saved",
    "es-ES": "Tu nota ha sido guardada",
    "de-DE": "Ihre Notiz wurde gespeichert",
    "fr-FR": "Votre note a été enregistrée",
    "nl-NL": "Je notitie is opgeslagen."
]

var SORRY_I_DIDNT_GET_THE_NUMBER_OF_MINUTES: [String: String] = [
    "en-US": "Sorry I didn't get the number of minutes",
    "es-ES": "Lo siento, no entendí el número de minutos",
    "de-DE": "Entschuldigung, ich habe die Anzahl der Minuten nicht verstanden.",
    "fr-FR": "Désolé, je n'ai pas compris le nombre de minutes.",
    "nl-NL": "Sorry, ik heb het aantal minuten niet begrepen."
]

var SORRY_I_DIDNT_GET_STEP_NUMBER: [String: String] = [
    "en-US": "Sorry I didn't get the step number",
    "es-ES": "Lo siento, no entendí el número de paso",
    "de-DE": "Entschuldigung, ich habe die Schrittnummer nicht verstanden.",
    "fr-FR": "Désolé, je n'ai pas compris le numéro de l'étape.",
    "nl-NL": "Sorry, ik heb het stap nummer niet begrepen."
]

var INVALID_STEP_NUMBER: [String: String] = [
    "en-US": "Invalid step number",
    "es-ES": "Número de paso no válido",
    "de-DE": "Ungültige Schrittnummer",
    "fr-FR": "Numéro d'étape non valide",
    "nl-NL": "Ongeldig stapnummer"
]

var INVALID_SAMPLE_NUMBER: [String: String] = [
    "en-US": "Invalid sample number",
    "es-ES": "Número de muestra no válido",
    "de-DE": "Ungültige Musternummer",
    "fr-FR": "Numéro d'échantillon non valide",
    "nl-NL": "Ongeldig sample nummer"
]

var YOU_DID_NOT_START_THE_PROTOCOL: [String: String] = [
    "en-US": "You did not start the protocol yet.",
    "es-ES": "Aún no ha iniciado el protocolo.",
    "de-DE": "Sie haben das Protokoll noch nicht gestartet.",
    "fr-FR": "Vous n'avez pas encore démarré le protocole.",
    "nl-NL": "Je bent het protocol nog niet gestart."
]

var YOU_CANT_MAKE_A_STEPNOTE: [String: String] = [
    "en-US": "You can't make a step note until you start the protocol.",
    "es-ES": "No puedes hacer una nota de paso hasta que inicies el protocolo.",
    "de-DE": "Sie können erst dann eine Schrittnotiz machen, wenn Sie das Protokoll starten.",
    "fr-FR": "Vous ne pouvez pas prendre de note d'étape tant que vous n'avez pas démarré le protocole.",
    "nl-NL": "Je kunt geen stap notitie maken voordat je het protocol start."
]

var THIS_EXPERIMENT_DOESNT_HAVE_A_PROTOCOL: [String: String] = [
    "en-US": "This experiment doesn't have a protocol.",
    "es-ES": "Este experimento no tiene protocolo.",
    "de-DE": "Für dieses Experiment gibt es kein Protokoll.",
    "fr-FR": "Cette expérience n'a pas de protocole.",
    "nl-NL": "Dit experiment heeft geen protocol."
]

var THERE_ARE_NO_STEPS_BEFORE: [String: String] = [
    "en-US": "There are no steps before this one.",
    "es-ES": "No hay pasos antes de éste.",
    "de-DE": "Vor diesem Schritt gibt es keine weiteren.",
    "fr-FR": "Il n'y a pas d'étape avant celle-ci.",
    "nl-NL": "Er zijn geen stappen vóór deze."
]

var THERE_ARE_NO_STEPS_AFTER: [String: String] = [
    "en-US": "There are no steps after this one.",
    "es-ES": "No hay pasos después de de éste.",
    "de-DE": "Nach diesem Schritt gibt es keine weiteren.",
    "fr-FR": "Il n'y a pas d'autres étapes après celle-ci.",
    "nl-NL": "Er zijn geen stappen na deze."
]

var YOUR_SAMPLE_WITH_NAME: [String: String] = [
    "en-US": "Your sample with name: ",
    "es-ES": "Su muestra con nombre: ",
    "de-DE": "Ihre Muster mit dem Namen: ",
    "fr-FR": "Votre échantillon portant le nom: ",
    "nl-NL": "Je sample met de naam: "
]

var IS_LOCATED_AT: [String: String] = [
    "en-US": " is located at ",
    "es-ES": " se encuentra en ",
    "de-DE": " befindet sich unter ",
    "fr-FR": " se trouve à ",
    "nl-NL": " bevindt zich op "
]
