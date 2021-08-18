//
//  NoteObject.swift
//  Runner
//
//  Created by Rayyan Jafri on 18/08/2021.
//

import Foundation
let makingNoteNotification = Notification.Name(rawValue: makingNote)
let startRecordingNotification = Notification.Name(rawValue: startRecording)
let ttsTranscriptNotification = Notification.Name(rawValue: ttsTranscript)

let makingNote = "co.elementa.makingNote"
let audioPath = "co.elementa.audioPath"
let startRecording = "co.elementa.startRecording"
let ttsTranscript = "co.elementa.ttsTranscript"
var activityChannel: FlutterMethodChannel? = nil;
class NoteObject: NSObject {
    @objc dynamic var makingNote = false;
    @objc dynamic var audioPath = "initial";
    @objc dynamic var startRecording = false;
    func setMakingNote(val: Bool) {
        makingNote = val;
    }
    func isMakingNote() -> Bool {
        return makingNote;
    }
    func setAudioPath(val: String) {
        audioPath = val;
    }
    func getAudioPath() -> String {
        return audioPath;
    }
    func setStartRecording(val: Bool) {
        startRecording = val;
    }
    func getStartRecording() -> Bool {
        return startRecording;
    }
}
