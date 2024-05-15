//
//  VoiceSystemObservers.swift
//  Runner
//
//  Created by Rayyan Jafri on 12/05/2024.
//

import Foundation
extension VoiceSystem {
    
    @objc
    func observeNoteTranscribe(_ notification: Notification) -> Void {
        guard let userInfo = notification.userInfo else {return}
        if let transcribe = userInfo["transcribe"] as? String {
            print("Processing your Note..");
            DispatchQueue.main.async {
                self.activityChannel?.invokeMethod("getNoteTranscript", arguments: transcribe);
            }
        }
    }
    /* Recieve notifications when the audio path has been assigned. */
    
    /* Recieve notifications when the audio path has been assigned. */
    @objc
    func observeNoteAudio(_ notification: Notification) -> Void {
        guard let userInfo = notification.userInfo else {return}
        if let audioPath = userInfo["audioPath"] as? URL {
            deallocateVAD()
            flutterUIChannel.updateStopNoteButton(value: false)
            makingNote = false; ///We can continue the system and async wait for the transcript text to come and checkProcess calls finishNote to finalize TODO: Add Confidence Interval to the checkProcess
            print("Sending Untranscribed Note to Flutter..")
            DispatchQueue.main.async {
                self.activityChannel?.invokeMethod("makeNoteWithAudioPath", arguments: ["audioFile":audioPath.absoluteString]);
            }
           /* //Notify Flutter of the new URL
            DispatchQueue.main.async {
                activityChannel?.invokeMethod("getNoteAudioPath", arguments: audioPath.absoluteString);
                self.process += 1;
                self.checkProcess();
            }
            getTextFromWav(audioPath: audioPath);*/
        }
    }
    
    /* Recieve notifications when the audio path has been assigned. */
    @objc
    func requestVADResponse(_ notification: Notification) -> Void {
        guard let userInfo = notification.userInfo else {return}
        print("requestVADResponse with count \(userInfo["count"])")
        if let frames = userInfo["frames"] as? UnsafeMutablePointer<Int16> {
            if let count = userInfo["count"] as? Int {
                print("UnsafePointer casted successfully.")
                DispatchQueue.main.async {
                    let voiceActivity = self.voiceActivityDetector?.detect(frames: frames, count: count)
                    print("VAD detect() returned: \(voiceActivity?.rawValue)")
                    NotificationCenter.default.post(name: .voiceActivityNotification, object: nil, userInfo: ["vadResult":voiceActivity?.rawValue]);
                    
                    
                }            }
        }
        
    }
}
