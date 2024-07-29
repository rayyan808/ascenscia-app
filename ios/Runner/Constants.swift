//
//  NoteObject.swift
//  Runner
//
//  Created by Rayyan Jafri on 18/08/2021.
//

/*** THIS FILE SHOULD ONLY CONTAIN VARIABLES FOR APPDELEGATE AND THE CARE CASES THAT MUST BE  SHARED BY ALL COMPONENT CONFIG CLASSES */

func cleanUpTextForSSML(inputText: String) -> String {
    return inputText.replacingOccurrences(of: "_", with: " ").replacingOccurrences(of: "&", with: "&amp;").replacingOccurrences(of: "'", with: "&apos;").replacingOccurrences(of: ">", with: "&gt;").replacingOccurrences(of: "<", with: "&lt;").replacingOccurrences(of: "\"", with: "&quot;")
}

func formatIntoSSML(text: String, speaker: String, currentTTSLanguage: String, currentVoiceSpeed: String) -> String {
    return """
        <speak version="1.0" xmlns="http://www.w3.org/2001/10/synthesis" xml:lang="\(currentTTSLanguage)">
            <voice name="\(speaker)">
                <lexicon uri="https://lexiconssml.blob.core.windows.net/lexicon/lexicon.xml"/>
                <prosody rate="\(currentVoiceSpeed).00%" pitch="+0Hz">
                    \(text)
                </prosody>
            </voice>
        </speak>
        """;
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
var SORRY_I_DIDNT_GET_THAT : [String: String] = ["en-US":"Sorry, I didn't get that", "es-ES":"Perdón, no lo entendí", "de-DE":"Entschuldigung, das habe ich nicht verstanden.", "fr-FR":"Désolé, je n'ai pas compris."]
var WHAT_IS_YOUR_NOTE : [String: String] = ["en-US":"What is your note?", "es-ES":"¿Cuál es su nota?", "de-DE":"Wie lautet Ihre Notiz?", "fr-FR":"Quelle est votre note?"]
var WHAT_IS_YOUR_STEP_NOTE : [String: String] = ["en-US":"What is your step note?", "es-ES":"¿Cuál es su nota de paso?", "de-DE":"Wie lautet Ihre Schrittnotiz", "fr-FR":"Quelle est votre note d'étape ?"]
var YOUR_NOTE_HAS_BEEN_SAVED : [String: String] = ["en-US":"Your note has been saved", "es-ES":"Tu nota ha sido guardada", "de-DE":"Ihre Notiz wurde gespeichert", "fr-FR":"Votre note a été enregistrée"]
var THERE_IS_ALREADY_A_TIMER_RUNNING : [String: String] = ["en-US":"There is already a timer running", "es-ES":"Ya hay un temporizador en marcha", "de-DE":"Es läuft bereits ein Timer", "fr-FR":"Une minuterie est déjà en cours"]
var THERE_IS_NO_TIMER_RUNNING : [String: String] = ["en-US":"There is no timer running", "es-ES":"No hay temporizador en marcha", "de-DE":"Es ist kein Timer aktiv", "fr-FR":"Il n'y a pas de minuterie en marche"]
var THERE_ARE : [String: String] = ["en-US":"There are ", "es-ES":"Quedan ", "de-DE":"Es sind noch ", "fr-FR":"Il reste "]
var MINUTES_AND : [String: String] = ["en-US":"minutes & ", "es-ES":"minutos & ", "de-DE":" Minuten & ", "fr-FR":"minutes & "]
var SECONDS_LEFT : [String: String] = ["en-US":"Seconds left", "es-ES":"segundos", "de-DE":"Sekunden übrig", "fr-FR":"secondes"]
var SORRY_I_DIDNT_GET_THE_NUMBER_OF_MINUTES : [String: String] = ["en-US":"Sorry I didn't get the number of minutes", "es-ES":"Lo siento, no entendí el número de minutos", "de-DE":"Entschuldigung, ich habe die Anzahl der Minuten nicht verstanden.", "fr-FR":"Désolé, je n'ai pas compris le nombre de minutes."]
var STARTING_TIMER_FOR : [String: String] = ["en-US":"Starting timer for ", "es-ES":"Inicio del temporizador durante ", "de-DE":"Starten des Timers für ", "fr-FR":"Démarrage de la minuterie pour "]
var MINUTES : [String: String] = ["en-US":"minutes", "es-ES":"minutos", "de-DE":" Minuten", "fr-FR":"minutes"]
var SORRY_I_DIDNT_GET_STEP_NUMBER : [String: String] = ["en-US":"Sorry I didn't get the step number", "es-ES":"Lo siento, no entendí el número de paso", "de-DE":"Entschuldigung, ich habe die Schrittnummer nicht verstanden.", "fr-FR":"Désolé, je n'ai pas compris le numéro de l'étape."]
var YOUR_TIMER_HAS_ENDED : [String: String] = ["en-US":"Your timer has ended", "es-ES":"Su temporizador ha terminado", "de-DE":" Ihr Timer ist abgelaufen", "fr-FR":"Votre minuterie est terminée"]
var INVALID_STEP_NUMBER : [String: String] = ["en-US":"Invalid step number", "es-ES":"Número de paso no válido", "de-DE":" Ungültige Schrittnummer", "fr-FR":"Numéro d'étape non valide"]
var INVALID_SAMPLE_NUMBER : [String: String] = ["en-US":"Invalid sample number", "es-ES":"Número de muestra no válido", "de-DE":" Ungültige Musternummer", "fr-FR":"Numéro d'échantillon non valide"]
var YOU_DID_NOT_START_THE_PROTOCOL : [String: String] = ["en-US":"You did not start the protocol yet.", "es-ES":"Aún no ha iniciado el protocolo.", "de-DE":"Sie haben das Protokoll noch nicht gestartet.", "fr-FR":"Vous n'avez pas encore démarré le protocole."]
var YOU_CANT_MAKE_A_STEPNOTE : [String: String] = ["en-US":"You can't make a step note until you start the protocol.", "es-ES":"No puedes hacer una nota de paso hasta que inicies el protocolo.", "de-DE":" Sie können erst dann eine Schrittnotiz machen, wenn Sie das Protokoll starten.", "fr-FR":"Vous ne pouvez pas prendre de note d'étape tant que vous n'avez pas démarré le protocole."]
var THIS_EXPERIMENT_DOESNT_HAVE_A_PROTOCOL : [String: String] = ["en-US":"This experiment doesn't have a protocol.", "es-ES":"Este experimento no tiene protocolo.", "de-DE":"Für dieses Experiment gibt es kein Protokoll.", "fr-FR":"Cette expérience n'a pas de protocole."]
var THERE_ARE_NO_STEPS_BEFORE : [String: String] = ["en-US":"There are no steps before this one.", "es-ES":"No hay pasos antes de éste.", "de-DE":"Vor diesem Schritt gibt es keine weiteren.", "fr-FR":"Il n'y a pas d'étape avant celle-ci."]
var THERE_ARE_NO_STEPS_AFTER : [String: String] = ["en-US":"There are no steps after this one.", "es-ES":"No hay pasos después de de éste.", "de-DE":"Nach diesem Schritt gibt es keine weiteren.", "fr-FR":"Il n'y a pas d'autres étapes après celle-ci."]
var YOUR_SAMPLE_WITH_NAME: [String: String] = ["en-US":"Your sample with name: ", "es-ES":"Su muestra con nombre: ", "de-DE":" Ihre Muster mit dem Namen: ", "fr-FR":"Votre échantillon portant le nom: "]
var IS_LOCATED_AT: [String: String] = ["en-US":" is located at ", "es-ES":" se encuentra en ", "de-DE":" befindet sich unter ", "fr-FR":" se trouve à "]
var AND : [String: String] = ["en-US" : "and ", "es-ES" : "y ", "de-DE" : "und ", "fr-FR" : "et "]
var SECONDS : [String: String] = ["en-US" : "seconds", "es-ES" : "segundos", "de-DE" : "Sekunden", "fr-FR" : "secondes"]
var STOPPING_YOUR_TIMER : [String: String] = ["en-US":"Stopped your timer", "es-ES":"Apagar el temporizador", "de-DE":"Ich stoppe deinen Timer.", "fr-FR":"Arrêt du minuteur"]
var TIMER_ONE_HAS_ENDED: [String: String] = ["en-US": "Timer 1 has ended", "es-ES": "Temporizador 1 ha terminado", "de-DE": "Timer 1 ist abgelaufen", "fr-FR": "Minuterie 1 est terminée"]
var TIMER_TWO_HAS_ENDED: [String: String] = ["en-US": "Timer 2 has ended", "es-ES": "Temporizador 2 ha terminado", "de-DE": "Timer 2 ist abgelaufen", "fr-FR": "Minuterie 2 est terminée"]
var TIMER_THREE_HAS_ENDED: [String: String] = ["en-US": "Timer 3 has ended", "es-ES": "Temporizador 3 ha terminado", "de-DE": "Timer 3 ist abgelaufen", "fr-FR": "Minuterie 3 est terminée"]
var TIMER_ONE_CANCELLED: [String: String] = ["en-US": "Timer 1 cancelled", "es-ES": "Temporizador 1 cancelado", "de-DE": "Timer 1 abgebrochen", "fr-FR": "Minuterie 1 annulée"]
var TIMER_TWO_CANCELLED: [String: String] = ["en-US": "Timer 2 cancelled", "es-ES": "Temporizador 2 cancelado", "de-DE": "Timer 2 abgebrochen", "fr-FR": "Minuterie 2 annulée"]
var TIMER_THREE_CANCELLED: [String: String] = ["en-US": "Timer 3 cancelled", "es-ES": "Temporizador 3 cancelado", "de-DE": "Timer 3 abgebrochen", "fr-FR": "Minuterie 3 annulée"]
var INVALID_TIMER_NUMBER: [String: String] = ["en-US": "Invalid timer number", "es-ES": "Número de temporizador no válido", "de-DE": "Ungültige timer nummer", "fr-FR": "Numéro de minuterie non valide"]
var MAXIMUM_TIMERS_REACHED: [String: String] = ["en-US": "Maximum number of timers reached", "es-ES": "Número máximo de temporizadores alcanzado", "de-DE": "Maximale Anzahl von Timern erreicht", "fr-FR": "Nombre maximum de temporisations atteint"]
