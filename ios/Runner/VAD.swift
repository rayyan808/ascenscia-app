//
//  VAD.swift
//  Runner
//
//  Created by Rayyan Jafri on 01/11/2021.
//

import Foundation
import VoiceActivityDetector
import AudioToolbox
/*
public class VAD {
    let voiceActivityDetectDuration = 30 // ms
    let voiceActivityDetector = VoiceActivityDetector(agressiveness: .quality)!
    var isMicrophoneActive = false
    var audioBuffers = [AudioQueueBufferRef]()
    var audioQueue: AudioQueueRef?
    var silenceCount = 0;
    var voiceActivity: VoiceActivityDetector.VoiceActivity? {
       didSet {
         guard oldValue != voiceActivity else { return }

         if let voiceActivity = voiceActivity {
           switch voiceActivity {
           case .activeVoice:
             print("Voice Detected")
           case .inActiveVoice:
            print("Voice not detected")
            silenceCount = silenceCount + 1
            if(silenceCount == 5){
                print("VAD signalled AudioQueueRecorder to stop recording")
            }
            NotificationCenter.default.post(name: .voiceActivityNotification, object: nil, userInfo: ["vadResponse":silenceCount]);
           }
         } else {
           print("Processing..")
         }
       }
     }
    var audioStreamDescription = AudioStreamBasicDescription(
       mSampleRate: 16000,
       mFormatID: kAudioFormatLinearPCM,
       mFormatFlags: kAudioFormatFlagIsSignedInteger,
       mBytesPerPacket: 2,
       mFramesPerPacket: 1,
       mBytesPerFrame: 2,
       mChannelsPerFrame: 1,
       mBitsPerChannel: 16,
       mReserved: 0)
    
    func didReceivceSampleBuffer(buffer: UnsafeMutablePointer<AudioQueueBuffer>) {
    
        let frames = buffer.pointee.mAudioData.assumingMemoryBound(to: Int16.self)
        var count = Int(buffer.pointee.mAudioDataByteSize) / MemoryLayout<Int16>.size
    let detectorFrameUnit = Int(audioStreamDescription.mSampleRate) * VoiceActivityDetector.Duration.msec10.rawValue / 1000
    count = count - (count % detectorFrameUnit)
    guard 0 < count else { return }
    
    let voiceActivity = voiceActivityDetector.detect(frames: frames, count: count)
    //@TODO: Async call, will audioRecorder recieve it in time? Check side-effects
    DispatchQueue.main.async {
      self.voiceActivity = voiceActivity
    }
  }
    public func analyzeAudioBuffer(buffer: AudioQueueBuffer) {
    
        let frames = buffer.mAudioData.assumingMemoryBound(to: Int16.self)
        var count = Int(buffer.mAudioDataByteSize) / MemoryLayout<Int16>.size
    let detectorFrameUnit = Int(audioStreamDescription.mSampleRate) * VoiceActivityDetector.Duration.msec10.rawValue / 1000
    count = count - (count % detectorFrameUnit)
    guard 0 < count else { return }
    
    let voiceActivity = voiceActivityDetector.detect(frames: frames, count: count)
    //@TODO: Async call, will audioRecorder recieve it in time? Check side-effects
    DispatchQueue.main.async {
      self.voiceActivity = voiceActivity
    }
  }
    
}
    /*=============== MICROPHONE TRIGGERS ==================*/
    func activateMicrophone() {
       guard let audioQueue = audioQueue else { return }
        
       let audioSession = AVAudioSession.sharedInstance()
       do {
         try audioSession.setCategory(AVAudioSession.Category.record)
         try audioSession.setActive(true)
         try audioSession.setPreferredSampleRate(audioStreamDescription.mSampleRate)

         enqueueBuffers()

         let err = AudioQueueStart(audioQueue, nil)
         if err == noErr {
           isMicrophoneActive = true
         } else {
           NSLog("AudioQueueStart failed with error (\(err))");
         }
       } catch {
         print(error.localizedDescription)
         dequeueBuffers()
       }
     }

     func deactivateMicrophone() {
       isMicrophoneActive = false
       guard let audioQueue = audioQueue else { return }

       let err = AudioQueueStop(audioQueue, true)
       if err != noErr {
         NSLog("AudioQueueStop failed with error (\(err))");
       }

       dequeueBuffers()
     }*/
/*=================== BUFFER TRIGGERS =====================*/
    /*
    func enqueueBuffers() {
        guard let audioQueue = audioQueue else { return }

        let format = audioStreamDescription
        let bufferSize = UInt32(format.mSampleRate) * UInt32(format.mBytesPerFrame) / 1000 * UInt32(VoiceActivityDetector.Duration.msec30.rawValue)
        for _ in 0 ..< 3 {
          var buffer: AudioQueueBufferRef?
          var err = AudioQueueAllocateBuffer(audioQueue, bufferSize, &buffer)
          if (err != noErr) {
            NSLog("Failed to allocate buffer for audio recording (\(err))")
            continue
          }

          err = AudioQueueEnqueueBuffer(audioQueue, buffer!, 0, nil)
          if (err != noErr) {
            NSLog("Failed to enqueue buffer for audio recording (\(err))")
          }

          audioBuffers.append(buffer!)
        }
      }

      func dequeueBuffers() {
        guard let audioQueue = audioQueue else { return }
        while let buffer = audioBuffers.popLast() {
          AudioQueueFreeBuffer(audioQueue, buffer)
        }
      }

extension VoiceActivityDetector.DetectionAggressiveness {
  var description: String {
    switch self {
    case .quality:
      return "quality"
    case .lowBitRate:
      return "lowBitRate"
    case .aggressive:
      return "aggressive"
    case .veryAggressive:
      return "veryAggressive"
    }
  }
}
    */
