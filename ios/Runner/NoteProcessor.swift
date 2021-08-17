//
//  NoteProcessor.swift
//  Runner
//
//  Created by Rayyan Jafri on 17/08/2021.
//
import AVFoundation
import Foundation
import Spokestack
public class NoteProcessor : NSObject {
    public var configuration: SpeechConfiguration
    
    @objc public init(_configuration: SpeechConfiguration) {
        configuration = _configuration;
    }
    
    public var context: SpeechContext
   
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
    
}
extension NoteProcessor: SpeechProcessor {
    
    public func startStreaming() {
        <#code#>
    }
    
    public func stopStreaming() {
        <#code#>
    }
    
    public func process(_ frame: Data) {
        //@TODO: Insert Note Buffering Code
        dataToPCMBuffer(format: AVAudioFormat.init(standardFormatWithSampleRate: configuration.sampleRate, channels: 1), data: frame as NSData)
    }
}
