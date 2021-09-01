//
//  ARFileManager.swift
//  Runner
//
//  Created by Rayyan Jafri on 19/08/2021.
//

import Foundation
import AVKit
class ARFileManager {
      var sampleRate: Int32 = 48000;
      let fileManager = FileManager.default
    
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
    init(sampleRate: Int){
        self.sampleRate = Int32(sampleRate);
    }
      func createWavFile(using rawData: Data) throws -> URL {
           //Prepare Wav file header
           let waveHeaderFormate = createWaveHeader(data: rawData) as Data

           //Prepare Final Wav File Data
           let waveFileData = waveHeaderFormate + rawData

           //Store Wav file in document directory.
           return try storeMusicFile(data: waveFileData)
       }

       private func createWaveHeader(data: Data) -> NSData {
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
        //let fileName = "initial.wav";
        guard documentDirectoryURL != nil else {
            debugPrint("Error: Failed to fetch documentDirectoryURL")
            return URL.init(fileURLWithPath: "FailedtoFetchDocumentURL");
        }
        do {
            let doc = documentDirectoryURL!.path;
            let absolutePath = URL(string: doc)?.appendingPathComponent(fileName);
            let filePath2 = URL(fileURLWithPath: absolutePath!.absoluteString);
            let filePath = documentDirectoryURL!.appendingPathComponent(fileName, isDirectory: false);
            debugPrint("File Path: \(filePath2.path)")
            try data.write(to: filePath2, options: .atomicWrite);
            if(fileManager.fileExists(atPath: filePath2.path)) {
                print("[ARFileManager] File written successfully.")
            } else {
                print("[ARFileManager] File does not exist after writing.")
            }
            do {
                
                let player = try AVAudioPlayer.init(data: data);
                player.play();
            } catch let error {
                print("[ARFileManager] Error during AVAudioPlay: " + error.localizedDescription)
            }
            return filePath2 //Save file's path respected to document directory.
        }catch let error {
            print("[ARFileManager]" + error.localizedDescription);
        }
        notifyClient(toast: "FILE WRITE ERROR");
        return URL.init(fileURLWithPath: "FailedToWriteFile")
        }
 }
