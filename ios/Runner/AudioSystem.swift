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
        let audioPlayer : AVAudioPlayer = positive ? positiveBeep! : negativeBeep!
        currentCallbackFunction = callback
        audioPlayer.play();
        playingAudio = true
            print("[AudioManager (Thread: " + Thread.current.description + "] Playing Beep.. ");
    }
    
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool){
        if(currentCallbackFunction != nil){
            print("[Audio System] Playback finished. Invoking callback function")
            currentCallbackFunction!(player, flag)
        } else {
            print("[Audio System] Playback finished with no callback assigned")
        }
    }
    func configureAudioSessionForPlayback() {
        do {
            print("[Audio System] Configuring Audio Session for Playback..")
            try AVAudioSession.sharedInstance().setCategory(
                .playback,
                mode: .default,
                options: [.duckOthers, .allowBluetooth, .allowAirPlay]
            )
            try AVAudioSession.sharedInstance().setActive(true, options: [])
        } catch {
            print("Error configuring audio session for playback: \(error.localizedDescription)")
        }
    }

    func configureAudioSessionForRecording() {
        do {
            print("[Audio System] Configuring Audio Session for Recording..")
            try AVAudioSession.sharedInstance().setCategory(
                .playAndRecord,
                mode: .default,
                options: [.allowBluetooth, .defaultToSpeaker]
            )
            try AVAudioSession.sharedInstance().setActive(true, options: [])
        } catch {
            print("Error configuring audio session for recording: \(error.localizedDescription)")
        }
    }
    func setAudioDucking(value: Bool){
        print("setAudioDucking( \(value) )")
       
            do {
                try AVAudioSession.sharedInstance().setActive(value, options: .notifyOthersOnDeactivation)
            } catch let error {
                print(error.localizedDescription)
                setAudioDucking(value: value)
            }
        
    }
    func audioFileDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool){
        print("[Audio System] Audio File from MethodChannel: Playback finished")
         DispatchQueue.main.async {
            self.audioChannel.invokeMethod("audioFinished", arguments: nil)
            print("Note finished playing.");
        }
    }
    private func setupAudio(url: URL) -> Int {
        print("Setting up AVPlayer with url: " + url.absoluteString)
        do {
            audioPlayer = try AVAudioPlayer.init(contentsOf: url);
            let duration = audioPlayer!.duration;
            audioPlayer!.delegate = self;
            audioPlayer!.prepareToPlay();
           // setAudioDucking(value: false) //prepareToPlay will duck us
            return Int(duration)
        } catch let error {
            print("Error during Play Note: " + error.localizedDescription);
            return 0
        }
    
    }
    /*========================= PLAYBACK CHANNEL API =========================*/
    func methodChannelHandler(call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "loadAssetAudio":
            let fileName = call.arguments as! String;
            print("Parsing URL from Flutter: " + fileName);
            let url : URL = URL(fileURLWithPath: Bundle.main.path(forResource: fileName, ofType: nil)!, isDirectory: false);
            result(setupAudio(url: url))
            break;
        case "loadAudio":
            let x = call.arguments as! String;
            print("Parsing URL from Flutter: " + x);
            let url : URL = URL(fileURLWithPath: x, isDirectory: false);
            result(setupAudio(url: url))
            break;
        case "playAudio":
            playingAudio = true;
            playAudio(audioPlayer!, callback: audioFileDidFinishPlaying);
            var time : Int = 0;
                timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] timer in
                    if(self?.audioPlayer?.isPlaying != nil && self?.audioPlayer?.isPlaying == true){
                        time += 1;
                        DispatchQueue.main.async {
                            self?.audioChannel.invokeMethod("noteTimestamp", arguments: time);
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
               // setAudioDucking(value: false)
                audioPlayer?.stop();
                audioPlayer?.currentTime = 0; //AVAudioPlayer doesn't reset seek on stop
                playingAudio = false
            }
            break;
        case "pauseAudio":
            if(audioPlayer?.isPlaying != nil && audioPlayer?.isPlaying == true){
               // setAudioDucking(value: false)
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
