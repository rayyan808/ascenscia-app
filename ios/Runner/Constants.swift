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
static let azureTranscriptNotification = Notification.Name("co.elementa.azureTranscript")
static let pipelineToggleNotification = Notification.Name("co.elementa.pipelineToggle")
}

protocol EarconDelegate {
    func playEarcon(_ id: Int) throws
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
