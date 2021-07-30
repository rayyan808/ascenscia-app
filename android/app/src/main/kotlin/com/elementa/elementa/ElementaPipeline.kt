package com.elementa.elementa
import io.spokestack.spokestack.PipelineProfile
import io.spokestack.spokestack.SpeechPipeline
import io.spokestack.spokestack.SpeechPipeline.Builder
public class ElementaPipeline : PipelineProfile {

    override fun apply(builder: SpeechPipeline.Builder): SpeechPipeline.Builder {
        val stages = arrayListOf<String>()
        stages.add("io.spokestack.spokestack.webrtc.AutomaticGainControl")
        stages.add("io.spokestack.spokestack.webrtc.AcousticNoiseSuppressor")
        stages.add("io.spokestack.spokestack.webrtc.VoiceActivityDetector")
       // stages.add("io.spokestack.spokestack.wakeword.WakewordTrigger")
        stages.add("io.spokestack.spokestack.ActivationTimeout")
        stages.add("io.spokestack.spokestack.microsoft.AzureSpeechRecognizer")
        stages.add("com.elementa.elementa.NoteProcessor")
        return builder
                .setInputClass("io.spokestack.spokestack.android.MicrophoneInput")
                .setProperty("ans-policy", "aggressive")
                .setProperty("vad-mode", "very-aggressive")
                .setProperty("vad-fall-delay", 800)
                .setProperty("wake-threshold", 0.1)
                .setProperty("pre-emphasis", 0.97)
                .setProperty("wake-active-min", 2000)
                .setStageClasses(stages)
    }
}