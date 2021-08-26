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
static let pipelineToggleNotification = Notification.Name("co.elementa.pipelineToggle")
}
var activityChannel: FlutterMethodChannel? = nil;
/* Any class should be able to communicate with the user at a given instance. Hence,
 Global usage. */
func notifyClient(toast: String) -> Void {
    DispatchQueue.main.async {
        activityChannel?.invokeMethod("notifyClient", arguments: toast);
    }
}
public class Constants {
    
}
