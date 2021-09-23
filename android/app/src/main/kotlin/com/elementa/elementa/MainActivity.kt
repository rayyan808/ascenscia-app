package com.elementa.elementa
import com.elementa.elementa.AzureConvertor
import com.elementa.elementa.ElementaPipeline
import com.elementa.elementa.RecordWaveTask
import com.elementa.elementa.ExoPlayerHandler
//@TODO: Seperate elementaPipeline class
//@TODO: Seperate NoteProcessor class/
import kotlinx.coroutines.*
import io.flutter.plugin.common.BasicMessageChannel
import io.flutter.plugin.common.BinaryCodec
import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.media.ToneGenerator
import android.media.AudioFormat
import android.media.AudioRecord
import android.media.AudioManager
import android.media.MediaRecorder
import android.os.Bundle
import android.util.Log
import androidx.annotation.NonNull
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import androidx.lifecycle.*;
import androidx.lifecycle.Observer;
import com.microsoft.cognitiveservices.speech.*
import com.microsoft.cognitiveservices.speech.audio.AudioConfig
import com.microsoft.cognitiveservices.speech.audio.AudioInputStream
import com.microsoft.cognitiveservices.speech.audio.PushAudioInputStream
import com.microsoft.cognitiveservices.speech.util.EventHandler
import com.microsoft.cognitiveservices.speech.AudioDataStream;
import com.microsoft.cognitiveservices.speech.SpeechConfig as azureSpeechConfig;
import com.microsoft.cognitiveservices.speech.SpeechSynthesizer;
import com.microsoft.cognitiveservices.speech.SpeechSynthesisOutputFormat;
import com.microsoft.cognitiveservices.speech.SpeechSynthesisResult;
import com.microsoft.cognitiveservices.speech.audio.AudioConfig as azureAudioConfig;
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.spokestack.spokestack.*
import io.spokestack.spokestack.SpeechConfig
import io.spokestack.spokestack.PipelineProfile
import io.spokestack.spokestack.SpeechPipeline
import io.spokestack.spokestack.nlu.NLUResult
import io.spokestack.spokestack.nlu.NLUManager
import io.spokestack.spokestack.SpeechProcessor
import io.spokestack.spokestack.SpeechContext
import io.spokestack.spokestack.profile.PushToTalkAzureASR
import io.spokestack.spokestack.profile.TFWakewordAzureASR
import io.spokestack.spokestack.profile.VADTriggerAzureASR
import io.spokestack.spokestack.tts.*
import io.spokestack.spokestack.util.Callback
import io.spokestack.spokestack.util.EventTracer
import java.io.File
import java.io.FileOutputStream
import java.nio.ByteBuffer
import java.nio.Buffer;
import java.nio.ByteOrder
import java.util.*
import kotlin.math.log




private const val PREF_NAME = "AppPrefs"
private const val versionKey = "versionCode"
private const val ACTIVITY_CHANNEL = "elementa.api/spokestack"
private const val EXOPLAYER_CHANNEL = "elementa.api/exoplayer"
private const val BUFFER_CHANNEL = "elementa.api/audioBuffer"
private const val nonexistent = -1

public object noteState {
    //Boolean Triggers for communicating changes from MainActivity to external
    var makingNote = false;
    var justTriggered = false;
    var startRecording = false;
    var stopRecording = false;
    //LiveData for communicating changes from external to MainActivity
    var audioPath : MutableLiveData<String?> = MutableLiveData<String?>();
    var buffer : MutableLiveData<ByteBuffer?> = MutableLiveData<ByteBuffer?>();
    var bufferSize = 8092;
}
class MainActivity: FlutterActivity() {
    /**=========================================== MAIN ACTIVITIY COMPONENT ===================================================*/
    private val logTag = javaClass.simpleName
    private val audioPermission = 1337

    /*================= SPOKESTACK INSTANCES =======================*/
    private lateinit var spokestack: Spokestack
    private lateinit var nluManager: NLUManager

    /*================== FLUTTER API CHANNELS =====================*/
    public lateinit var activityChannel: MethodChannel
    public lateinit var exoPlayerChannel: MethodChannel
    public lateinit var bufferChannel: BasicMessageChannel<ByteBuffer>

    /*================== SPOKESTACK HANDLERS =====================*/
    private val listener: SpokestackAdapter = SpokestackListener()
    /*================== AZURE HANDLERS     ======================*/
    private var msConfig: com.microsoft.cognitiveservices.speech.SpeechConfig? = null
    private var audioConfig: azureAudioConfig? = null
    private var synthesizer: com.microsoft.cognitiveservices.speech.SpeechSynthesizer? = null
    private var speechConfig: azureSpeechConfig? = null
    /*================== ELEMENTA           ======================*/
    private lateinit var wavConvertor : RecordWaveTask
    private lateinit var azureConvertor : AzureConvertor
    /*=================== GOOGLE           =======================*/
    private lateinit var exoPlayerHandler: ExoPlayerHandler;
    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        /*================= INITIALIZATION ===============*/
        wavConvertor = RecordWaveTask(this);
        exoPlayerHandler = ExoPlayerHandler(this);
        activityChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, ACTIVITY_CHANNEL);
        exoPlayerChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, EXOPLAYER_CHANNEL);
        bufferChannel = BasicMessageChannel(flutterEngine.dartExecutor.binaryMessenger, BUFFER_CHANNEL, BinaryCodec.INSTANCE)
        /*=============== API CHANNELS ===================*/
        activityChannel.setMethodCallHandler {
            // Note: this method is invoked on the main thread.
            call, result ->
            if (call.method == "iniSpokestack") {
                Log.i(logTag, "[MAIN ACTIVITY] Start Spokestack called. ")
                spokestack = buildSpokestack();
                nluManager = spokestack.getNlu();
                azureConvertor = AzureConvertor();
                checkMicPermission();
                checkStoragePermission();
                if (checkMicPermission() && checkStoragePermission()) {
                    spokestack.start()
                } else {
                    result.error("PERMISSION", "Permission wasn't granted", null);
                }
                result.success("spokestack_built")
                spokestack.start();
            } else if (call.method == "startSpokestack") {
                Log.i(logTag, "[MAIN ACTIVITY] Start Spokestack called. ")
                spokestack.start();
            } else if (call.method == "closeSpokestack") {
                Log.i(logTag, "[MAIN ACTIVITY] Close Spokestack called. ")
                spokestack?.close();
            } else if(call.method == "shutdownSpokestack") {
                Log.i(logTag, "[MAIN ACTIVITY] Shutdown Spokestack called.")
                spokestack?.close();
            }
            else if (call.method == "TTS") {
                var transcript = call.arguments;
                Log.i(logTag,"[MAIN ACTIVITY] TTS Called on: ");
                Log.i(logTag,"[MAIN ACTIVITY] TTS Called on: " + transcript.toString());
                speakTTS(transcript.toString());
            } else if (call.method == "pauseSpokestack") {
                Log.i(logTag, "[MAIN ACTIVITY] Pause Spokestack called. ")
                spokestack.pause();
            } else if (call.method == "resumeSpokestack") {
                var transcript = call.arguments;
                Log.i(logTag, "[MAIN ACTIVITY] Resume Spokestack called. ")
                spokestack.resume();
                //spokestack.synthesize(SynthesisRequest.Builder(transcript.toString()).withMode(SynthesisRequest.Mode.TEXT).build());
            } else {
                result.notImplemented()
            }
        }
        exoPlayerChannel.setMethodCallHandler {
            call, result ->
            if(call.method == "playNote"){
                var uri = call.arguments;
                //@TODO: Create a Map<String, MediaItem> and load all initially
                exoPlayerHandler.playFile(call.arguments as String);

            }
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        /*============ MAIN INITILIAZATION ===============*/
        speechConfig = azureSpeechConfig.fromSubscription(
                "8a490f415de745bd86b0ba8edb8b1e6e",
                "westeurope"
        )
        noteState.buffer.setValue(ByteBuffer.allocateDirect(8092));
        synthesizer = SpeechSynthesizer(speechConfig)
        checkMicPermission()
        /*============== COMMUNICATION OBSERVERS ================*/
        noteState.audioPath.observe(this, Observer { newValue ->
            notifyClient("Processing..");
            var transcript : String = "no transcript recieved";
            runBlocking {
                //We want the main thread to halt until we can obtain the audio from Azure
                val job = launch {
                    Log.i(logTag, "[NOTE OBSERVER] Audio file generated at: " + newValue +
                            "\n Getting Transcript from Azure");
                    transcript = azureConvertor.fromFile(newValue)

                };
                job.join(); //Join the thread with main
                this@MainActivity.runOnUiThread(java.lang.Runnable {
                    activityChannel.invokeMethod("getNoteAudioPath", newValue);
                    activityChannel.invokeMethod("getNoteText", transcript);
                    activityChannel.invokeMethod("finishNote", null, object : MethodChannel.Result {

                        override fun success(o: Any?) {
                            if(o is String){
                                activityChannel.invokeMethod("getConf", azureConvertor.conf);
                                speakTTS(o);
                            } else {
                                Log.i(logTag,"[Channel Callback] Return value wasn't a string. ");
                            }
                        }


                        override fun error(s: String, s1: String?, o2: Any?) {
                            Log.i(logTag,"[Channel Callback ERROR] " + s);
                        }
                        override fun notImplemented() {
                            Log.i(logTag,"[Channel Callback] Function isn't implemented");
                        }
                    });

                });
            }
        })

    }
    public fun speakTTS(s : String){
        runBlocking {
            spokestack.deactivate();
            spokestack.close();
            Log.i(logTag,"[${Thread.currentThread().name}] Flushing spokestack resources");
            val job = launch {
                Log.i(logTag,"[${Thread.currentThread().name}] Performing Synthesis ");
                synthesizer?.SpeakText(s);
            };
            job.join();
            Log.i(logTag,"[${Thread.currentThread().name}] Obtaining spokestack resources");
            spokestack.start();
        }
    }
    private fun buildSpokestack(): Spokestack {
        checkForModels()
        return Spokestack.Builder()
                /*============= Wakeword ==============*/
                .setProperty("wake-detect-path", "$cacheDir/detect.tflite")
                .setProperty("wake-encode-path", "$cacheDir/encode.tflite")
                .setProperty("wake-filter-path", "$cacheDir/filter.tflite")
                /*============= NLU     ================*/
                .setProperty("nlu-model-path", "$cacheDir/nlu.tflite")
                .setProperty("nlu-metadata-path", "$cacheDir/nlu.json")
                .setProperty("wordpiece-vocab-path", "$cacheDir/vocab.txt")
                /*============= SPOKESTACK =============*/
                .setProperty("spokestack-id", "c1fd452b-ab0c-4054-9799-c8346a585747")
                .setProperty("spokestack-secret", "5EF470011DD0461B55E73525A0299648B16E65649C7FA20CF433B0E0CDF7AF89")
                .setProperty("trace-level", "0")
                .setProperty("sample-log-path", this.getExternalFilesDir(null)?.getAbsolutePath())
                .withAndroidContext(applicationContext)
                .addListener(listener)
                .withoutAutoClassification()
                /*============ AZURE SPEECH ===============*/
                .setProperty("azure-api-key", "8a490f415de745bd86b0ba8edb8b1e6e")
                .setProperty("azure-region", "westeurope")
                .setProperty("locale", "en-US")
                .setProperty("ans-policy", "aggressive")
                .setProperty("vad-mode", "aggressive")
                .setProperty("vad-fall-delay", 800)
                .setProperty("wake-threshold", 0.9)
                .setProperty("pre-emphasis", 0.97)
                .setProperty("wake-active-min", 2000)
                .withoutTts()
                /*============ CUSTOM PIPELINE REF =============*/
                .withPipelineProfile(ElementaPipeline::class.qualifiedName)
                .build()
    }

    inner class SpokestackListener : SpokestackAdapter() {
        // lateinit var audioLogger : SpeechSampler;
        var noteIterations = 0;
        /* 0 = Note ASR hasnt started yet,
        * 1 = Note ASR is done
        * 2 = Note has been SAVED (Assigned after buffer send)
        */
        val toneGen1 = ToneGenerator(AudioManager.STREAM_MUSIC, 100);
        var activated = false;
        override fun speechEvent(event: SpeechContext.Event, context: SpeechContext) {
            super.speechEvent(event, context);

            when (event) {
                SpeechContext.Event.ACTIVATE -> {
                    if(noteState.makingNote && noteIterations == 0){
                        // put in a wav file with "what is your note"
                        playEarcon();
                        notifyUser("Note ASR Active", "Recording Note");
                        noteIterations = 1;
                    } else if(noteState.makingNote && noteIterations == 1){
                        spokestack.pause();
                        notifyUser("Spokestack paused till Note Recording finishes", null);
                    } else {
                        synthesizer?.SpeakText("How can I help?");
                        playEarcon();
                        notifyUser("ASR Activated", null);
                    }
                }
                SpeechContext.Event.DEACTIVATE -> {
                    if(noteState.makingNote && noteIterations == 1){
                        playEarcon();
                        noteState.stopRecording = true;
                        notifyUser("Note ASR Deactivated", "Recording stopped");
                        noteIterations = 0;
                    } else {
                        notifyUser("ASR deactivated", null);
                    }
                }
                SpeechContext.Event.RECOGNIZE -> {
                    //We have recognized the speech
                    notifyUser("Speech Recognized: " + context.transcript, null);
                    playEarcon();
                    //If we're making a note, IGNORE the transcription and simply record WAV
                    if (noteState.makingNote) {
                        notifyUser("ASR Result: ${context.transcript}", "Note Recorded");
                        this@MainActivity.runOnUiThread(java.lang.Runnable {
                            activityChannel.invokeMethod("notifyClient", "Processing Note");
                        });
                        noteState.makingNote = false;
                        Log.i(logTag,"[Recognize] Making Note = false");
                    } else {
                        //We weren't making a note, send this text to our NLU for intent recognizition
                        notifyUser("Sending to NLU", null);
                        callClassify(context.transcript);
                    }
                }
                SpeechContext.Event.TIMEOUT -> {
                    //We have text spoken until timeout
                }

                SpeechContext.Event.ERROR -> {
                    notifyUser("ASR Error: ${context.error}", null)
                }

                SpeechContext.Event.TRACE -> {  }
                //SpeechContext.Event.PARTIAL_RECOGNIZE -> Log.i(logTag,"partial ASR result: ${context.transcript}")
            }
        }
        fun notifyUser(log : String?, toast: String?){
            if(log != null) {
                Log.i(logTag, log);
            }; if(toast != null) {
                this@MainActivity.runOnUiThread(java.lang.Runnable {
                    activityChannel.invokeMethod("notifyClient", toast);
                });
            }
        }
        fun callClassify(utterance: String) {
            val asyncResult = nluManager?.classify(utterance)
            asyncResult?.registerCallback(object : Callback<NLUResult> {


                    override fun call(nluResult: NLUResult) {
                    var result = nluResult;
                    this@MainActivity.runOnUiThread(java.lang.Runnable {
                        Log.i(logTag, "NLU classification: ${result.intent}")
                        Log.i(logTag, "\tintent: ${result.intent} (confidence: ${result.confidence})")
                        Log.i(logTag, "\tslots:")
                        result.slots.forEach { slot ->
                            Log.i(logTag, "\t\t${slot.key}: ${slot.value.value}")
                            Log.i(logTag, "\tutterance: ${result.utterance} ")
                        }
                        if (result.confidence <= 0.98) {
                            speakTTS("Sorry, I didn't get that");
                        }
                        else if (result.intent == "makeANote" && noteState.makingNote == false) {
                            activityChannel.invokeMethod("makeANote", null, object : MethodChannel.Result {
                                override fun success(o: Any?) {
                                    if (o is String) {
                                        if (o == "What is your note?") {
                                            speakTTS(o);
                                            Log.i(logTag, "[INTENT] Record a Note")
                                            noteState.makingNote = true;
                                            noteState.startRecording = true;
                                        }
                                    } else {
                                        Log.i(
                                            logTag,
                                            "[Channel Callback] Return value wasn't a string. "
                                        );
                                    }
                                }

                                override fun error(s: String, s1: String?, o2: Any?) {
                                    Log.i(logTag, "[Channel Callback ERROR] " + s);
                                }

                                override fun notImplemented() {
                                    Log.i(logTag, "[Channel Callback] Function isn't implemented");
                                }
                            });
                        } else if (result.intent == "invokeProtocol") {
                            Log.i(logTag, "[DEBUG] Invoking Protocol through activityChannel:");
                                activityChannel.invokeMethod("invokeProtocol", null, object : MethodChannel.Result {

                                    override fun success(o: Any?) {
                                        if (o is String) {
                                            speakTTS(o);
                                        } else {
                                            Log.i(logTag, "[Channel Callback] Return value wasn't a string. ");
                                        }
                                    }


                                    override fun error(s: String, s1: String?, o2: Any?) {
                                        Log.i(logTag, "[Channel Callback ERROR] " + s + " s1: " + s1 + "o2: " + o2);
                                    }

                                    override fun notImplemented() {
                                        Log.i(logTag, "[Channel Callback] Function isn't implemented");
                                    }
                                });
                        } else if (result.intent == "makeAStepNote" && noteState.makingNote == false) {
                            //If we're not already in the note making process, begin.
                            //Notify the front-end we are making a step-note
                            activityChannel.invokeMethod("makeAStepNote", null, object : MethodChannel.Result {
                                override fun success(o: Any?) {
                                    if (o is String) {
                                        speakTTS(o);
                                        if(o == "You can't make a step note until you start the protocol."){
                                        } else if (o == "What is your step note?"){
                                            Log.i(logTag, "[INTENT] Record a (Step) Note")
                                            noteState.makingNote = true;
                                            noteState.startRecording = true;
                                        }
                                    } else  {
                                        Log.i(logTag, "[Channel Callback] Return value wasn't a string. ");
                                    }
                                }
                                override fun error(s: String, s1: String?, o2: Any?) {
                                    Log.i(logTag, "[Channel Callback ERROR] " + s);
                                }
                                override fun notImplemented() {
                                    Log.i(logTag, "[Channel Callback] Function isn't implemented");
                                }
                            });
                        } else if (result.intent == "next") {
                                activityChannel.invokeMethod("next", null, object : MethodChannel.Result {

                                    override fun success(o: Any?) {
                                        if (o is String) {
                                            speakTTS(o);
                                        } else {
                                            Log.i(logTag, "[Channel Callback] Return value wasn't a string. ");
                                        }
                                    }
                                    override fun error(s: String, s1: String?, o2: Any?) {
                                        Log.i(logTag, "[Channel Callback ERROR] " + s);
                                    }

                                    override fun notImplemented() {
                                        Log.i(logTag, "[Channel Callback] Function isn't implemented");
                                    }
                                });
                        } else if (result.intent == "previous") {
                            activityChannel.invokeMethod("previous", null, object : MethodChannel.Result {

                                override fun success(o: Any?) {
                                    if (o is String) {
                                        speakTTS(o);
                                    } else {
                                        Log.i(logTag, "[Channel Callback] Return value wasn't a string. ");
                                    }
                                }


                                override fun error(s: String, s1: String?, o2: Any?) {
                                    Log.i(logTag, "[Channel Callback ERROR] " + s);
                                }

                                override fun notImplemented() {
                                    Log.i(logTag, "[Channel Callback] Function isn't implemented");
                                }
                            });
                        } else if (result.intent == "repeat") {
                            activityChannel.invokeMethod("repeat", null, object : MethodChannel.Result {
                                override fun success(o: Any?) {
                                    if (o is String) {
                                        speakTTS(o);
                                    } else {
                                        Log.i(logTag, "[Channel Callback] Return value wasn't a string. ");
                                    }
                                }

                                override fun error(s: String, s1: String?, o2: Any?) {
                                    Log.i(logTag, "[Channel Callback ERROR] " + s);
                                }

                                override fun notImplemented() {
                                    Log.i(logTag, "[Channel Callback] Function isn't implemented");
                                }
                            });
                        } else if (result.intent == "jump") {
                            activityChannel.invokeMethod("jump", result.slots["stepNr"]?.value, object : MethodChannel.Result {
                                override fun success(o: Any?) {
                                    if (o is String) {
                                        speakTTS(o);
                                    } else {
                                        Log.i(logTag, "[Channel Callback] Return value wasn't a string. ");
                                    }
                                }
                                override fun error(s: String, s1: String?, o2: Any?) {
                                    Log.i(logTag, "[Channel Callback ERROR] " + s + " s1: " + s1 + "o2: " + o2);
                                }
                                override fun notImplemented() {
                                    Log.i(logTag, "[Channel Callback] Function isn't implemented");
                                }
                            });

                        }
                    }); //End of UI Thread
                         } //End of Classify
                override fun onError(err: Throwable) {
                    Log.i(logTag, "[ERROR] NLU: " + err);
                }
            })
        }
        fun playEarcon(){
            this@MainActivity.runOnUiThread(java.lang.Runnable {
                toneGen1.startTone(ToneGenerator.TONE_CDMA_PIP, 150);
            });
        }
    }

    private fun checkForModels() {
        if (!modelsCached()) {
            decompressModels()
        } else {
            val currentVersionCode = 19556//BuildConfig.VERSION_CODE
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
    private fun checkStoragePermission(): Boolean {
        // On API levels >= 23, users can revoke permissions at any time, and API levels >= 26
        // require the RECORD_AUDIO permission to be requested at runtime, so we'll need
        // to verify it on launch
        val recordPerm = [Manifest.permission.READ_EXTERNAL_STORAGE,Manifest.permission.WRITE_EXTERNAL_STORAGE, Manifest.permission.MANAGE_EXTERNAL_STORAGE]
        val granted = PackageManager.PERMISSION_GRANTED
        var y = 0;
        for (perm in recordPerm){
            if (ContextCompat.checkSelfPermission(this, perm) == granted) {
                y++;
            }
        }
        if(y == 3){ return true}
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
}

