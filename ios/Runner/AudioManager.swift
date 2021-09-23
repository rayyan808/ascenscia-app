//
//  AudioTTSManager.swift
//  Runner
//
//  Created by Rayyan Jafri on 21/09/2021.
//

import Foundation
import AVFoundation
public class AudioManager: NSObject, AVAudioPlayerDelegate {
    /*=============== TTS INTERACTIONS ======================*/
    private lazy var yourNoteWasAdded: AVAudioPlayer? = nil;
    private lazy var howCanIHelp: AVAudioPlayer? = nil;
    private lazy var sorryIDidntGetThat: AVAudioPlayer? = nil;
    private lazy var whatIsYourNote: AVAudioPlayer? = nil;
    private lazy var whatIsYourStepNote: AVAudioPlayer? = nil;
    /*=============== EARCON SOUNDS   ======================*/
    private lazy var positiveBeep: AVAudioPlayer? = nil;
    private lazy var negativeBeep: AVAudioPlayer? = nil;
    /*================ ERROR MESSAGES ======================*/
    private lazy var errorStepNote: AVAudioPlayer? = nil;
    private lazy var errorNumber: AVAudioPlayer? = nil;
    private lazy var errorStepNumber: AVAudioPlayer? = nil;
    private lazy var errorEmptyExperiment: AVAudioPlayer? = nil;
    private lazy var errorStepsBefore: AVAudioPlayer? = nil;
    private lazy var errorStepsAfter: AVAudioPlayer? = nil;
    override init() {
        super.init();
        try! loadAssets();
    }
    func loadAssets () throws -> Void {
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
        
        positiveBeep = try AVAudioPlayer.init(contentsOf: pos);
        positiveBeep?.delegate = self;
        positiveBeep?.prepareToPlay();
        negativeBeep = try AVAudioPlayer.init(contentsOf: neg);
        negativeBeep?.delegate = self;
        negativeBeep?.prepareToPlay();
        sorryIDidntGetThat = try AVAudioPlayer.init(contentsOf: a);
        sorryIDidntGetThat?.delegate = self;
        sorryIDidntGetThat?.prepareToPlay();
        yourNoteWasAdded = try AVAudioPlayer.init(contentsOf: b);
        yourNoteWasAdded?.delegate = self;
        yourNoteWasAdded?.prepareToPlay();
        howCanIHelp = try AVAudioPlayer.init(contentsOf: c);
        howCanIHelp?.delegate = self;
        howCanIHelp?.prepareToPlay();
        whatIsYourNote = try AVAudioPlayer.init(contentsOf: d);
        whatIsYourNote?.delegate = self;
        whatIsYourNote?.prepareToPlay();
        whatIsYourStepNote = try AVAudioPlayer.init(contentsOf: whatStepNote);
        whatIsYourStepNote?.delegate = self;
        whatIsYourStepNote?.prepareToPlay();
        errorStepNote = try AVAudioPlayer.init(contentsOf: f);
        errorStepNote?.delegate = self;
        errorStepNote?.prepareToPlay();
        errorNumber = try AVAudioPlayer.init(contentsOf: cantRecog);
        errorStepNote?.delegate = self;
        errorStepNote?.prepareToPlay();
        errorStepNumber = try AVAudioPlayer.init(contentsOf: cantFindStepNum);
        errorStepNumber?.delegate = self;
        errorStepNumber?.prepareToPlay();
        errorEmptyExperiment = try AVAudioPlayer.init(contentsOf: emptyExpr);
        errorEmptyExperiment?.delegate = self;
        errorEmptyExperiment?.prepareToPlay();
        errorStepsBefore = try AVAudioPlayer.init(contentsOf: beforeThis);
        errorStepsBefore?.delegate = self;
        errorStepsBefore?.prepareToPlay();
        errorStepsAfter = try AVAudioPlayer.init(contentsOf: afterThis);
        errorStepsAfter?.delegate = self;
        errorStepsAfter?.prepareToPlay();
        } catch let error {
            throw RuntimeError("[AudioManager] Error during asset load: " + error.localizedDescription);
        }
    }
    func parseAudioTTS(_ text: String) -> Bool{
        
        switch text {
            case "How can I help?":
                print("How can I help?");
                playAudio(howCanIHelp!);
                return true;
            case "What is your note?":
                print("What is your note?");
                playAudio(whatIsYourNote!);
                return true;
            case "What is your note for this step?":
                print("What is your note for this step?");
                playAudio(whatIsYourStepNote!)
                return true;
            case "Your note was added":
                print("Your note was added");
                playAudio(yourNoteWasAdded!);
                return true;
            default:
                return false;
            }
    }
    func parseErrorMessages(_ text: String) -> Bool {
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
    private func playAudio(_ audio: AVAudioPlayer){
       // DispatchQueue.global().async {
            ///Refactor into a mapping of String : AVAudioPlayer
        DispatchQueue.main.async {
            print("[AudioManager (Thread: " + Thread.current.description + "] Playing Audio..: " + audio.description);
            audio.play();
        }
       // }
    }
    public func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        
        switch player {
        case howCanIHelp:
            print("Finished: How can I help?");
            playAudio(positiveBeep!);
            
            break;
        case whatIsYourNote:
            print("Finished: What is your note?");
            playAudio(positiveBeep!);
            break;
        case whatIsYourStepNote:
            print("Finished: What is your step note?");
            playAudio(positiveBeep!);
            break;
        case yourNoteWasAdded:
            print("Finished: Your note was added.");
            playAudio(negativeBeep!);
            break;
        case sorryIDidntGetThat:
            print("Finished: Sorry I didn't get that.");
            playAudio(negativeBeep!);
            break;
        case positiveBeep:
            print("Finished: Positive Beep");
            /*=============== PIPELINE RE-ACTIVATION POINT ================*/
            NotificationCenter.default.post(name: .pipelineToggleNotification, object: nil, userInfo: ["pipeline": true]);
            break;
        case negativeBeep:
            print("Finished: Negative Beep");
            break;

        default:
            ///Audio was error
            print("Finished: Elementa Error");
            //playAudio(negativeBeep!);
            break;
        }
    }
    public func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: Error?) {
        print("[AudioManager] Encountered error during decoding: " + error!.localizedDescription);
    }
}
