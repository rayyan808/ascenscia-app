package com.elementa.elementa


import android.Manifest
import android.os.Bundle
import android.util.Log
import androidx.annotation.NonNull
import androidx.lifecycle.Observer
import com.google.android.exoplayer2.Player
import com.microsoft.cognitiveservices.speech.*
import com.microsoft.cognitiveservices.speech.audio.AudioConfig
import com.microsoft.cognitiveservices.speech.intent.IntentRecognitionEventArgs
import com.microsoft.cognitiveservices.speech.intent.IntentRecognitionResult
import com.microsoft.cognitiveservices.speech.intent.IntentRecognizer
import com.microsoft.cognitiveservices.speech.intent.LanguageUnderstandingModel
import com.microsoft.cognitiveservices.speech.util.EventHandler
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.BasicMessageChannel
import io.flutter.plugin.common.BinaryCodec
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.launch
import kotlinx.coroutines.runBlocking
import pub.devrel.easypermissions.EasyPermissions
import pub.devrel.easypermissions.PermissionRequest
import java.io.File
import java.io.FileOutputStream
import java.io.InputStream
import java.nio.ByteBuffer


private const val ACTIVITY_CHANNEL = "elementa.api/spokestack"
private const val EXOPLAYER_CHANNEL = "elementa.api/exoplayer"
private const val BUFFER_CHANNEL = "elementa.api/audioBuffer"

class MainActivity: FlutterActivity(), EasyPermissions.PermissionCallbacks {
    /*================== FLUTTER API CHANNELS =====================*/
     lateinit var activityChannel: MethodChannel
     lateinit var exoPlayerChannel: MethodChannel
     lateinit var bufferChannel: BasicMessageChannel<ByteBuffer>

    /*=================== GOOGLE           =======================*/
    private lateinit var exoPlayerHandler: ExoPlayerHandler

    /*================= AZURE SDK ====================*/
    private var synthesizer: SpeechSynthesizer? = null
    private var noteRecognizer: SpeechRecognizer? = null
    private var intentRecognizer: IntentRecognizer? = null
    private var wakewordRecognizer: KeywordRecognizer? = null
    private var speechConfig: SpeechConfig? = null
    private var audioConfiguration: AudioConfig? = null
    private var wakewordModel: KeywordRecognitionModel? = null

    /*=============== ELEMENTA =======================*/
    private var noteManager: RecordAudio = RecordAudio()
    private var noteQuery = false
    private var makingNote = false
    private var process = 0
    private var errorMessages = setOf<String>("Sorry I didn't get that", "You can't make a step note until you start the protocol.", "I can't recognize this number.", "I can't find a step with this number", "This experiment doesn't have a protocol", "There are no steps before this one.", "There are no steps after this one.",
    "Sorry I didn't get that")
    private var positivePhrases : Set<String> =
        setOf("How can I help?", "What is your note?", "What is your step note?")
    private var negativePhrases : Set<String> = setOf("Sorry I didn't get that", "Your note was added")
    private var lastSpoken = ""
    private val logTag = javaClass.simpleName
    private var positiveBeep: String? = null
    private var negativeBeep: String? = null

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        /*================= INITIALIZATION ===============*/
        activityChannel =
            MethodChannel(flutterEngine.dartExecutor.binaryMessenger, ACTIVITY_CHANNEL)
        exoPlayerChannel =
            MethodChannel(flutterEngine.dartExecutor.binaryMessenger, EXOPLAYER_CHANNEL)
        bufferChannel = BasicMessageChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            BUFFER_CHANNEL,
            BinaryCodec.INSTANCE
        )
        /*=============== API CHANNELS ===================*/

        /*============================== ACTIVITY CHANNEL API ==========================*/
        activityChannel.setMethodCallHandler {
            // Note: this method is invoked on the main thread.
                call, result ->
            if (call.method == "iniSpokestack") {
                Log.i(logTag, "[MAIN ACTIVITY] Start Spokestack called. ")
                if (checkAllPermissions()) {
                    togglePipeline(true)
                    result.success("spokestack_built")
                } else {

                    togglePipeline(true)
                    result.error("PERMISSION", "Permission wasn't granted", null);
                }
            } else if (call.method == "startSpokestack") {
                togglePipeline(true);
            } else if (call.method == "closeSpokestack") {
                releaseAzure();
            } else if (call.method == "TTS") {
                val transcript = call.arguments;
                speakText(transcript.toString());
            } else {
                result.notImplemented()
            }
        }

        /*============================== EXOPLAYER  API ==========================*/
        exoPlayerChannel.setMethodCallHandler { call, result ->
            if (call.method == "playNote") {
                val uri = call.arguments as String;
                //@TODO: Create a Map<String, MediaItem> and load all initially
                exoPlayerHandler.playFile(uri);

            }
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        /*============ MAIN INITILIAZATION ===============*/
        print("Configuring Azure Subcription..");
        speechConfig = SpeechConfig.fromSubscription("8a490f415de745bd86b0ba8edb8b1e6e", "westeurope")
        print("Configuring Audio Configuration..");
        audioConfiguration = AudioConfig.fromDefaultMicrophoneInput();
        print("Loading Assets..");
        positiveBeep = copyAssetToCacheAndGetFilePath("positive-beep.wav");
        negativeBeep = copyAssetToCacheAndGetFilePath("negative-beep.wav");
        print("Setting up ExoPlayer Handler..");
        exoPlayerHandler = ExoPlayerHandler(this)
        print("Copying Wakeword Table to Cache Dir..");
        wakewordModel = KeywordRecognitionModel.fromFile(copyAssetToCacheAndGetFilePath("keyword.table"));
        print("Initializing the wWakeword Recognizer..");
        wakewordRecognizer = KeywordRecognizer(audioConfiguration);
        print("Attaching Recognition Event Listener to Wakeword Recognizer..");

        wakewordRecognizer!!.recognized.addEventListener { s, e -> this.wakewordActivated(); }
        print("Initializing the Speech Synthesizer..");
        synthesizer = SpeechSynthesizer(speechConfig)
        print("Attaching Completion Event Listener to Synthesizer..");
        synthesizer!!.SynthesisCompleted.addEventListener { s, e -> synthesisCompletedEventHandler(s,e); }
        print("Initializing Intent Recognizer..");
        intentRecognizer = IntentRecognizer(speechConfig, audioConfiguration);
        print("Attaching Recognition Event Listener to Intent Recognizer..");
        intentRecognizer!!.recognized.addEventListener { s, e -> handleIntentRecognized(s, e) }
        intentRecognizer!!.addIntent("Begin Protocol", "invokeProtocol");
          intentRecognizer!!.addIntent("Make a note","MakeANote");
          intentRecognizer!!.addIntent("Make a step note", "MakeAStepNote");
          intentRecognizer!!.addIntent("Start Protocol",  "invokeProtocol");
          intentRecognizer!!.addIntent("Next",  "next");
          intentRecognizer!!.addIntent("Previous",  "previous");
          intentRecognizer!!.addIntent("Jump", "jump");
        print("Loading Language Understanding Model...");
        val intentModel = LanguageUnderstandingModel.fromAppId("abfa373528fe4205aaf3e60e8b1f8d16");
        print("Rebasing Intents..");
        //intentRecognizer!!.addAllIntents(intentModel) //@OTOD: Which intent model to use? AppID or model table?
        checkAllPermissions()
        startObservers()
    }

    /*==================================  WAKEWORD HANDLER   ======================================*/
    private fun releaseAzure() {
    /*    try {
            // wakewordRecognizer?.canceled?.addEventListener(wakewordActivated)
            wakewordRecognizer?.stopRecognitionAsync()
            intentRecognizer?.stopContinuousRecognitionAsync();
        } catch (error: Error) {
            Log.i(logTag, "Error during release of Azure resources..: " + error.localizedMessage!!)
        }*/
    }
    /*==================== WAKEWORD HANDLER   ================================*/

    fun wakewordActivated() {
        print("Wakeword activated..");
        speakText("How can I help?");
    }
    private fun startWakeword() {
        try {
            print("Listening for Wakeword..")
            wakewordRecognizer!!.recognizeOnceAsync(wakewordModel!!);
        } catch (error: Error) {
            Log.i(logTag, "Error during startWakeword: ${error.localizedMessage}");
        }
    }

    /*============================== WAV-TO-TEXT ============================*/
    /* Azure ASR Function */
    private fun getTextFromWav(audioPath: String) {
        val audioConfig: AudioConfig = AudioConfig.fromWavFileInput(audioPath);
        try {
            print("Transcribing Note Audio File..");
            noteRecognizer = SpeechRecognizer(speechConfig!!, audioConfig);
            noteRecognizer!!.recognized.addEventListener(EventHandler(::handleNoteASRResult));
            noteRecognizer!!.recognizeOnceAsync();
        } catch(error: Error) {
            print("[AzureManager:getText] Runtime Error: " + error.localizedMessage);
        }
    }

    /* Callback function from WAV Azure ASR
     * Notifies all observers of Note Transcript Completion.*/
    private fun handleNoteASRResult(sender: Any, e: SpeechRecognitionEventArgs) {
        val result = e.result;
        if (result.reason == ResultReason.Canceled) {
            val cancelDetails = CancellationDetails.fromResult(result);
            print("Note ASR cancelled, details: ${cancelDetails.errorDetails} ");
            return;
        }
        if (result.text is String) {
            print("[AppDelegate (Thread: " + Thread.currentThread().name + "] Note Transcription recieved: " + result.text);
            //let obj = result.text?.propertyListFromStringsFileFormat();
            //print("Debug for confidence: \n");
            //print(String(data: try! JSONSerialization.data(withJSONObject: obj, options: .prettyPrinted), encoding: .utf8 )!);
            this@MainActivity.runOnUiThread(java.lang.Runnable {
                activityChannel.invokeMethod("getNoteText", result.text!!);
                process++;
                checkProcess();
            });
        } else {
            notifyClient("Error during transcription.");
            print("Error during Note Transcription: Recieved nil text from Azure ASR Services.");
        }
    }

    /*====================== MICROPHONE-TO-TEXT ========================*/
    /* Directly recognize text from user (Useful for data mining and custom keyword/intent generation)
    private func getTextFromMicrophone() -> Void {

        do {
            //@TODO: Seperate to another recognizer if we ever need to use this func
            _ = try intentRecognizer?.recognizeOnceAsync(handleASRResult)
        }
        catch
        {
            print("[AzureManager:getText] Runtime Error: " + error.localizedDescription);
        }
    }*/
    /* Callback function for Azure MICROPHONE ASR
     * Notifies all observers of Note Transcript Completion.*/
    private fun handleASRResult(result: SpeechRecognitionResult) {
        if (result.text is String) {
            print("[AppDelegate (Thread: " + Thread.currentThread().name + "] Recieved Microphone text from ASR Recognizer: " + result.text);
        } else {
            print("Error during Microphone ASR Result handling"); return
        }
    }

    /*============================== TEXT-TO-SPEECH ===========================*/
    fun speakText(s: String) {
        runBlocking {
            Log.i(logTag, "[${Thread.currentThread().name}] Flushing spokestack resources");
            val job = launch {
                Log.i(logTag, "[${Thread.currentThread().name}] Performing Synthesis ");
                synthesizer?.SpeakText(s);
            };

            job.join();
            Log.i(logTag, "[${Thread.currentThread().name}] Obtaining spokestack resources");
        }
    }

    var playBleep = 0;
    private fun synthesisCompletedEventHandler(sender: Any, results: SpeechSynthesisEventArgs) {
        print("TTS Finished speaking.");

        synthesizer?.StopSpeakingAsync();
        when {
            positivePhrases.contains(lastSpoken) -> {
                playBleep = 1;
                lastSpoken = "";
                print("Playing Positive Beep..");
                exoPlayerHandler.playFile(positiveBeep!!);
                return;
            }
            negativePhrases.contains(lastSpoken) -> {
                playBleep = -1;
                print("Playing Negative Beep..");
                exoPlayerHandler.playFile(negativeBeep!!);
                lastSpoken = "";
                return;
            }
            else -> {
                startWakeword();
            }
        }

    }

    /*==================== INTENT RECOGNITION ===============================*/
    fun handleIntentRecognized(sender: Any, e: IntentRecognitionEventArgs) {
        val result: IntentRecognitionResult = e.result;
        this@MainActivity.runOnUiThread(java.lang.Runnable {
            if (result.intentId!! == "makeANote") {
                print("[INTENT] Make a Note");
                makingNote = true;
                speakText("What is your note?");
            } else if (result.intentId!! == "invokeProtocol") {
                Log.i(logTag, "[DEBUG] Invoking Protocol through activityChannel:");
                activityChannel.invokeMethod("invokeProtocol", null, object : MethodChannel.Result {

                    override fun success(o: Any?) {
                        if (o is String) {
                            speakText(o);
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
            } else if (result.intentId!! == "makeAStepNote") {
                //If we're not already in the note making process, begin.
                //Notify the front-end we are making a step-note
                activityChannel.invokeMethod("makeAStepNote", null, object : MethodChannel.Result {
                    override fun success(o: Any?) {
                        if (o is String) {
                            speakText(o);
                            if (o == "What is your step note?") {
                                Log.i(logTag, "[INTENT] Record a (Step) Note")
                                noteState.makingNote = true;
                                noteState.startRecording = true;
                            }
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
            } else if (result.intentId!! == "next") {
                activityChannel.invokeMethod("next", null, object : MethodChannel.Result {

                    override fun success(o: Any?) {
                        if (o is String) {
                            speakText(o);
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
            } else if (result.intentId!! == "previous") {
                activityChannel.invokeMethod("previous", null, object : MethodChannel.Result {

                    override fun success(o: Any?) {
                        if (o is String) {
                            speakText(o);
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
            } else if (result.intentId!! == "repeat") {
                activityChannel.invokeMethod("repeat", null, object : MethodChannel.Result {
                    override fun success(o: Any?) {
                        if (o is String) {
                            speakText(o);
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
            } else if (result.intentId!! == "jump") {
                //@TODO: Hardcoded jump values due to no slots in NLU
                activityChannel.invokeMethod("jump", 0, object : MethodChannel.Result {
                    override fun success(o: Any?) {
                        if (o is String) {
                            speakText(o);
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
    var pipelineState = false;
    /*==================== OBSERVER PATTERN   ================================*/
    /* Recieve notifications when system wishes to pause*/
    private fun togglePipeline(pipelineToggle: Boolean) {
        if(pipelineToggle != pipelineState ) {
            if (pipelineToggle) {
                print("Listening Wakeword Recognizer");
                startWakeword();
            } else {
                print("FLOW ERROR: Tried to Toggle False on pipeline...");
            }
        }
    }
    /*===================== OBSERVER PATTERNS ===========================*/

    private fun startObservers() {
        /*============== COMMUNICATION OBSERVERS ================*/
        /*============== NOTE AUDIO SAVED ===============*/
        noteState.audioPath.observe(this, Observer { newAudioPath ->
            if (newAudioPath is String) {
                this@MainActivity.runOnUiThread(Runnable {
                    activityChannel.invokeMethod("getNoteAudioPath", newAudioPath);
                    process++;
                    checkProcess();
                });
                getTextFromWav(newAudioPath);
            } else {
                Log.i(logTag, "Note Observer received non-string value");
            }
        });
        exoPlayer_PlaybackState.observe(this, Observer { newState ->
            when(newState) {
                Player.STATE_ENDED -> {
                    if(this.playBleep == -1) {
                        print("Negative Beep finished.");
                        this.playBleep = 0;
                        startWakeword();
                    } else if(this.playBleep == 1) {
                        print("Positive Beep finished.");
                        this.playBleep = 0;
                        if(noteState.makingNote){
                            noteManager.recordToWav(File(context.getExternalFilesDir(null)?.absolutePath + "recording_" + (System.currentTimeMillis() / 1000).toString() + ".wav"))
                        } else {
                            print("Listening for Intents..");
                            intentRecognizer!!.recognizeOnceAsync();
                        }
                    } else if(this.playBleep == 69){
                        //PLAYING NOTE DO NOTHING
                        print("Note finished playing.");
                        this.playBleep = 0;
                    }
                }
                Player.STATE_BUFFERING -> { print("[EXOPLAYER] Buffering... "); }
            }
        });
    }

    /* Check if both assets have been sent to flutter, and call finalization "FinishNote" */
    fun checkProcess() {
        if (process == 2) {
            process = 0;
            print("Transcript + Audio sent to Flutter, Finalizing note..")
            this@MainActivity.runOnUiThread(java.lang.Runnable {
                activityChannel.invokeMethod("finishNote", null, object : MethodChannel.Result {

                    override fun success(o: Any?) {
                        if (o is String) {
                            speakText(o);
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
            });
        }

    }

    private fun checkAllPermissions(): Boolean {
        val perms =
            arrayOf(
                Manifest.permission.READ_EXTERNAL_STORAGE,
                Manifest.permission.WRITE_EXTERNAL_STORAGE,
                Manifest.permission.MANAGE_EXTERNAL_STORAGE,
                Manifest.permission.ACCESS_WIFI_STATE,
                Manifest.permission.RECORD_AUDIO
            );
        if (EasyPermissions.hasPermissions(this, *perms)) {
            notifyClient("Permissions exist!");
            return true;
        } else {
            notifyClient("Requesting permissions");
            val req: PermissionRequest = PermissionRequest.Builder(this, 69, *perms).build();
            EasyPermissions.requestPermissions(req);
            return false;
        }
    }

    /* Passes string value directly to the Flutter notfiyClient function */
    fun notifyClient(message: String) {
        this@MainActivity.runOnUiThread(java.lang.Runnable {
            activityChannel.invokeMethod("notifyClient", message);
        });
    }
    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        EasyPermissions.onRequestPermissionsResult(requestCode, permissions, grantResults);
    }

    override fun onPermissionsGranted(requestCode: Int, perms: MutableList<String>) {
        print("All permissions granted by user. Code: $requestCode");
    }

    override fun onPermissionsDenied(requestCode: Int, perms: MutableList<String>) {
        print("All permissions denied by user. Code: $requestCode");
        //@TODO: Display Error Dialogue
    }
    private fun copyAssetToCacheAndGetFilePath(filename: String): String? {
        val cacheFile = File("$cacheDir/$filename")
        if (!cacheFile.exists()) {
            try {
                val iss: InputStream = assets.open(filename)
                val size: Int = iss.available()
                val buffer = ByteArray(size)
                iss.read(buffer)
                iss.close()
                val fos = FileOutputStream(cacheFile)
                fos.write(buffer)
                fos.close()
            } catch (e: Exception) {
                throw RuntimeException(e)
            }
        }
        return cacheFile.path
    }
}
