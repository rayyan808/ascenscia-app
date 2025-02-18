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
        NotificationCenter.default.addObserver(
                   self,
                   selector: #selector(handleRouteChange(_:)),
                   name: AVAudioSession.routeChangeNotification,
                   object: AVAudioSession.sharedInstance()
               )
        audioChannel.setMethodCallHandler(methodChannelHandler)
        try! _loadAssets()
        NotificationCenter.default.addObserver(
                  self,
                  selector: #selector(audioSessionInterruption(_:)),
                  name: AVAudioSession.interruptionNotification,
                  object: AVAudioSession.sharedInstance()
              )
    }
  
    deinit 
    {
            NotificationCenter.default.removeObserver(self)
    }
  
    @objc private func audioSessionInterruption(_ notification: Notification) {
            guard let userInfo = notification.userInfo,
                  let typeValue = userInfo[AVAudioSessionInterruptionTypeKey] as? UInt,
                  let type = AVAudioSession.InterruptionType(rawValue: typeValue) else { return }

            switch type {
            case .began:
                print("Microphone access lost")
                /*DispatchQueue.main.async {
                   self.audioChannel.invokeMethod("hasMicrophoneAccess", arguments: false)
               }*/
            case .ended:
                print("Microphone access regained")
                /*DispatchQueue.main.async {
                   self.audioChannel.invokeMethod("hasMicrophoneAccess", arguments: true)
                }*/
            @unknown default:
                break
            }
        }

    @objc private func handleRouteChange(_ notification: Notification) {
           logAudioInputsAndOutputs()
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
    func logAudioInputsAndOutputs() {
        let session = AVAudioSession.sharedInstance()
        
        do {
            try session.setActive(true)
            
            for input in session.availableInputs ?? [] {
                DispatchQueue.main.async {
                    self.audioChannel.invokeMethod("currentSource", arguments: input.portType.rawValue)
               }
            }
            
            for output in session.currentRoute.outputs {
                DispatchQueue.main.async {
                    self.audioChannel.invokeMethod("currentSink", arguments: output.portType.rawValue)
                }
            }
        } catch {
            print("Failed to activate audio session: \(error)")
        }
    }
}
