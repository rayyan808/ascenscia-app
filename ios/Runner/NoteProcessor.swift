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
    private var fileHandle: FileHandle? = nil;
    private var filePath: URL? = nil;
    private lazy var directoryPath: URL? = nil;
    private var fileData: Data;
    private var wavConvertor: ARFileManager;
    @objc public init(_configuration: SpeechConfiguration, _config: SpeechContext) {
        self.context = _config;
        self.configuration = _configuration;
        
        startRecording = false;
        makingNote = false;
        
        wavConvertor = ARFileManager.init();
        fileData = Data();
        super.init();
        addObservers();
    }
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    private func addObservers() -> Void {
        NotificationCenter.default.addObserver(self, selector: #selector(observeNoteChange(_:)), name: .makingNoteNotification, object: nil)
        directoryPath = getDocumentsDirectory();
        filePath = directoryPath?.appendingPathComponent("initial.wav");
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
    /*============================= APPLE SPECIFIC FUNCS ========================*/
    func getDocumentsDirectory() -> URL {
        // find all possible documents directories for this user
        let paths = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)

        // just send back the first one, which ought to be the only one
        return paths[0]
    }
    /*==============================  WAV SPECIFIC FUNCTIONS ===================*/
    private func createWaveHeader() -> NSData {

                let sampleRate:Int32 = 2000
                let chunkSize:Int32 = 36 + Int32(INT32_MAX) //data.count replaced with int32 max ?
                let subChunkSize:Int32 = 16
                let format:Int16 = 1
                let channels:Int16 = 1
                let bitsPerSample:Int16 = 8
                let byteRate:Int32 = sampleRate * Int32(channels * bitsPerSample / 8)
                let blockAlign: Int16 = channels * bitsPerSample / 8
               // let dataSize:Int32 = Int32(data.count)

                let header = NSMutableData()

                header.append([UInt8]("RIFF".utf8), length: 4)
                header.append(intToByteArray(chunkSize), length: 4)

                //WAVE
                header.append([UInt8]("WAVE".utf8), length: 4)

                //FMT
                header.append([UInt8]("fmt ".utf8), length: 4)

                header.append(intToByteArray(subChunkSize), length: 4)
                header.append(shortToByteArray(format), length: 2)
                header.append(shortToByteArray(channels), length: 2)
                header.append(intToByteArray(sampleRate), length: 4)
                header.append(intToByteArray(byteRate), length: 4)
                header.append(shortToByteArray(blockAlign), length: 2)
                header.append(shortToByteArray(bitsPerSample), length: 2)

                header.append([UInt8]("data".utf8), length: 4)
                header.append(intToByteArray(INT32_MAX), length: 4)

                return header
           }

          private func intToByteArray(_ i: Int32) -> [UInt8] {
                return [
                  //little endian
                  UInt8(truncatingIfNeeded: (i      ) & 0xff),
                  UInt8(truncatingIfNeeded: (i >>  8) & 0xff),
                  UInt8(truncatingIfNeeded: (i >> 16) & 0xff),
                  UInt8(truncatingIfNeeded: (i >> 24) & 0xff)
                 ]
           }

           private func shortToByteArray(_ i: Int16) -> [UInt8] {
                  return [
                      //little endian
                      UInt8(truncatingIfNeeded: (i      ) & 0xff),
                      UInt8(truncatingIfNeeded: (i >>  8) & 0xff)
                  ]
            }
}
/*================== SPOKESTACK PROCESSOR ============================*/
extension NoteProcessor: SpeechProcessor {
 
    public func startStreaming() {
        //
    }
    
    public func stopStreaming() {
    //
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
                //fileData.write(to: filePath, options)
                ///Notify Controller we're done with the note making process.
            makingNote = false;
                let response2 : [String: Bool] = ["makingNote" : false]
                NotificationCenter.default.post(name: .makingNoteNotification, object: nil, userInfo: response2)
            fileData = Data();
            }
    }
}
