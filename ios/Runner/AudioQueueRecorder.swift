//
//  AudioQueueRecorder.swift
//  Runner
//
//  Created by Rayyan Jafri on 01/11/2021.
//

import Foundation
import AudioToolbox
import libfvad


class AudioQueueRecorder : NSObject {
    
    private var dataFormat: AudioStreamBasicDescription!

    private var audioQueue: AudioQueueRef!

    private var buffers: [AudioQueueBufferRef]

    private var audioFile: AudioFileID? = nil
    
    private var bufferByteSize: UInt32

    private var currentPacket: Int64

    private var isRunning: Bool
    
    
    
    //private var vadTrigger: VAD
    let fileManager = FileManager.default
    private var audioFilePathURLGlobal : URL? = nil
    private var voiceActivityDetector : VoiceActivityDetector? = nil
    let voiceActivityDetectDuration = 10 // ms
    var isMicrophoneActive = false
    var audioBuffers = [AudioQueueBufferRef]()
    var silenceCount = 0;
    var consecutiveSpeech = 0;
    override init(){
        //vadTrigger = VAD()
        buffers = []
        bufferByteSize = 0
        currentPacket = 0
        isRunning = false
        
        
            super.init()
        NotificationCenter.default.addObserver(self, selector: #selector(voiceActivityObserver(_:)), name: .voiceActivityNotification, object: nil);
    }
    /*=================== PARAMETERS ==================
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
            NotificationCenter.default.post(name: .voiceActivityNotification, object: nil, userInfo: ["vadResult":silenceCount]);
           }
         } else {
           print("Processing..")
         }
       }
     } */
    var currentMusicDataFormat = AudioStreamBasicDescription(
       mSampleRate: SAMPLE_RATE,
       mFormatID: kAudioFormatLinearPCM,
       mFormatFlags: kAudioFormatFlagIsPacked | kAudioFormatFlagIsSignedInteger,
       mBytesPerPacket: 2,
       mFramesPerPacket: 1,
       mBytesPerFrame: 2,
       mChannelsPerFrame: 1,
       mBitsPerChannel: 16,
       mReserved: 0)

    let myAudioCallback: AudioQueueInputCallback = { (
        inUserData:Optional<UnsafeMutableRawPointer>,
        inAQ:AudioQueueRef,
        inBuffer:UnsafeMutablePointer<AudioQueueBuffer>,
        inStartTime:UnsafePointer<AudioTimeStamp>,
        inNumPackets:UInt32,
        inPacketDesc:Optional<UnsafePointer<AudioStreamPacketDescription>>) -> ()  in
        
        guard let userData = inUserData else{
            //assert(false, "no user data...")
            print("no audio data this time")
            return
        }
        
        let unManagedUserData = Unmanaged<AudioQueueRecorder>.fromOpaque(userData)
        let receivedUserData = unManagedUserData.takeUnretainedValue()
        /* Check if the buffer is voice data */
        //*================= VOICE ACTIVITY DETECTION ======================*//
        let frames = inBuffer.pointee.mAudioData.assumingMemoryBound(to: Int16.self)
        var count = Int(inBuffer.pointee.mAudioDataByteSize) / MemoryLayout<Int16>.size
        print("Count desc \(count.description)")
        if(count.description == "0" || count == 0) { print("Returning.."); return }
        let detectorFrameUnit = Int(SAMPLE_RATE) * VoiceActivityDetector.Duration.msec20.rawValue / 1000
        print(detectorFrameUnit.description)
        count = count - (count % detectorFrameUnit)
        guard 0 < count else { return } //Detection Unit check
        guard 0 < inNumPackets else { return } //Buffer size check
        guard inBuffer != nil else { return } //Memory Address Equality check
        //@TODO: Memory + CPU Optimization by using a synchronous Singleton usage of voiceActivityDetector (Bad access due to heap overwrite!!! @TODO: Sync memory of VAD and perform mem-check
        DispatchQueue.main.async {
            NotificationCenter.default.post(name: .audioBufferNotification, object: nil, userInfo: ["frames":frames, "count": detectorFrameUnit]);
        }
        
        //@TODO: Async call, will audioRecorder recieve it in time? Check side-effects
        
        //*================= VOICE ACTIVITY DETECTION    ======================*//
        receivedUserData.writeToFile(
            buffer: inBuffer,
            numberOfPackets: inNumPackets,
            inPacketDesc: inPacketDesc)
        
        if !(receivedUserData.isRunning) {
            return
        }
        
        AudioQueueEnqueueBuffer(inAQ, inBuffer, 0, nil)
        
    }
    
    func prepare() throws {
        print("Preparing AudioQueueRecorder..")
        dataFormat = currentMusicDataFormat
        
        var err: OSStatus = noErr
        var aAudioFileID: AudioFileID?
        var fileName : String = "elementa-note-" + Int.random(in: 1..<1000).description + ".wav"
        guard documentDirectoryURL != nil else {
                    debugPrint("Error: Failed to fetch documentDirectoryURL")
                    throw RuntimeError("[ARFileManager] FailedtoFetchDocumentURL");
        }
        var doc : String = self.documentDirectoryURL!.path
        var absolutePath: URL
        if let absolutePath = URL(string: doc)?.appendingPathComponent(fileName) {
                let audioFilePathURL = URL(fileURLWithPath: absolutePath.absoluteString)
                print("AudioFilePathURL: " + audioFilePathURL.absoluteString)
            //AudioFileOpenURL(audioFilePathURL as CFURL, .readWritePermission, kAudioFileWAVEType, &aAudioFileID)
                err = AudioFileCreateWithURL(audioFilePathURL as CFURL,
                               kAudioFileWAVEType,
                               &currentMusicDataFormat,
                               AudioFileFlags.eraseFile,
                               &aAudioFileID)
            if err != noErr { throw RuntimeError("Error during AudioFileCreateURL: " + err.description) }
                print("AudioFileID: " + aAudioFileID.debugDescription)
            audioFile = aAudioFileID
                audioFilePathURLGlobal = audioFilePathURL
        } else {
                throw RuntimeError("AudioFilePathURL was nil at prepare.")
        }
    }
    var documentDirectoryURL: URL? {
            return fileManager.urls(for: .documentDirectory, in: .userDomainMask).first
        }
    func prepareQueue() throws {
        print("Preparing a Buffer Queue for AudioQueueRecorder..")
        var aQueue: AudioQueueRef!
        AudioQueueNewInput(
            &currentMusicDataFormat,
            myAudioCallback,
            unsafeBitCast(self, to: UnsafeMutableRawPointer.self),
            .none,
            CFRunLoopMode.commonModes.rawValue,
            0,
            &aQueue)
        
        if let aQueue = aQueue{
            audioQueue = aQueue
        } else {
            throw RuntimeError("AudioQueue assignment failure during prepareQueue()")
        }
        
    }
    
    func startRecord(){
        print("Recording started")
        currentPacket = 0
        isRunning = true
        silenceCount = 0
        consecutiveSpeech = 0
        AudioQueueStart(audioQueue, nil)
        
    }

    func cutOffComingSoon(){
        NotificationCenter.default.post(name: .cutOffComingSoon, object: nil, userInfo: ["comingSoon": true]);
    }
    
    func stopRecord(){
        
        isRunning = false
        silenceCount = 0
        consecutiveSpeech = 0
        AudioQueueStop(audioQueue, true)
        AudioQueueDispose(audioQueue, true)
        print("Recording stopped.")
        try! closeFile()
        print("Notifying AppDelegate")
        NotificationCenter.default.post(name: .audioRecordedNotification, object: nil, userInfo: ["recorded":true]);
        NotificationCenter.default.post(name: .audioPathNotification, object: nil, userInfo: ["audioPath":audioFilePathURLGlobal!]);
    }
    
func writeToFile(buffer: UnsafeMutablePointer<AudioQueueBuffer>,numberOfPackets:UInt32,inPacketDesc:Optional<UnsafePointer<AudioStreamPacketDescription>>){
        print("Writing to file..")
        print(audioFile?.debugDescription)
        /*guard let audioFile = audioFile else{
            print("Will not write empty buffer to file. Returning for next..")
            return
        }*/
        
        var newNumPackets: UInt32 = numberOfPackets
        if (numberOfPackets == 0 && dataFormat.mBytesPerPacket != 0){
            newNumPackets = buffer.pointee.mAudioDataByteSize / dataFormat.mBytesPerPacket
        }
        
        let inNumPointer = UnsafeMutablePointer<UInt32>.allocate(capacity: 1)
        inNumPointer.initialize(from: &newNumPackets, count: 1)
        
        let writeResult = AudioFileWritePackets(audioFile!,
                              false,
                              buffer.pointee.mAudioDataByteSize,
                              inPacketDesc,
                              currentPacket,
                              inNumPointer,
                              buffer.pointee.mAudioData)
        
        currentPacket += Int64(numberOfPackets)
        
        if writeResult != noErr{
            // handle error
            print("Error during writeToFile")
        }
        
    }
    
    func closeFile() throws {
        print("closing file..")
        if let audioFile = audioFile{
            AudioFileClose(audioFile)
        } else {
            throw RuntimeError("Error during audioFile assignment in closeFile()")
        }
    }
    
    func setupBuffer() throws {
        print("Setting up isolated buffer pointer in AudioQueueRecorder..")
        // typically 3
        let kNumberBuffers: Int = 3

        // typically 0.5
        bufferByteSize = deriveBufferSize(audioQueue: audioQueue, audioDataFormat: currentMusicDataFormat, seconds: 0.5)

        for i in 0..<kNumberBuffers{
            
            var newBuffer: AudioQueueBufferRef? = nil
            
            AudioQueueAllocateBuffer(
                audioQueue,
                bufferByteSize,
                &newBuffer)
            
            if let newBuffer = newBuffer{
                buffers.append(newBuffer)
            } else {
                throw RuntimeError("Error during buffer append in setupBuffer()")
            }
            
            AudioQueueEnqueueBuffer(
                audioQueue,
                buffers[i],
                0,
                nil)
            
        }
    }
   /* func analyzeAudioBuffer(buffer: UnsafeMutablePointer<AudioQueueBuffer>) {
    
        let frames = buffer.pointee.mAudioData.assumingMemoryBound(to: Int16.self)
        var count = Int(buffer.pointee.mAudioDataByteSize) / MemoryLayout<Int16>.size
    let detectorFrameUnit = Int(currentMusicDataFormat.mSampleRate) * VoiceActivityDetector.Duration.msec10.rawValue / 1000
    count = count - (count % detectorFrameUnit)
    guard 0 < count else { return }
    
    let voiceActivity = voiceActivityDetector.detect(frames: frames, count: count)
    //@TODO: Async call, will audioRecorder recieve it in time? Check side-effects
    DispatchQueue.main.async {
      self.voiceActivity = voiceActivity
    }
  }*/
    func deriveBufferSize(audioQueue: AudioQueueRef, audioDataFormat: AudioStreamBasicDescription, seconds: Float64) -> UInt32{
        
        let maxBufferSize:UInt32 = 0x50000
        var maxPacketSize:UInt32 = audioDataFormat.mBytesPerPacket
        
        if (maxPacketSize == 0) {
            
            var maxVBRPacketSize = UInt32(MemoryLayout<UInt32>.size)
            AudioQueueGetProperty(audioQueue, kAudioQueueProperty_MaximumOutputPacketSize, &maxPacketSize, &maxVBRPacketSize)
            
        }
        
        let numBytesForTime = UInt32(Float64(audioDataFormat.mSampleRate) * Float64(maxPacketSize) * Float64(seconds))
        let outBufferSize = UInt32(numBytesForTime < maxBufferSize ? numBytesForTime : maxBufferSize)
        
        return outBufferSize
    }
    /*===================== OBSERVER PATTERNS ===========================*/
    
    /* Recieve notifications when the VAD does not detect voice */
    @objc
    func voiceActivityObserver(_ notification: Notification) -> Void {
        guard let userInfo = notification.userInfo else {return}
        
        if let vadResponse = userInfo["vadResult"] as? Int32 {
            if(vadResponse != 1){ //0 values & invalid buffer readings count as silence
                silenceCount = silenceCount + 1;
                print("Silence count is now \(silenceCount)");
                
                if(silenceCount == NOTE_CUTOFF - 2){
                    cutOffComingSoon()
                }
                if(silenceCount == NOTE_CUTOFF){
                    print("Stopping Record...")
                    stopRecord() 
                }
            } else {
                consecutiveSpeech = consecutiveSpeech + 1
                if(consecutiveSpeech == GAP_LIMIT){
                    silenceCount = 0 //Reset silence tracker as user is speaking
                    consecutiveSpeech = 0
                }
            }
        } else {
            print("vadResult could not be cast as Int from Int32")
        }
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
    

