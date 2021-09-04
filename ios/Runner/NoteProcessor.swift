//
//  NoteProcessor.swift
//  Runner
//
//  Created by Rayyan Jafri on 17/08/2021.
//
import AVFoundation
import Foundation
import Spokestack
import FileProvider
public class NoteProcessor : NSObject {
    @objc public var configuration: SpeechConfiguration
    /// Global state for the speech pipeline.
    @objc public var context: SpeechContext
    private var makingNote: Bool;
    private var frameCount = 0;
    private var startRecording: Bool;
    /*========= FILE HANDLERS =========*/
    private var fileData: Data;
    private var wavConvertor: ARFileManager;
    @objc public init(_configuration: SpeechConfiguration, _config: SpeechContext) {
        self.context = _config;
        self.configuration = _configuration;
        
        startRecording = false;
        makingNote = false;
        wavConvertor = ARFileManager.init(sampleRate:
                                            configuration.sampleRate);
        fileData = Data();
        super.init();
        addObservers();
    }
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    private func addObservers() -> Void {
        NotificationCenter.default.addObserver(self, selector: #selector(observeNoteChange(_:)), name: .makingNoteNotification, object: nil)
    }
    ///*================================ ELEMENTA PIPELINE EVENTS ======================*///
    @objc func observeNoteChange(_ notification: Notification){
        guard let userInfo = notification.userInfo else {return}
        if let newMakingNoteValue = userInfo["makingNote"] as? Bool {
            if(newMakingNoteValue == true && makingNote == false){
                ///Start Recording
                startRecording = true;
                fileData = Data();
                
                print("Resetting Data Object");
                print("[Note Processor] Start Recording")
            }
            self.makingNote = newMakingNoteValue;
        }
    }
}
/*================== SPOKESTACK PROCESSOR ============================*/
extension NoteProcessor: SpeechProcessor {
    //@TODO: Use Debug inserts to figure out if we can use this function to invoke note start and stop
    //Maybe we will improve note accuracy in terms of duration with this (Note: I've observed empty space
    //after the note voice has finished so the current process isn't optimal
    public func startStreaming() {
        print("[Note Processor] Start Streaming..");
    }
    
    public func stopStreaming() {
        print("[Note Processor] ..Stop Streaming");
    }
    
    public func process(_ frame: Data) {
        ///We only care about frames that fall within the makingNote interval
        if(makingNote){
            //Add speech frame if it has speech
            if(!frame.isEmpty){
                fileData.append(frame);
                frameCount += 1;
            }
        } else if(!fileData.isEmpty){
                //Not making a note but fileData is full, dump to .WAV
                print("frames recorded: " + frameCount.description);
                frameCount=0;
                //write fileData as wav
                let audioPath = try! wavConvertor.createWavFile(using: fileData);
                //Notify our observers that .wav has been generated.
                let response : [String: URL] = ["audioPath": audioPath];
                NotificationCenter.default.post(name: .audioPathNotification, object: nil, userInfo: response);
                ///Notify Controller we're done with the note making process.
            makingNote = false;
                let response2 : [String: Bool] = ["makingNote" : false]
                NotificationCenter.default.post(name: .makingNoteNotification, object: nil, userInfo: response2)
            fileData = Data();
            }
    }
}
