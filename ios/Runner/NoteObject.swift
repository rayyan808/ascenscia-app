//
//  NoteObject.swift
//  Runner
//
//  Created by Rayyan Jafri on 18/08/2021.
//

import Foundation
extension Notification.Name {
static let makingNoteNotification = Notification.Name("co.elementa.makingNote")
static let startRecordingNotification = Notification.Name("co.elementa.startRecording")
static let ttsTranscriptNotification = Notification.Name("co.elementa.ttsTranscript")
static let audioPathNotification = Notification.Name("co.elementa.audioPath")
static let azureTranscriptNotification = Notification.Name("co.elementa.azureTranscript")
}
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
