//
//  ElementaPipeline.swift
//  Runner
//
//  Created by Rayyan Jafri on 16/08/2021.
//
import Spokestack
import Foundation
public class ElementaPipeline : SpeechPipeline {

    override func apply(builder: SpeechPipeline) -> SpeechPipeline.Builder {
        var stages = arrayListOf<String>()
        //stages.add("io.spokestack.spokestack.webrtc.AutomaticGainControl")
        //stages.add("io.spokestack.spokestack.webrtc.AcousticNoiseSuppressor")
        stages.add("io.spokestack.spokestack.webrtc.VoiceActivityDetector")
        //stages.add("io.spokestack.spokestack.webrtc.VoiceActivityTrigger")
        stages.add("io.spokestack.spokestack.wakeword.WakewordTrigger")
        stages.add("io.spokestack.spokestack.ActivationTimeout")
        stages.add("io.spokestack.spokestack.asr.SpokestackCloudRecognizer")
        //stages.add("io.spokestack.spokestack.microsoft.AzureSpeechRecognizer")
        stages.add("com.elementa.elementa.NoteProcessor")
        return builder
                .setInputClass("io.spokestack.spokestack.android.MicrophoneInput")
                .setStageClasses(stages)
    }
    public override init(configuration: SpeechConfiguration, listeners: [SpokestackDelegate], stages: [SpeechProcessor], context: SpeechContext) {
        <#code#>
    }
}
