//
//  AudioTTSManager.swift
//  Runner
//
//  Created by Rayyan Jafri on 21/09/2021.
//

import Foundation
import AVFoundation
public class AudioManager: NSObject, AVAudioPlayerDelegate {
    private lazy var audioPlayer: AVQueuePlayer? = nil;
    /*=============== TTS INTERACTIONS ======================*/
    private lazy var yourNoteWasAdded: AVPlayerItem? = nil;
    private lazy var howCanIHelp: AVPlayerItem? = nil;
    private lazy var sorryIDidntGetThat: AVPlayerItem? = nil;
    private lazy var whatIsYourNote: AVPlayerItem? = nil;
    private lazy var whatIsYourStepNote: AVPlayerItem? = nil;
    /*=============== EARCON SOUNDS   ======================*/
    private lazy var positiveBeep: AVPlayerItem? = nil;
    private lazy var negativeBeep: AVPlayerItem? = nil;
    /*================ ERROR MESSAGES ======================*/
    private lazy var errorStepNote: AVPlayerItem? = nil;
    private lazy var errorNumber: AVPlayerItem? = nil;
    private lazy var errorStepNumber: AVPlayerItem? = nil;
    private lazy var errorEmptyExperiment: AVPlayerItem? = nil;
    private lazy var errorStepsBefore: AVPlayerItem? = nil;
    private lazy var errorStepsAfter: AVPlayerItem? = nil;
    override init() {
        super.init();
        try! loadAssets();
    }
    func loadAssets () throws -> Void {
        let group = DispatchGroup();
        group.enter();
        try DispatchQueue.global(qos:.background).sync {
            print("[AudioManager] Loading Assets..");
        do {
        let a = URL(fileURLWithPath:Bundle.main.path(forResource: "sorry-i-didnt-get-that", ofType: "wav")!);
        let b = URL(fileURLWithPath:Bundle.main.path(forResource: "your-note-was-added", ofType: "wav")!);
        let c = URL(fileURLWithPath: Bundle.main.path(forResource: "how-can-i-help", ofType: "wav")!);
        let d = URL(fileURLWithPath:Bundle.main.path(forResource: "what-is-your-note", ofType: "wav")!);
        let e = URL(fileURLWithPath:Bundle.main.path(forResource: "what-is-your-note-for-this-step", ofType: "wav")!);
        let f = URL(fileURLWithPath:Bundle.main.path(forResource: "you-cant-make-a-step-note-before-you-start-the-protocol", ofType: "wav")!);
        let whatStepNote = URL(fileURLWithPath:Bundle.main.path(forResource: "what-is-your-note-for-this-step", ofType: "wav")!);
        let cantFindStepNum = URL(fileURLWithPath:Bundle.main.path(forResource: "i-cant-find-a-step-with-this-number", ofType: "wav")!);
        let afterThis = URL(fileURLWithPath:Bundle.main.path(forResource: "there-are-no-steps-after-this-one", ofType: "wav")!);
        let beforeThis = URL(fileURLWithPath:Bundle.main.path(forResource: "there-are-no-steps-before-this-one", ofType: "wav")!);
        let cantRecog = URL(fileURLWithPath:Bundle.main.path(forResource: "i-cant-recognize-this-number", ofType: "wav")!);
        let emptyExpr = URL(fileURLWithPath:Bundle.main.path(forResource: "i-cant-recognize-this-number", ofType: "wav")!);
        let pos = URL(fileURLWithPath:Bundle.main.path(forResource: "positive-beep", ofType: "wav")!);
        let neg = URL(fileURLWithPath:Bundle.main.path(forResource: "negative-beep", ofType: "wav")!);
            
        positiveBeep = try AVPlayerItem(url: pos);
        negativeBeep = try AVPlayerItem(url: neg);
        sorryIDidntGetThat = try AVPlayerItem(url: a);
        yourNoteWasAdded = try AVPlayerItem(url: b);
        howCanIHelp = try AVPlayerItem(url: c);
        whatIsYourNote = try AVPlayerItem(url: d);
        whatIsYourStepNote = try AVPlayerItem(url: whatStepNote);
        errorStepNote = try AVPlayerItem(url: f);
        errorNumber = try AVPlayerItem(url: cantRecog);
        errorStepNumber = try AVPlayerItem(url: cantFindStepNum);
        errorEmptyExperiment = try AVPlayerItem(url: emptyExpr);
        errorStepsBefore = try AVPlayerItem(url: beforeThis);
        errorStepsAfter = try AVPlayerItem(url: afterThis);
    
        audioPlayer = AVQueuePlayer.init();
            
        audioPlayer?.automaticallyWaitsToMinimizeStalling = false;
        } catch let error {
            throw RuntimeError("[AudioManager] Error during asset load: " + error.localizedDescription);
        }
            group.leave();
        }
        group.notify(queue: DispatchQueue.global(qos: .background), execute: {
            print("[AudioManager] Assets loaded.");
        })
    }
    func parseAudioTTS(_ text: String) -> Bool{
            print("[AudioManager-parseAudioTTS (Thread: " + Thread.current.description + "]");
            switch text {
                case "How can I help?":
                    print("Start: How can I help?");
                    playAudio(howCanIHelp!);
                    return true;
                case "Start: What is your note?":
                    print("What is your note?");
                    playAudio(whatIsYourNote!);
                    return true;
                case "What is your note for this step?":
                    print("Start: What is your note for this step?");
                    playAudio(whatIsYourStepNote!)
                    return true;
                case "Your note was added":
                    print("Start: Your note was added");
                    playAudio(yourNoteWasAdded!);
                    return true;
                default:
                    return false;
            }
    }
    func parseErrorMessages(_ text: String) -> Bool {
        print("[AudioManager-parseErrorMessages (Thread: " + Thread.current.description + "]" + text);
            switch text {
            case "You can't make a step note until you start the protocol.":
                print("You can't make a step note until you start the protocol.");
                playAudio(errorStepNote!);
                return true;
            case "I can't recognize this number.":
                print("I can't recognize this number.");
                playAudio(errorNumber!);
                return true;
            case "I can't find a step with this number":
                print("I can't find a step with this number");
                playAudio(errorStepNumber!);
                return true;
            case "This experiment doesn't have a protocol":
                print("This experiment doesn't have a protocol");
                playAudio(errorEmptyExperiment!);
                return true;
            case "There are no steps before this one." :
                print("There are no steps before this one.");
                playAudio(errorStepsBefore!);
                return true;
            case "There are no steps after this one." :
                print("There are no steps after this one.");
                playAudio(errorStepsAfter!);
                return true;
            case "Sorry I didn't get that":
                print("Sorry I didn't get that");
                playAudio(sorryIDidntGetThat!);
                return true;
            default:
                print("Command had no errors.");
                return false
            }
    }
    private func playAudio(_ audioItem: AVPlayerItem){
       
        DispatchQueue.main.sync {
            self.audioPlayer?.insert(audioItem, after: nil);
            self.audioPlayer?.playImmediately(atRate: 1.0);
            print("[AudioManager (Thread: " + Thread.current.description + "] Playing Audio @ 1.0..: ");
        
        }
    }
    public func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
            switch player {
            case self.howCanIHelp:
                print("Finished: How can I help?");
                self.audioPlayer?.remove(self.howCanIHelp!);
                self.playAudio(self.positiveBeep!);
                break;
            case self.whatIsYourNote:
                print("Finished: What is your note?");
                self.audioPlayer?.remove(self.whatIsYourNote!);
                self.playAudio(self.positiveBeep!);
                break;
            case self.whatIsYourStepNote:
                print("Finished: What is your step note?");
                self.audioPlayer?.remove(self.whatIsYourStepNote!);
                self.playAudio(self.positiveBeep!);
                break;
            case self.yourNoteWasAdded:
                print("Finished: Your note was added.");
                self.audioPlayer?.remove(self.yourNoteWasAdded!);
                self.playAudio(self.negativeBeep!);
                break;
            case self.sorryIDidntGetThat:
                print("Finished: Sorry I didn't get that.");
                self.audioPlayer?.remove(self.sorryIDidntGetThat!);
                self.playAudio(self.negativeBeep!);
                break;
            case self.positiveBeep:
                print("Finished: Positive Beep");
                self.audioPlayer?.remove(self.positiveBeep!);
                /*=============== PIPELINE RE-ACTIVATION POINT ================*/
                NotificationCenter.default.post(name: .pipelineToggleNotification, object: nil, userInfo:   ["pipeline": true]);
                break;
            case self.negativeBeep:
                print("Finished: Negative Beep");
                self.audioPlayer?.remove(self.negativeBeep!);
                NotificationCenter.default.post(name: .pipelineToggleNotification, object: nil, userInfo:   ["pipeline": false]);
                break;

            default:
                ///Audio was error
                print("Finished: Elementa Error");
                self.audioPlayer?.removeAllItems();
                //playAudio(negativeBeep!);
                break;
            }
    }
    public func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: Error?) {
        print("[AudioManager] Encountered error during decoding: " + error!.localizedDescription);
    }
}
