package com.elementa.elementa

import com.microsoft.cognitiveservices.speech.*;
import com.microsoft.cognitiveservices.speech.audio.AudioConfig;
import java.util.concurrent.ExecutionException;
import java.util.concurrent.Future;
import io.spokestack.spokestack.SpeechConfig
import io.spokestack.spokestack.SpeechContext
import io.spokestack.spokestack.SpeechProcessor
import java.nio.ByteBuffer
import java.nio.ByteOrder

public class AzureConvertor() {
    private var msConfig: com.microsoft.cognitiveservices.speech.SpeechConfig? = null
    private var recognizer: SpeechRecognizer? = null
    private var audioConfig: AudioConfig? = null
    private var active = false
    private var locale: String? = null

    fun AzureConvertor() {
        msConfig = createMsConfig(apiKey, region)
    }
    //Asynchronous function
    @Throws(InterruptedException::class, ExecutionException::class)
    public suspend fun fromFile(audioPath: String?): String {
        val config: com.microsoft.cognitiveservices.speech.SpeechConfig = com.microsoft.cognitiveservices.speech.SpeechConfig
                .fromSubscription("8a490f415de745bd86b0ba8edb8b1e6e", "westeurope");
        config.setSpeechRecognitionLanguage("en-US");
        if(audioPath != null) {
            val audioConfig: AudioConfig = AudioConfig.fromWavFileInput(audioPath)
            val recognizer = SpeechRecognizer(config, audioConfig)
            val task: Future<SpeechRecognitionResult> = recognizer.recognizeOnceAsync()
            val result: SpeechRecognitionResult = task.get()
            System.out.println("AZURE RECOGNIZED: " + result.getText())
            return result.getText();
        } else {
            return "something null was provided to fromFile";
        }
    }
}