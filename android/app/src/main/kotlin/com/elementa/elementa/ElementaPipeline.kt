package com.elementa.elementa
/*
import io.spokestack.spokestack.PipelineProfile
import io.spokestack.spokestack.SpeechPipeline
import io.spokestack.spokestack.profile.TFWakewordAzureASR

//@TODO: Implement Custom Pipeline, add all stages from the original and insert PostMicroPhone Buffer Interceptor
/* =============== CUSTOM PIPELINE PROFILE FOR ADDING CUSTOM STAGE NOTEBUFFERPROCESSOR*/
import io.spokestack.spokestack.PipelineProfile
import io.spokestack.spokestack.SpeechPipeline
import java.util.ArrayList
import java.util.List

public class ElementaPipeline : PipelineProfile {
    @Override
    public fun apply(io.spokestack.spokestack.SpeechPipeline.Builder! builder){
        List<String> stages = new ArrayList<>();
        stages.add("io.spokestack.spokestack.webrtc.AutomaticGainControl");
        stages.add("io.spokestack.spokestack.webrtc.AcousticNoiseSuppressor");
        stages.add("io.spokestack.spokestack.webrtc.VoiceActivityDetector");
        stages.add("io.spokestack.spokestack.wakeword.WakewordTrigger");
        stages.add("io.spokestack.spokestack.ActivationTimeout");
        stages.add("com.elementa.elementa.NoteProcessor")
        stages.add("io.spokestack.spokestack.microsoft.AzureSpeechRecognizer");

        return builder
                .setInputClass("io.spokestack.spokestack.android.MicrophoneInput")
                .setProperty("ans-policy", "aggressive")
                .setProperty("vad-mode", "very-aggressive")
                .setProperty("vad-fall-delay", 800)
                .setProperty("wake-threshold", 0.9)
                .setProperty("pre-emphasis", 0.97)
                .setProperty("wake-active-min", 2000)
                .setStageClasses(stages);
    }
}*/