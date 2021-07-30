package com.elementa.elementa
//import com.elementa.elementa.ElementaPipeline
//import com.elementa.elementa.NoteProcessor
//@TODO: Seperate elementaPipeline class
//@TODO: Seperate NoteProcessor class
import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.media.AudioFormat
import android.media.AudioRecord
import android.media.MediaRecorder
import android.os.Bundle
import android.util.Log
import androidx.annotation.NonNull
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import com.microsoft.cognitiveservices.speech.*
import com.microsoft.cognitiveservices.speech.audio.AudioConfig
import com.microsoft.cognitiveservices.speech.audio.AudioInputStream
import com.microsoft.cognitiveservices.speech.audio.PushAudioInputStream
import com.microsoft.cognitiveservices.speech.util.EventHandler
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.spokestack.spokestack.*
import io.spokestack.spokestack.SpeechConfig
import io.spokestack.spokestack.PipelineProfile
import io.spokestack.spokestack.SpeechPipeline
import io.spokestack.spokestack.nlu.NLUResult
import io.spokestack.spokestack.profile.PushToTalkAzureASR
import io.spokestack.spokestack.profile.TFWakewordAzureASR
import io.spokestack.spokestack.profile.VADTriggerAzureASR
import io.spokestack.spokestack.tts.*
import io.spokestack.spokestack.util.Callback
import io.spokestack.spokestack.util.EventTracer
import java.io.File
import java.io.FileOutputStream
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.util.*
import kotlin.math.log

private const val PREF_NAME = "AppPrefs"
private const val versionKey = "versionCode"
private const val ACTIVITY_CHANNEL = "elementa.api/spokestack"
private const val BUFFER_CHANNEL = "elementa.api/audioBuffer"
private const val nonexistent = -1
class MainActivity: FlutterActivity() {
    /**=========================================== MAIN ACTIVITIY COMPONENT ===================================================*/
    private val logTag = javaClass.simpleName
    private val audioPermission = 1337
    /*================= SPOKESTACK INSTANCES =======================*/
    private lateinit var spokestack: Spokestack
    private lateinit var noteRecorder: Spokestack
    private lateinit var nluManager : nlu
    /*================== FLUTTER API CHANNELS =====================*/
    public  lateinit var activityChannel : MethodChannel
    public lateinit var bufferChannel : MethodChannel
    /*================== SPOKESTACK HANDLERS =====================*/
    private val listener: SpokestackAdapter = SpokestackListener()
    private val noteListener : SpokestackAdapter = NoteRecorder()
    //public lateinit var ttsManager : TTSManager
    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        activityChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, ACTIVITY_CHANNEL);
        bufferChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, BUFFER_CHANNEL);
        activityChannel.setMethodCallHandler {
            // Note: this method is invoked on the main thread.
            call, result ->
            if (call.method == "iniSpokestack") {
                    spokestack = buildSpokestack();
                    noteRecorder = buildNoteRecorder();
                    nluManager = spokestack.getNlu();
                    //TTSManager = spokestack.getTts();
                    checkMicPermission();
                    if (checkMicPermission()) {
                        spokestack.start()
                    } else {
                        result.error("PERMISSION", "Permission wasn't granted", null);
                    }
                    result.success("spokestack_built")
            }
            else if(call.method == "startSpokestack"){
                spokestack.start();
                //@TODO: Connect to Flutter Note Recording finished function
            }
            else if(call.method == "closeSpokestack"){
                //@TODO: Connect to Flutter Note Recording started function
                spokestack?.close();
                noteRecorder?.close();
            }
            else if(call.method == "TTS"){
                var transcript = call.arguments;
                spokestack.stopPlayback();
                spokestack.synthesize(SynthesisRequest.Builder(transcript.toString()).withMode(SynthesisRequest.Mode.TEXT).build());
            }
            else if(call.method == "pauseSpokestack"){
                spokestack.pause();
            } else if(call.method == "resumeSpokestack"){
                var transcript = call.arguments;
                spokestack.resume();
                spokestack.synthesize(SynthesisRequest.Builder(transcript.toString()).withMode(SynthesisRequest.Mode.TEXT).build());
            }
            else {
                result.notImplemented()
            }
        }
        //You should now be able to run the app on Android.If using the Android Emulator, set the battery level in the Extended Controls panel accessible from the … button in the toolbar.
    }
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Spokestack setup
        spokestack = buildSpokestack()
       // audioLogger = SpeechSampler(spokestack.speechPipeline.config);
        noteRecorder = buildNoteRecorder()
        checkMicPermission()
       /*  if (checkMicPermission()) {
            spokestack.start()
        }*/
    }
    private fun checkForModels() {
        if (!modelsCached()) {
            decompressModels()
        } else {
            val currentVersionCode = 19424//BuildConfig.VERSION_CODE
            val prefs = getSharedPreferences(PREF_NAME, Context.MODE_PRIVATE)
            val savedVersionCode = prefs.getInt(versionKey, nonexistent)
            if (currentVersionCode != savedVersionCode) {
                decompressModels()

                // Update the shared preferences with the current version code
                prefs.edit().putInt(versionKey, currentVersionCode).apply()
            }
        }
    }
    private fun modelsCached(): Boolean {
        // We'll use the presence of one of the wakeword models as a proxy for everything being
        // decompressed since we do it all in the same step. You may wish to be more thorough.
        val filterName = "filter.tflite"
        val filterFile = File("$cacheDir/$filterName")
        return filterFile.exists()
    }

    private fun decompressModels() {
        listOf(
                "detect.tflite",
                "encode.tflite",
                "filter.tflite",
                "nlu.tflite",
                "nlu.json",
                "vocab.txt"
        ).forEach(::cacheAsset)
    }
    private fun cacheAsset(fileName: String) {
        val cachedFile = File("$cacheDir/$fileName")
        val inputStream = assets.open(fileName)
        val size = inputStream.available()
        val buffer = ByteArray(size)
        inputStream.read(buffer)
        inputStream.close()
        val fos = FileOutputStream(cachedFile)
        fos.write(buffer)
        fos.close()
    }
    private fun checkMicPermission(): Boolean {
        // On API levels >= 23, users can revoke permissions at any time, and API levels >= 26
        // require the RECORD_AUDIO permission to be requested at runtime, so we'll need
        // to verify it on launch
        val recordPerm = Manifest.permission.RECORD_AUDIO
        val granted = PackageManager.PERMISSION_GRANTED
        if (ContextCompat.checkSelfPermission(this, recordPerm) == granted) {
            return true
        }
        ActivityCompat.requestPermissions(this, arrayOf(recordPerm), audioPermission)
        return false
    }

    override fun onRequestPermissionsResult(
            requestCode: Int,
            permissions: Array<out String>,
            grantResults: IntArray
    ) {
        val granted = PackageManager.PERMISSION_GRANTED
        // respond to the permission request's asynchronous result
        when (requestCode) {
            audioPermission -> {
                if (grantResults.isNotEmpty() && grantResults[0] == granted) {
                    // if you request permissions when, e.g., a microphone button is tapped, you
                    // may wish to call `activate()` here instead of `start()`
                    spokestack.start()
                } else {
                    Log.w(logTag, "ELEMENTA: Record permission not granted; voice control disabled!")
                }
                return
            }
            else -> {
                // do nothing
            }
        }
    }
    /* Passes string value directly to the Flutter notfiyClient function */
    public fun notifyClient(message: String) {
        activityChannel.invokeMethod("notifyClient", message);
    }
    private fun buildSpokestack(): Spokestack {
        checkForModels()
        return Spokestack.Builder()
                .withPipelineProfile(ElementaPipeline::class.qualifiedName)
             //   .withPipelineProfile(TFWakewordAzureASR::class.qualifiedName)
           // .setProperty("trace-level", 0)
                .setProperty("azure-api-key", "8a490f415de745bd86b0ba8edb8b1e6e")
                .setProperty("azure-region", "westeurope")
                .setProperty("locale", "en-US")
                .setProperty("wake-detect-path", "$cacheDir/detect.tflite")
                .setProperty("wake-encode-path", "$cacheDir/encode.tflite")
                .setProperty("wake-filter-path", "$cacheDir/filter.tflite")
                .setProperty("nlu-model-path", "$cacheDir/nlu.tflite")
                .setProperty("nlu-metadata-path", "$cacheDir/nlu.json")
                .setProperty("wordpiece-vocab-path", "$cacheDir/vocab.txt")
                .setProperty("spokestack-id", "c1fd452b-ab0c-4054-9799-c8346a585747")
                .setProperty("spokestack-secret", "5EF470011DD0461B55E73525A0299648B16E65649C7FA20CF433B0E0CDF7AF89")
                //.setProperty("trace-level", "0")
                .setProperty("wake-threshold", "0.1f")
                // `applicationContext` is available inside all `Activity`s
                .withAndroidContext(applicationContext)
                // see the next section; `listener` here inherits from `SpokestackAdapter`
                .addListener(listener)
                .withoutAutoClassification()
                .build()
    }
    inner class SpokestackListener : SpokestackAdapter() {
       // lateinit var audioLogger : SpeechSampler;
        private var makingNote = false;
        override fun speechEvent(event: SpeechContext.Event, context: SpeechContext) {
            super.speechEvent(event, context);
            when (event) {
                SpeechContext.Event.ACTIVATE -> {
                    Log.i(logTag, "ASR activated");
                    this@MainActivity.runOnUiThread(java.lang.Runnable {
                        activityChannel.invokeMethod("notifyClient", "ASR activated!");
                    })
                }
                SpeechContext.Event.DEACTIVATE -> {
                    Log.i(logTag, "ASR deactivated");
                    this@MainActivity.runOnUiThread(java.lang.Runnable {
                        activityChannel.invokeMethod("notifyClient", "ASR deactivated");
                    })
                }
                /* This event is thrown by the Azure SDK NOTE FROM DOCS:  Unfortunately, the Azure Speech SDK currently doesn't return confidence values alongside transcripts, so confidence is always set to 1.0.*/
                SpeechContext.Event.RECOGNIZE -> {
                    //We have text spoken until timeout
                    this@MainActivity.runOnUiThread(java.lang.Runnable {
                        activityChannel.invokeMethod("notifyClient", "Speech Recognized!");
                    })
                    Log.i(logTag, "ASR result: ${context.transcript}");
                    if(makingNote){
                            //We were making a note, save this text in Flutter & Convert buffer to Wav
                            Log.i(logTag, "Sending Note Text & Buffer to Flutter");
                            bufferChannel.invokeMethod("getNoteAudio",context.buffer);
                            bufferChannel.invokeMethod("getNoteText", context.transcript.toString());
                    } else {
                        //We weren't making a note, send this text to our NLU for intent recognizition
                        Log.i(logTag, "Sending to NLU");
                        nluManager.classify(context.utterance);
                    }
                }
                SpeechContext.Event.TIMEOUT -> {
                    Log.i(logTag, "ASR Timeout Callback");
                    Log.i(logTag, "ASR result: ${context.transcript}");

                    this@MainActivity.runOnUiThread(java.lang.Runnable {
                        activityChannel.invokeMethod("notifyClient", "ASR Timeout");
                    })
                }

                SpeechContext.Event.ERROR -> Log.i(logTag, "ASR Error: ${context.error}")
                //SpeechContext.Event.TRACE -> Log.i(logTag,"TRACE: ${context.message}")
                //SpeechContext.Event.PARTIAL_RECOGNIZE -> Log.i(logTag,"partial ASR result: ${context.transcript}")
            }
        }



        /* The Intents have been generated */
        override fun call(result: NLUResult) {
            runOnUiThread {
                Log.i(logTag, "NLU classification: ${result.intent}")
                Log.i(logTag, "\tintent: ${result.intent} (confidence: ${result.confidence})")
                Log.i(logTag, "\tslots:")
                result.slots.forEach { slot ->
                    Log.i(logTag, "\t\t${slot.key}: ${slot.value.value}")
                    Log.i(logTag, "\tutterance: ${result.utterance} ")
                }
                if (result.intent == "makeANote") {
                    makingNote = true;
                    Log.i(logTag,"[INTENT] Record a Note")
                    this@MainActivity.runOnUiThread(java.lang.Runnable {
                        activityChannel.invokeMethod("makeANote", null);
                    })

                } else if (result.intent == "invokeProtocol") {
                    Log.i(logTag, "[DEBUG] Invoking Protocol through activityChannel:" + result.slots["invoke"]?.getValue());
                    this@MainActivity.runOnUiThread(java.lang.Runnable {
                        activityChannel.invokeMethod("invokeProtocol",result.slots["invoke"]?.getValue());
                    })
                } else if(result.intent == "makeAStepNote"){
                    //@TODO: Connect Step Note to API
                } else if(result.intent == "steps"){
                    //@TODO: Connect steps, add navigation slot handling
                    this@MainActivity.runOnUiThread(java.lang.Runnable {
                        activityChannel.invokeMethod("steps",result.slots["navigations"]?.getValue());
                    })
                } else if(result.intent == "jump"){
                    //@TODO: Implement jump infrastructure, add StepNr slot handling
                    this@MainActivity.runOnUiThread(java.lang.Runnable {
                        activityChannel.invokeMethod("jump",result.slots["StepNr"]?.getValue());
                    })
                }
            }
            //respond(result.utterance) //Speak the Utterance
        }

        /* A function to synthesize the transcribed text and speak it back to the user.
        * Default TTS: Response is automatically playedback after audio is synthesized
        private fun respond(utterance: String) {
            val request = SynthesisRequest.Builder("You just said $utterance").build()
            spokestack.synthesize(request)
        }*/
    }
    inner class NoteRecorder : SpokestackAdapter(){
        override fun speechEvent(event: SpeechContext.Event, context: SpeechContext) {
            super.speechEvent(event, context);
            /* User finished speaking, note can be saved. */
            when(event){
                SpeechContext.Event.ACTIVATE -> {
                    Log.i(logTag, "[NOTE RECORDER] Note Recorder activated. ");
                    this@MainActivity.runOnUiThread(java.lang.Runnable {
                        activityChannel.invokeMethod("notifyClient", "Recording note");
                    }) }
                SpeechContext.Event.DEACTIVATE -> {
                    Log.i(logTag, "[NOTE RECORDER] Note Recorder deactivated.");
                    this@MainActivity.runOnUiThread(java.lang.Runnable {
                        activityChannel.invokeMethod("notifyClient", "Recording note");
                    }) }
                SpeechContext.Event.RECOGNIZE -> {
                    this@MainActivity.runOnUiThread(java.lang.Runnable {
                        activityChannel.invokeMethod("notifyClient", "Note Recognized!");
                    })
                    Log.i(logTag, "[NOTE RECORDER] result: ${context.transcript}");
                }
                SpeechContext.Event.TIMEOUT -> {
                    Log.i(logTag,"[NOTE RECORDER] Timeout reached. Recorded: " + context.transcript);
                    this@MainActivity.runOnUiThread(java.lang.Runnable {
                        activityChannel.invokeMethod("notifyClient", "Note Timeout.");
                    })
                    Log.i(logTag, "[NOTE RECORDER] Transferring Data & Metadata to Buffer Channel")
                    bufferChannel.invokeMethod("getNoteText", context.transcript);
                    bufferChannel.invokeMethod("getNoteAudio", context.buffer);

                    Log.i(logTag, "[NOTE RECORDER] Stopping process. ")
                    noteRecorder.stop();

                    Log.i(logTag, "[SPOKESTACK] Starting process. ")
                    spokestack.start();
                    this@MainActivity.runOnUiThread(java.lang.Runnable {
                        activityChannel.invokeMethod("notifyClient", "Data sent to Flutter");
                    });
                }

                SpeechContext.Event.ERROR -> {
                    Log.i(logTag, "Note Recorder Error: " + context.error);
                    this@MainActivity.runOnUiThread(java.lang.Runnable {
                        activityChannel.invokeMethod("notifyClient", "ERROR");
                    })
                }
            }
        }
    }
    inner class ElementaPipeline : PipelineProfile {
        @Override
        public fun apply(builder : SpeechPipeline.Builder){
            val stages = arrayListOf<String>();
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
    }
    /*====================================================== CUSTOM PRE-ASR PROCESSING =======================================*/
    inner class PreASRMicrophoneInput(config: SpeechConfig) : SpeechInput {
        private var recorder: AudioRecord? = null
        private val sampleRate: Int
        private val bufferSize: Int
        private var recording = false

        /**
         * @return the current `AudioRecord` instance. Used for testing.
         */
        fun getRecorder(): AudioRecord? {
            return recorder
        }

        /**
         * Releases the resources associated with the microphone.
         */
        override fun close() {
            if (recorder != null) {
                recorder!!.release()
                recorder = null
            }
        }

        /**
         * Reads a frame from the microphone if the pipeline is inactive. When the
         * pipeline is activated, the microphone resource is released, and the
         * speech context is flagged as being externally managed. The ASR component
         * is expected to deactivate the pipeline to signal that Spokestack can
         * recapture the microphone.
         *
         * @param context the current speech context
         * @param frame   the frame buffer to fill
         */
        override fun read(context: SpeechContext, frame: ByteBuffer) {
            if (context.isActive) {
                /* If we were recording, stop recording so the active component can have access*/
                stopRecording(context)
            } else {
                if (!recording) {
                    startRecording(context)
                }
                //Store the recording into the recorder buffer
                val ghostVariable: Int? = recorder?.read(frame, frame.capacity());
            }
        }
        /* Send the recorded buffer back to Flutter */
        private fun stopRecording(context: SpeechContext) {
            if (recorder != null) {
                context.buffer
                recorder!!.release()
                recorder = null
            }
            recording = false
        }

        private fun startRecording(context: SpeechContext) {
            recorder = AudioRecord(
                    MediaRecorder.AudioSource.VOICE_RECOGNITION,
                    sampleRate,
                    AudioFormat.CHANNEL_IN_MONO,
                    AudioFormat.ENCODING_PCM_16BIT,
                    bufferSize
            )
            recorder!!.startRecording()
            recording = true
        }

        /**
         * initializes a new microphone instance and opens the audio recorder.
         *
         * @param config speech pipeline configuration
         */
        init {
            sampleRate = config.getInteger("sample-rate")
            bufferSize = AudioRecord.getMinBufferSize(
                    sampleRate,
                    AudioFormat.CHANNEL_IN_MONO,
                    AudioFormat.ENCODING_PCM_16BIT
            )
        }
    }


    /*============================================= PIPELINE EVENT HANDLER ================================================*/
    /*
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

    inner class AzureSpeechRecognizer(speechConfig: SpeechConfig) : SpeechProcessor {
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
                val config = com.microsoft.cognitiveservices.speech.SpeechConfig
                        .fromSubscription(apiKey, region)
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
            inner internal class RecognitionListener(private val speechContext: SpeechContext) : EventHandler<SpeechRecognitionEventArgs> {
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
            inner internal class CancellationListener(private val speechContext: SpeechContext) : EventHandler<SpeechRecognitionCanceledEventArgs> {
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
*/
    }