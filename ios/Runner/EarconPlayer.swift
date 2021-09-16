//
//  EarconPlayer.swift
//  Runner
//
//  Created by Rayyan Jafri on 09/09/2021.
//

import Foundation
import AVFoundation
class EarconPlayer : EarconDelegate {
    var player: AVPlayer!;
    var soundScape: [Int:URL?] = [:];
    init() throws {
        if let bundlePath = Bundle.main.path(forResource: "earcon", ofType: "bundle") {
            let bundle = Bundle(path: bundlePath);
            soundScape.updateValue(bundle?.url(forResource: "positive-beep", withExtension: "wav"), forKey: 0)
            soundScape.updateValue(bundle?.url(forResource: "negative-beep", withExtension: "wav"), forKey: 1)
            player = AVPlayer.init(url: soundScape[0]!!);
        } else {
            throw RuntimeError("Earcon Bundle could not be loaded.");
        }
    }
    func playEarcon(_ id: Int) throws {
        do {
            let val = soundScape[id]!!;
            print("[EarconPlayer] Playing: " + val.absoluteString);
            player.replaceCurrentItem(with: AVPlayerItem(url: val))
            player.play()
        } catch let error as NSError {
            throw RuntimeError("Error during playEarcon: " + error.localizedDescription);
        }
    }
}
