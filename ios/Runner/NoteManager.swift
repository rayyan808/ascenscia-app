//
//  ARFileManager.swift
//  Runner
//
//  Created by Rayyan Jafri on 19/08/2021.
//

import Foundation
import AVKit
class NoteManager : NSObject, AVAudioRecorderDelegate {
    var sampleRate: Int32 = 16000;
    var schedule = Timer();
    let fileManager = FileManager.default
    var filePath2: URL? = URL.init(fileURLWithPath: "FailedToGetURL");
    var silenceWindowLimit : Float = 2.0
    var lowPassThreshold : Double = 0.05
    var audioPeakValue : Double = 0.0
     func audioBufferToNSData(PCMBuffer: AVAudioPCMBuffer) -> NSData {
         let channelCount = 1  // given PCMBuffer channel count is 1
         let channels = UnsafeBufferPointer(start: PCMBuffer.floatChannelData, count: channelCount)
         let data = NSData(bytes: channels[0], length:Int(PCMBuffer.frameLength * PCMBuffer.format.streamDescription.pointee.mBytesPerFrame))

         return data
     }

     func dataToPCMBuffer(format: AVAudioFormat, data: NSData) -> AVAudioPCMBuffer {

         let audioBuffer = AVAudioPCMBuffer(pcmFormat: format,
                                            frameCapacity: UInt32(data.length) / format.streamDescription.pointee.mBytesPerFrame)

         audioBuffer?.frameLength = audioBuffer?.frameCapacity ?? 0 //Default capacity to 0 if null
         let channels = UnsafeBufferPointer(start: audioBuffer?.floatChannelData, count: Int(audioBuffer?.format.channelCount ?? 1)) //Default Channel is mono
         data.getBytes(UnsafeMutableRawPointer(channels[0]) , length: data.length)
         return audioBuffer!
     }
    
    var documentDirectoryURL: URL? {
        return fileManager.urls(for: .documentDirectory, in: .userDomainMask).first
    }
    
    init(sW: Float, lP: Double){
        self.silenceWindowLimit = sW;
        self.lowPassThreshold = lP;
    }
    
    func createWavFile(using rawData: Data) throws -> URL {
        var x : URL? = nil;
        do {
            //Prepare Wav file header
            let waveHeaderFormate = self.createWaveHeader(data: rawData) as Data
            //Prepare Final Wav File Data
            let waveFileData = waveHeaderFormate + rawData
            //Store Wav file in document directory.
            let url = try storeMusicFile(data: waveFileData ); //@TODO: Sending raw data without header
            x = url;
            print("[ARFileManager] createWavFile generated: " + url.absoluteString);    
            } catch let error {
                throw RuntimeError("[ARFileManager] Failed to return a storedMusicFile: " + error.localizedDescription);
            }
        if(x == nil){
            throw RuntimeError("[ARFileManager] Created WAV file URL was nil. ");
        }
        return x!;
    }

    private func createWaveHeader(data: Data) -> NSData {
        print("Appending headers to Raw Data..");
            let chunkSize:Int32 = 36 + Int32(data.count)
            let subChunkSize:Int32 = 16
            let format:Int16 = 1
            let channels:Int16 = 1 //Always MONO
            let bitsPerSample:Int16 = 16
            let byteRate:Int32 = sampleRate * Int32(channels * bitsPerSample / 8)
            let blockAlign: Int16 = channels * bitsPerSample / 8
            let dataSize:Int32 = Int32(data.count)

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
            header.append(intToByteArray(dataSize), length: 4)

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

    func storeMusicFile(data: Data) throws -> URL {

        let fileName = "elementa-note-" + Int.random(in: 1..<1000).description + ".wav";
        guard documentDirectoryURL != nil else {
            debugPrint("Error: Failed to fetch documentDirectoryURL")
            throw RuntimeError("[ARFileManager] FailedtoFetchDocumentURL");
        }
            
        let doc = self.documentDirectoryURL!.path;
        let absolutePath = URL(string: doc)?.appendingPathComponent(fileName);
        let filePath3 = URL(fileURLWithPath: absolutePath!.absoluteString);
        let group = DispatchGroup();
        group.enter();
        DispatchQueue.global(qos: .background).async { //@TODO: Changed from sync
            debugPrint("[Thread: " + Thread.current.debugDescription + "Writing Raw Data to: \(filePath3.path)")
            try! data.write(to: filePath3, options: .atomicWrite);
            if(self.fileManager.fileExists(atPath: filePath3.path)) {
                print("[ARFileManager] File written successfully.")
            } else {
                print("[ARFileManager] File does not exist after writing.")
            }
            group.leave();
        }
        group.wait();
        self.filePath2 = filePath3;
        print("[ARFileManager]  notify: " + self.filePath2!.absoluteString);
        return filePath2!
        
    }
    
    func audioRecorderDidFinishRecording(_ recorder: AVAudioRecorder, successfully flag: Bool) {
        print("Reading Raw Data that was recorded..");
        let rawData : Data = try! Data(contentsOf: recorder.url);
        
        let newURL : URL = try! storeMusicFile(data: rawData);
        NotificationCenter.default.post(name: .audioPathNotification, object: nil, userInfo: ["audioPath":newURL]);
        /*print("Deleting Raw Data..");
         DispatchQueue.global(qos: .background).async {
            try! self.cleanUp(recorder);
         }*/
    }
    private func cleanUp(_ recorder: AVAudioRecorder) throws -> Void {
        do {
        try fileManager.removeItem(at: recorder.url);
        } catch let error {
            throw RuntimeError(error.localizedDescription);
        }
    }
    func audioRecorderEncodeErrorDidOccur(_ recorder: AVAudioRecorder, error: Error?) {
        print("Error during Note Recording: " + error!.localizedDescription);
    }
    public func recordNote(){

            let AudioFileName = documentDirectoryURL!.appendingPathComponent("rawData.wav");
            var silenceWindow = Float();
            var lowPassResults: Double = 0.0;
            //Recorder Settings used
            let settings: [String: Any] = [
                AVFormatIDKey: Int(kAudioFormatLinearPCM),
                AVSampleRateKey: 16000,
                AVNumberOfChannelsKey: 1,
                AVLinearPCMBitDepthKey: 16,
                AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue,
                AVLinearPCMIsBigEndianKey: false,
                AVLinearPCMIsFloatKey: false,
            ];
            do {
                //Start Recording With Audio File name
                let recorder = try AVAudioRecorder(url: AudioFileName, settings: settings)
                recorder.isMeteringEnabled = true;
                recorder.delegate = self
                recorder.prepareToRecord()
                recorder.record()

                //Tracking Metering values here only
                schedule = Timer.scheduledTimer(withTimeInterval: 0.10, repeats: true, block: { (timer: Timer) in
                    recorder.updateMeters()
                    //AVG AND PEAK OF TYPE FLOAT
                    //let recorderApc0 = recorder.averagePower(forChannel: 0);
                   
                    let peakPower = recorder.peakPower(forChannel: 0);
                       let ALPHA: Double = 0.05      
                    let peakPowerForChannel = pow(Double(10), 0.05 * Double(peakPower))
                    var lowPassResults: Double = 0.0
                    lowPassResults = ALPHA * peakPowerForChannel + (1.0 - ALPHA) * lowPassResults
                    print("lowPassResult: " + lowPassResults.description)
                    if(self.audioPeakValue < lowPassResults) {
                        self.audioPeakValue = lowPassResults;
                        print("new audio peak: \(self.audioPeakValue)");
                    }
                    //Helper.pushCircularQueue(value: lowPassResult);
                    //let movingAverage = Helper.simpleMovingAverage();
                    if(lowPassResults > self.lowPassThreshold){
                            print("Mic activity detected")
                            //Do what you wanted to do here
                            //if blow is detected update silence value as zero
                            silenceWindow = 0.0
                        }
                    else
                    {
                            silenceWindow += 0.1
                            if silenceWindow > self.silenceWindowLimit {
                                silenceWindow = 0.0
                                print("Silence detected. Stop Recording..");
                                //Stop Audio recording
                                recorder.stop()
                                self.schedule.invalidate();
                                self.schedule = Timer();
                                //Notify User of Processing
                                NotificationCenter.default.post(name: .audioRecordedNotification, object: nil, userInfo: ["recorded":true]);
                            }
                        }
                })

            } catch {
                //Finish Recording with a Error
                print("Error during Recording: \(error.localizedDescription)")
            }

        }
 }
