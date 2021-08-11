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

public class AzureConvertor(speechConfig: SpeechConfig)  {
    private var msConfig: com.microsoft.cognitiveservices.speech.SpeechConfig? = null
    private var recognizer: SpeechRecognizer? = null
    private var audioConfig: AudioConfig? = null
    private var active = false
    private var locale: String? = null

    fun AzureConvertor(speechConfig: SpeechConfig) {
        val apiKey: String = speechConfig.getString("azure-api-key")
        val region: String = speechConfig.getString("azure-region")
        val sampleRate: Int = speechConfig.getInteger("sample-rate")
        if (speechConfig.containsKey("locale")) {
            locale = speechConfig.getString("locale")
        }
        if (sampleRate != 16000) {
            throw IllegalArgumentException("Azure only supports a 16kHz sample rate; found: "
                    + sampleRate)
        }
        msConfig = createMsConfig(apiKey, region)
    }
    //Asynchronous function
    @Throws(InterruptedException::class, ExecutionException::class)
    public suspend fun fromFile(audioPath: String?): String {
        if(audioPath != null) {
            val audioConfig: AudioConfig = AudioConfig.fromWavFileInput(audioPath)
            val recognizer = SpeechRecognizer(msConfig, audioConfig)
            val task: Future<SpeechRecognitionResult> = recognizer.recognizeOnceAsync()
            val result: SpeechRecognitionResult = task.get()
            System.out.println("AZURE RECOGNIZED: " + result.getText())
            return result.getText();
        } else {
            return "something null was provided to fromFile";
        }
    }
    fun createMsConfig(
            apiKey: String?, region: String?): com.microsoft.cognitiveservices.speech.SpeechConfig? {
        val config: com.microsoft.cognitiveservices.speech.SpeechConfig = com.microsoft.cognitiveservices.speech.SpeechConfig
                .fromSubscription(apiKey, region)
        config.setProfanity(ProfanityOption.Raw)
        if (locale != null) {
            config.setSpeechRecognitionLanguage(locale)
        }
        return config
    }
}