package com.elementa.elementa


/**package com.elementa.elementa*/

import com.microsoft.cognitiveservices.speech.*
import com.microsoft.cognitiveservices.speech.SpeechConfig.fromSubscription
import com.microsoft.cognitiveservices.speech.audio.AudioConfig
import com.microsoft.cognitiveservices.speech.audio.AudioInputStream
import com.microsoft.cognitiveservices.speech.audio.PushAudioInputStream
import com.microsoft.cognitiveservices.speech.util.EventHandler
import io.spokestack.spokestack.SpeechConfig
import io.spokestack.spokestack.SpeechContext
import io.spokestack.spokestack.SpeechProcessor
import java.nio.ByteBuffer
import java.nio.ByteOrder


/* microsoft azure speech service recognizer
*
*
*
* This component implements the speech processor interface using the Azure
* Speech Service for speech recognition.
*
*
*
*
* When the speech context is triggered, the recognizer begins streaming
* buffered frames to the API for recognition. Once the speech context becomes
* inactive, the recognizer raises a RECOGNIZE event along with the audio
* transcript. Unfortunately, the Azure Speech SDK currently doesn't return
* confidence values alongside transcripts, so confidence is always set to 1.0.
*
*
*
*
* Use of the Azure Speech Service implies acceptance of Microsoft's license
* terms, which can be found
* [
* here](https://csspeechstorage.blob.core.windows.net/drop/license201809.html).
*
*
*
*
* This pipeline component requires the following configuration properties:
*
*
*  *
* **sample-rate** (integer): audio sampling rate, in Hz
*
*  *
* **frame-width** (integer): speech frame width, in ms
*
*  *
* **locale** (string): language code for speech recognition
*
*  *
* **azure-api-key** (string): API key for the Azure Speech
* service
*
*  *
* **azure-region** (string): Azure Speech service region
*
*
*/



/**
 * microsoft azure speech service recognizer
 *
 *
 *
 * This component implements the speech processor interface using the Azure
 * Speech Service for speech recognition.
 *
 *
 *
 *
 * When the speech context is triggered, the recognizer begins streaming
 * buffered frames to the API for recognition. Once the speech context becomes
 * inactive, the recognizer raises a RECOGNIZE event along with the audio
 * transcript. Unfortunately, the Azure Speech SDK currently doesn't return
 * confidence values alongside transcripts, so confidence is always set to 1.0.
 *
 *
 *
 *
 * Use of the Azure Speech Service implies acceptance of Microsoft's license
 * terms, which can be found
 * [
 * here](https://csspeechstorage.blob.core.windows.net/drop/license201809.html).
 *
 *
 *
 *
 * This pipeline component requires the following configuration properties:
 *
 *
 *  *
 * **sample-rate** (integer): audio sampling rate, in Hz
 *
 *  *
 * **frame-width** (integer): speech frame width, in ms
 *
 *  *
 * **locale** (string): language code for speech recognition
 *
 *  *
 * **azure-api-key** (string): API key for the Azure Speech
 * service
 *
 *  *
 * **azure-region** (string): Azure Speech service region
 *
 *
 */
class AzureSpeechRecognizer(speechConfig: SpeechConfig) : SpeechProcessor {
    private val msConfig: com.microsoft.cognitiveservices.speech.SpeechConfig
    private var recognizer: SpeechRecognizer? = null
    private var audioStream: PushAudioInputStream? = null
    private var audioConfig: AudioConfig? = null
    private var active = false

    // Azure speech requires little-endian (wav-format) data, so we buffer
    // audio frames internally to avoid mutating data coming from the speech
    // context
    private val buffer: ByteBuffer
    fun createMsConfig(
            apiKey: String?, region: String?): com.microsoft.cognitiveservices.speech.SpeechConfig {
        val config = fromSubscription(apiKey, region)
        config.setProfanity(ProfanityOption.Raw)
        return config
    }

    override fun reset() {
        close()
    }

    /**
     * releases the resources associated with the recognizer.
     */
    override fun close() {
        if (audioStream != null) {
            audioStream!!.close()
            audioStream = null
        }
        if (recognizer != null) {
            recognizer!!.close()
            recognizer = null
        }
    }

    /**
     * processes a frame of audio.
     *
     * @param speechContext the current speech context
     * @param frame         the audio frame to detect
     *
     * @throws Exception if there is an error performing active recognition.
     */
    @Throws(Exception::class)
    override fun process(speechContext: SpeechContext, frame: ByteBuffer) {
        if (speechContext.isActive && !active) {
            begin(speechContext)
        } else if (!speechContext.isActive && active) {
            commit()
        } else if (speechContext.isActive) {
            bufferFrame(frame)
        }
    }

    fun begin(speechContext: SpeechContext) {
        audioStream = AudioInputStream.createPushStream()
        audioConfig = AudioConfig.fromStreamInput(audioStream)
        recognizer = createRecognizer(speechContext)
        recognizer!!.startContinuousRecognitionAsync()
        active = true

        // send any existing frames into the stream
        for (frame in speechContext.buffer) {
            bufferFrame(frame)
        }
    }

    fun createRecognizer(context: SpeechContext): SpeechRecognizer {
        // factored into a separate method for testing
        val rec = SpeechRecognizer(msConfig, audioConfig)
        listen(rec, context)
        return rec
    }

    private fun listen(rec: SpeechRecognizer, context: SpeechContext) {
        val recognitionListener = RecognitionListener(context)
        rec.recognized.addEventListener(recognitionListener)
        val cancellationListener = CancellationListener(context)
        rec.canceled.addEventListener(cancellationListener)
    }

    fun bufferFrame(frame: ByteBuffer?) {
        if (frame != null) {
            if (buffer.remaining() < frame.capacity()) {
                flush()
            }
            frame.rewind()
            buffer.put(frame)
        }
    }

    @Throws(Exception::class)
    fun commit() {
        // send the end of audio
        flush()
        audioStream!!.close()
        recognizer!!.stopContinuousRecognitionAsync().get()
        recognizer!!.close()
        audioConfig!!.close()
        active = false
    }

    private fun flush() {
        if (buffer.hasArray()) {
            buffer.flip()
            audioStream!!.write(buffer.array())
            buffer.clear()
        }
    }

    /**
     * Listener for Speech SDK recognition events.
     */
    internal class RecognitionListener(private val speechContext: SpeechContext) : EventHandler<SpeechRecognitionEventArgs> {
        override fun onEvent(
                sender: Any,
                recognitionArgs: SpeechRecognitionEventArgs) {
            val reason = recognitionArgs.result.reason
            val transcript = recognitionArgs.result.text
            val isFinal = reason == ResultReason.RecognizedSpeech
            if (transcript != "") {
                if (isFinal) {
                    dispatchResult(transcript, SpeechContext.Event.RECOGNIZE)
                } else if (reason == ResultReason.RecognizingSpeech) {
                    dispatchResult(transcript,
                            SpeechContext.Event.PARTIAL_RECOGNIZE)
                }
            } else if (isFinal) {
                speechContext.dispatch(SpeechContext.Event.TIMEOUT)
            }
        }

        private fun dispatchResult(transcript: String,
                                   event: SpeechContext.Event) {
            speechContext.transcript = transcript
            speechContext.confidence = 1.0
            speechContext.dispatch(event)
        }
    }

    /**
     * Listener for Speech SDK cancellation events.
     */
    internal class CancellationListener(private val speechContext: SpeechContext) : EventHandler<SpeechRecognitionCanceledEventArgs> {
        override fun onEvent(
                sender: Any,
                cancellationArgs: SpeechRecognitionCanceledEventArgs) {
            if (cancellationArgs.reason
                    == CancellationReason.Error) {
                val message = String.format(
                        "%s (error code %s)",
                        cancellationArgs.errorDetails,
                        cancellationArgs.errorCode.name)
                speechContext.error = Exception(message)
                speechContext.dispatch(SpeechContext.Event.ERROR)
            }
        }
    }

    /**
     * initializes a new recognizer instance.
     *
     * @param speechConfig Spokestack speech configuration
     */
    init {
        val apiKey = speechConfig.getString("azure-api-key")
        val region = speechConfig.getString("azure-region")
        val sampleRate = speechConfig.getInteger("sample-rate")
        require(sampleRate == 16000) {
            ("Azure only supports a 16kHz sample rate; found: "
                    + sampleRate)
        }
        buffer = ByteBuffer.allocateDirect(4096)
                .order(ByteOrder.LITTLE_ENDIAN)
        msConfig = createMsConfig(apiKey, region)
    }
}