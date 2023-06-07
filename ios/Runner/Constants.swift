//
//  NoteObject.swift
//  Runner
//
//  Created by Rayyan Jafri on 18/08/2021.
//
import Foundation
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



struct RuntimeError: Error {
    let message: String;
    init(_ message: String){
        self.message = message;
    }
    public var localizedDescription: String {
        return message;
    }
}
var activityChannel: FlutterMethodChannel? = nil;
var playbackChannel: FlutterMethodChannel? = nil;
var platformChannel: FlutterMethodChannel? = nil;
/* Any class should be able to communicate with the user at a given instance. Hence,
 Global usage. */
func notifyClient(toast: String) -> Void {
    DispatchQueue.main.async {
        activityChannel?.invokeMethod("notifyClient", arguments: toast);
    }
}
//public class VADConfig {
var SAMPLE_RATE: Double = 48000
var GAP_LIMIT: Int = 3 //How many 1's needed to break a silenceCount streak
var NOTE_CUTOFF: Int = 7 //How many zeroes till the note ends
var VAD_AGGRESSION: String = "veryAggressive"
var VAD_AGGRESSION_MAP : [String:VoiceActivityDetector.DetectionAggressiveness] = ["quality":VoiceActivityDetector.DetectionAggressiveness.quality, "aggressive":VoiceActivityDetector.DetectionAggressiveness.aggressive,"lowBitRate":VoiceActivityDetector.DetectionAggressiveness.lowBitRate, "veryAggressive":VoiceActivityDetector.DetectionAggressiveness.veryAggressive]
var WAKEWORD_MODEL : String = "keyword.table"

var INTENTS_LABOPERATORMODE : [String] = ["confirm", "continue", "done", "tare", "print", "eln"]
var INTENTS_PROTOCOLMODE : [String] = ["Test","makeANote", "makeAStepNote", "startProtocol", "next", "previous", "jump", "repeat", "setTimer", "help", "secretSalsa", "sampleSearch", "timerUpdate", "stopTimer", "None"]
var INTENTS_NOPROTOCOLMODE : [String] = ["makeANote", "setTimer", "help", "sampleSearch", "timerUpdate", "stopTimer", "None"]
