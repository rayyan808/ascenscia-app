//
//  AudioSystem.swift
//  Runner
//
//  Created by Rayyan Jafri on 17/05/2024.
//

import UIKit
import Flutter
import AVFoundation
import MicrosoftCognitiveServicesSpeech
import Network

class AudioSystem : NSObject, AVAudioPlayerDelegate {
    var audioChannel : FlutterMethodChannel;
    /*=============== AVAudio Configs   ======================*/
    var positiveBeep: AVAudioPlayer? = nil;
    var negativeBeep: AVAudioPlayer? = nil;
    var audioPlayer: AVAudioPlayer? = nil;
    var playingAudio = false;
    var timer: Timer? = nil
    var currentCallbackFunction : ((AVAudioPlayer, Bool) -> ())? = nil
    
    init(audioChannel: FlutterMethodChannel) {
        self.audioChannel = audioChannel
        super.init()
        
        audioChannel.setMethodCallHandler(methodChannelHandler)
        try! _loadAssets()
    }
    
    func isBluetoothDeviceConnected() -> Bool {
        let audioSession = AVAudioSession.sharedInstance()
        let currentRoute = audioSession.currentRoute

        for output in currentRoute.outputs {
            if output.portType == .bluetoothA2DP || output.portType == .bluetoothHFP || output.portType == .bluetoothLE {
                return true
            }
        }
        
        return false
    }
    /** This turns of globally, avoid use */
    func deactivateAudioSession() {
        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setActive(false, options: .notifyOthersOnDeactivation)
        } catch let error as NSError {
            print("Error deactivating AudioSession: \(error.localizedDescription)")
        }
    }
    
    func setAudioPlayback() {
        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.playback, mode: .default, options: [ .duckOthers,.allowBluetooth])
            if(!isBluetoothDeviceConnected()){
                try audioSession.overrideOutputAudioPort(.speaker)
            }
            
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
        } catch let error as NSError {
            print("Error during AudioSession setup for playback: \(error.localizedDescription)")
        }
    }
    func setAudioRecordingAndPlayback() {
        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.playAndRecord, mode: .default, options: [ .duckOthers,.allowBluetooth])
            if(!isBluetoothDeviceConnected()){
                try audioSession.overrideOutputAudioPort(.speaker)
            }
            
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
        } catch let error as NSError {
            print("Error during AudioSession setup for playback: \(error.localizedDescription)")
        }
    }
    func setAudioRecording() {
        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.playAndRecord, mode: .default, options: [.allowBluetooth, .mixWithOthers])
            
            let currentRoute = audioSession.currentRoute
                    for input in currentRoute.inputs {
                        print("Current input: \(input.portName) - \(input.portType)")
                    }
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
        } catch let error as NSError {
            print("Error during AudioSession setup for recording: \(error.localizedDescription)")
        }
    }
    func _loadAssets() throws -> Void {
        
        do {
            let pos = URL(fileURLWithPath:Bundle.main.path(forResource: "positive-beep", ofType: "wav")!);
            let neg = URL(fileURLWithPath:Bundle.main.path(forResource: "negative-beep", ofType: "wav")!);
            positiveBeep = try AVAudioPlayer(contentsOf: pos);
            positiveBeep?.delegate = self;
            positiveBeep?.enableRate = true;
            positiveBeep?.rate = 2.0;
            positiveBeep?.prepareToPlay();
            negativeBeep = try AVAudioPlayer(contentsOf: neg);
            negativeBeep?.delegate = self;
            negativeBeep?.enableRate = true;
            negativeBeep?.rate = 2.0;
            negativeBeep?.prepareToPlay();
        } catch let error {
            throw RuntimeError("Elementa Beep assets failed to load from bundle: " + error.localizedDescription)
        }
    }
    func playAudio(_ audioPlayer: AVAudioPlayer, callback: @escaping (AVAudioPlayer, Bool) -> ()) {
        currentCallbackFunction = callback
        audioPlayer.play();
        playingAudio = true
            print("[AudioManager (Thread: " + Thread.current.description + "] Playing Audio.. ");
    }
    func playBleep(positive: Bool, callback: @escaping (AVAudioPlayer, Bool) -> ()){
        playAudio(positive ? positiveBeep! : negativeBeep!, callback: callback)
    }
    
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool){
        if(currentCallbackFunction != nil){
            print("[Audio System] Playback finished. Invoking callback function")
            currentCallbackFunction!(player, flag)
        } else {
            print("[Audio System] Playback finished with no callback assigned")
        }
    }
    func audioFileDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool){
        print("[Audio System] Audio File from MethodChannel: Playback finished")
    }
    
    /*========================= PLAYBACK CHANNEL API =========================*/
    func methodChannelHandler(call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "loadAudio":
            let x = call.arguments as! String;
            print("Parsing URL from Flutter: " + x);
            let url : URL = URL(fileURLWithPath: x, isDirectory: false);
            print("Setting up AVPlayer with url: " + url.absoluteString)
            do {
                audioPlayer = try AVAudioPlayer.init(contentsOf: url);
                let duration = audioPlayer!.duration;
                audioPlayer!.delegate = self;
                audioPlayer!.prepareToPlay();
                result(Int(duration));
            } catch let error {
                print("Error during Play Note: " + error.localizedDescription);
            }
            break;
        case "playAudio":
            playingAudio = true;
            playAudio(audioPlayer!, callback: audioFileDidFinishPlaying);
            var time : Int = 0;
                timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] timer in
                    if(self?.audioPlayer?.isPlaying != nil && self?.audioPlayer?.isPlaying == true){
                        time += 1;
                        DispatchQueue.main.async {
                            playbackChannel?.invokeMethod("audioTimestamp", arguments: time);
                        }
                    } else {
                        if let timer = self?.timer {
                                timer.invalidate()
                                self?.timer = nil
                            }
                    }
                }
            break;
        case "stopAudio":
            if(audioPlayer?.isPlaying != nil && audioPlayer?.isPlaying == true){
                audioPlayer?.stop();
                audioPlayer?.currentTime = 0; //AVAudioPlayer doesn't reset seek on stop
                playingAudio = false
            }
            break;
        case "pauseAudio":
            if(audioPlayer?.isPlaying != nil && audioPlayer?.isPlaying == true){
                audioPlayer?.pause();
                playingAudio = false
            }
            break;
        default:
            print("Received invalid Call Method through Playback Channel")
            break;
        }
    }
}
