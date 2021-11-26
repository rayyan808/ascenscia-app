package com.elementa.elementalabs


import android.Manifest
import android.media.*
import android.net.Uri
import android.os.Bundle
import android.os.HandlerThread
import android.util.Log
import androidx.annotation.NonNull
import androidx.lifecycle.Observer
import com.google.android.exoplayer2.MediaItem
import com.google.android.exoplayer2.PlaybackException
import com.google.android.exoplayer2.Player
import com.google.android.exoplayer2.SimpleExoPlayer
import com.microsoft.cognitiveservices.speech.*
import com.microsoft.cognitiveservices.speech.audio.AudioConfig
import com.microsoft.cognitiveservices.speech.intent.IntentRecognitionEventArgs
import com.microsoft.cognitiveservices.speech.intent.IntentRecognitionResult
import com.microsoft.cognitiveservices.speech.intent.IntentRecognizer
import com.microsoft.cognitiveservices.speech.intent.LanguageUnderstandingModel
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.launch
import kotlinx.coroutines.runBlocking
import android.os.PowerManager.WakeLock;
import android.os.PowerManager;
import android.content.Context;
import android.net.wifi.WifiManager;
import pub.devrel.easypermissions.EasyPermissions
import pub.devrel.easypermissions.PermissionRequest
import java.io.File
import java.io.FileOutputStream
import java.io.InputStream
import kotlinx.coroutines.*

import java.util.concurrent.Future
import com.microsoft.cognitiveservices.speech.CancellationReason

import com.microsoft.cognitiveservices.speech.CancellationDetails

import com.microsoft.cognitiveservices.speech.ResultReason
import com.microsoft.cognitiveservices.speech.PropertyId








private const val ACTIVITY_CHANNEL = "elementa.api/spokestack"
private const val EXOPLAYER_CHANNEL = "elementa.api/exoplayer"
private const val BLUETOOTH_CHANNEL = "elementa.api/bluetooth"

class MainActivity: FlutterActivity(), EasyPermissions.PermissionCallbacks, Player.Listener, VoiceRecorder.Listener {
    protected var mWakeLock: PowerManager.WakeLock? = null
    protected var wifiLock: WifiManager.WifiLock? = null
    /*================== FLUTTER API CHANNELS =====================*/
     lateinit var activityChannel: MethodChannel
     lateinit var bluetoothChannel : MethodChannel
     lateinit var exoPlayerChannel: MethodChannel
     val beepThread = HandlerThread("background-thread")
     var positiveTone: ToneGenerator = ToneGenerator(AudioManager.STREAM_ALARM, 50)
     var negativeTone: ToneGenerator = ToneGenerator(AudioManager.STREAM_ALARM, 50)
    /*=================== GOOGLE           =======================*/
     private var exoPlayer: SimpleExoPlayer? = null
    private var playbackPosition: Long = 0
    /*================= AZURE SDK ====================*/
    private var synthesizer: SpeechSynthesizer? = null
    private var noteRecognizer: SpeechRecognizer? = null
    private var intentRecognizer: IntentRecognizer? = null
    private var wakewordRecognizer: KeywordRecognizer? = null
    private var speechConfig: SpeechConfig? = null
    private var speechConfigNLU: SpeechConfig? = null
    private var audioConfiguration: AudioConfig? = null
    private var wakewordModel: KeywordRecognitionModel? = null

    /*=============== ELEMENTA =======================*/
    private var noteManager : RecordAudio? = null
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
    private var positiveBeep: MediaItem? = null
    private var negativeBeep: MediaItem? = null
    private var wakewordLifecycleEnded: Boolean = true;
    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        /*================= INITIALIZATION ===============*/
        activityChannel =
            MethodChannel(flutterEngine.dartExecutor.binaryMessenger, ACTIVITY_CHANNEL)
        bluetoothChannel =
                MethodChannel(flutterEngine.dartExecutor.binaryMessenger, BLUETOOTH_CHANNEL)
        exoPlayerChannel =
            MethodChannel(flutterEngine.dartExecutor.binaryMessenger, EXOPLAYER_CHANNEL)

        /*=============== API CHANNELS ===================*/
        /*============================== BLUETOOTH CHANNEL API ================================*/
        bluetoothChannel.setMethodCallHandler {
            // Note: this method is invoked on the main thread.
            call, result ->
            if (call.method == "activateBluetooth") {
                result.success(noteManager?.activateBluetoothSco())
            } else {
                Log.i(logTag, "Method not implemented")
                result.notImplemented()
            }
        }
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
                    result.error("PERMISSION", "Permission wasn't granted", null)
                }
            } else if (call.method == "startSpokestack") {
                togglePipeline(true)
            }
               else if (call.method == "overrideWakeword") {
                    wakewordActivated()
            } else if (call.method == "closeSpokestack") {
                releaseAzure()
            } else if (call.method == "TTS") {
                val transcript = call.arguments
                speakText(transcript.toString())
            }else {
                result.notImplemented()
            }
        }

        /*============================== EXOPLAYER  API ==========================*/

        exoPlayerChannel.setMethodCallHandler { call, result ->
            if (call.method == "playNote") {
                val uri = Uri.parse(call.arguments as String)
                playAudio(uri)
                result.success(null)
            }
        }
    }
    override fun onDestroy() {
        super.onDestroy()
        //@TODO: When is activity destroyed?
        //this.mWakeLock?.release()
        //this.wifiLock?.release()
    }
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val pm : PowerManager = getSystemService(Context.POWER_SERVICE) as PowerManager;
        this.mWakeLock = pm.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "elementa:wakelock");
        this.mWakeLock?.acquire(6*60*1000L /*6 hours minutes*/);
        wifiLock = (getSystemService(Context.WIFI_SERVICE) as WifiManager)
                .createWifiLock(WifiManager.WIFI_MODE_FULL_HIGH_PERF, "elementa:wifilock")
        wifiLock?.acquire()
        /*============ MAIN INITILIAZATION ===============*/
        Log.i(logTag,"Configuring Azure Subcription..")
        speechConfig = SpeechConfig.fromSubscription("8a490f415de745bd86b0ba8edb8b1e6e", "westeurope")
        speechConfigNLU = SpeechConfig.fromSubscription("580ca395d1d84ed09b6a2ea92b942bf3", "westeurope")

        Log.i(logTag,"Configuring Audio Configuration..")
        audioConfiguration = AudioConfig.fromDefaultMicrophoneInput()
        Log.i(logTag,"Loading Assets..")
        val first = Uri.parse("asset:///positive-beep.wav")
        val second = Uri.parse("asset:///negative-beep.wav")
        positiveBeep = MediaItem.fromUri(first)
        Log.i(logTag,"Asset loaded:  ${positiveBeep!!.playbackProperties!!.uri.toString()}")
        negativeBeep = MediaItem.fromUri(second)
        Log.i(logTag,"Asset loaded:  ${negativeBeep!!.playbackProperties!!.uri.toString()}")

        Log.i(logTag,"Instantiating Media Player Listeners")
        mediaPlayer?.setOnPreparedListener {
            Log.i(logTag, "Ready for playback..")
            mediaPlayer?.start()
            Log.i(logTag, "Playing Audio...")
        }
        mediaPlayer?.setOnCompletionListener {
            Log.i(logTag, "Audio playback finished.")
            Log.i(logTag, "Resetting player.")
            mediaPlayer?.reset()
            }
        Log.i(logTag,"Copying Wakeword Table to Cache Dir..")
        wakewordModel = KeywordRecognitionModel.fromFile(copyAssetToCacheAndGetFilePath("keyword.table")!!.path)
        Log.i(logTag,"Initializing the Wakeword Recognizer..")
        wakewordRecognizer = KeywordRecognizer(audioConfiguration)
        Log.i(logTag,"Attaching Recognition Event Listener to Wakeword Recognizer..")

        wakewordRecognizer!!.recognized.addEventListener { s, e -> this.wakewordActivated() }
        wakewordRecognizer!!.canceled.addEventListener { s, e -> this.wakewordCancelled() }


        Log.i(logTag,"Initializing Intent Recognizer..")
        intentRecognizer = IntentRecognizer(speechConfigNLU, audioConfiguration)
        Log.i(logTag,"Attaching Recognition Event Listener to Intent Recognizer..")
        intentRecognizer!!.recognized.addEventListener { s, e -> handleIntentRecognized(s, e) }
        val intentModel = LanguageUnderstandingModel.fromAppId("e76c5d71-abeb-4968-ac13-f92471a2a127")
          intentRecognizer!!.addIntent(intentModel,"makeANote","makeANote")
          intentRecognizer!!.addIntent(intentModel,"makeAStepNote", "makeAStepNote")
          intentRecognizer!!.addIntent(intentModel,"startProtocol",  "startProtocol")
          intentRecognizer!!.addIntent(intentModel,"next",  "next")
          intentRecognizer!!.addIntent(intentModel,"previous",  "previous")
          intentRecognizer!!.addIntent(intentModel,"jump", "jump")
          intentRecognizer!!.addIntent(intentModel, "repeat", "repeat")
          intentRecognizer!!.addIntent(intentModel, "setTimer", "setTimer")
          intentRecognizer!!.addIntent(intentModel, "help", "help")
        Log.i(logTag,"Loading Language Understanding Model...")

        Log.i(logTag,"Rebasing Intents..")
        Log.i(logTag, "Loading Voice Recorder..")


        val dir = context.filesDir
        Log.i(logTag, "directory_context: ${dir.absolutePath}")
        val logFile = File(dir, "logfile_speech.txt")
        speechConfig?.enableAudioLogging()
        speechConfig?.setProperty(PropertyId.Speech_LogFilename, logFile.absolutePath)
        val logFile2 = File(dir, "logfile_audio.txt")
        audioConfiguration?.setProperty(PropertyId.Speech_LogFilename, logFile2.absolutePath)
        audioConfiguration?.setProperty(PropertyId.SpeechServiceConnection_EnableAudioLogging, "true")

       // noteManager = VoiceRecorder(this, config)
        noteManager = RecordAudio.instance
        noteManager!!.onCreate(this.context)
        Log.i(logTag, "Note Manager has been instantiated!")
        //intentRecognizer!!.addAllIntents(intentModel) //@OTOD: Which intent model to use? AppID or model table?
        checkAllPermissions()
        startObservers()
        noteState.makingNote.postValue(false)
        lifecycleState.wakewordLifecycleEnded.postValue(true) //Start off the lifecycle as ended so it's ready to startWakeword

    }
    private fun firebaseTesT(){
        throw RuntimeException("Yo")
    }
    /*==================================  WAKEWORD HANDLER   ======================================*/
    private fun releaseAzure() {
        Log.i(logTag, "User exiting experiment")
        try {
            Log.i(logTag, "Stopping wakeword resources.")
            Log.i(logTag, "Stopping wakeword resources.")
            wakewordRecognizer?.stopRecognitionAsync()
            wakewordRecognizer?.close()
            Log.i(logTag, "Releasing Azure Resources..")
            intentRecognizer?.stopContinuousRecognitionAsync()
            intentRecognizer?.close()
        } catch (error: Error) {
            Log.i(logTag, "Error during release of Azure resources..: " + error.localizedMessage!!)
        }
    }
    /*==================== WAKEWORD HANDLER   ================================*/
    /* Callback assigned to wakewordRecognizer */
    fun wakewordActivated() {
        Log.i(logTag,"Wakeword activated..")
        speakText("How can I help?")

    }
    /* Callback assigned to wakewordRecognizer*/
    fun wakewordCancelled() {
            Log.i(logTag, "Wakeword was cancelled.")
            notifyClient("Wakeword cancelled.")
            lifecycleState.wakewordLifecycleEnded.postValue(true);
    }
    /* Begin listening for a wakeword */
    private fun startWakeword() {
        if(lifecycleState.wakewordLifecycleEnded.value == true){
            lifecycleState.wakewordLifecycleEnded.postValue(false)
            try {
                Log.i(logTag,"Listening for Wakeword..")
                wakewordRecognizer!!.recognizeOnceAsync(wakewordModel!!)
            } catch (error: Error) {
                Log.i(logTag, "Error during startWakeword: ${error.localizedMessage}")
            }
        }
    }

    /*============================== WAV-TO-TEXT ============================*/
    /* Azure ASR Function */
    private fun getTextFromWav(audioPath: String) {
        val audioConfig: AudioConfig = AudioConfig.fromWavFileInput(audioPath)
        try {
            Log.i(logTag,"Transcribing Note Audio File @ $audioPath..")
            Log.i(logTag,"Transcribing Note Audio File @ $audioPath..")
            noteRecognizer = SpeechRecognizer(speechConfig!!, audioConfig)
            noteRecognizer!!.recognized.addEventListener{ s, e -> handleNoteASRResult(s,e) }

            val task: Future<SpeechRecognitionResult>  = noteRecognizer!!.recognizeOnceAsync()
            assert(task != null)
            val noteText = task.get()
            if (noteText.reason == ResultReason.RecognizedSpeech) {
                Log.i(logTag, "Response from Azure:.. ${noteText.text}")
            }
            when (noteText.reason) {
                ResultReason.RecognizedSpeech -> {
                    Log.i(logTag,"We recognized: " + noteText.text)
                }
                ResultReason.NoMatch -> Log.i(logTag,"NOMATCH: Speech could not be recognized.")
                ResultReason.Canceled -> {
                    val cancellation = CancellationDetails.fromResult(noteText)
                    Log.i(logTag,"CANCELED: Reason=" + cancellation.reason)
                    if (cancellation.reason == CancellationReason.Error) {
                        Log.i(logTag,"CANCELED: ErrorCode=" + cancellation.errorCode)
                        Log.i(logTag,"CANCELED: ErrorDetails=" + cancellation.errorDetails)
                        Log.i(logTag,"CANCELED: Did you update the subscription info?")
                    }
                }
                else -> {   Log.i(logTag,"?")}
            }
        } catch(error: Error) {
            Log.i(logTag,"[AzureManager:getText] Runtime Error: " + error.localizedMessage)
        }
    }

    /* Callback function from WAV Azure ASR
     * Notifies all observers of Note Transcript Completion.*/
    private fun handleNoteASRResult(sender: Any, e: SpeechRecognitionEventArgs) {
        val result = e.result
        Log.i(logTag, "Handling result from Azure Services..")
        if (result.reason == ResultReason.Canceled) {
            val cancelDetails = CancellationDetails.fromResult(result)
            Log.i(logTag,"Note ASR cancelled, details: ${cancelDetails.errorDetails} ")
            return
        } else if(result.reason == ResultReason.NoMatch){
            val details = NoMatchDetails.fromResult(result)
            Log.i(logTag,"Note ASR had NO MATCH.., details: $details ")
            return
        }
        if (result.text is String) {
            Log.i(logTag,"[AppDelegate (Thread: " + Thread.currentThread().name + "] Note Transcription recieved: " + result.text)
            //let obj = result.text?.propertyListFromStringsFileFormat()
            //Log.i(logTag,"Debug for confidence: \n")
            //Log.i(logTag,String(data: try! JSONSerialization.data(withJSONObject: obj, options: .prettyPrinted), encoding: .utf8 )!)
            this@MainActivity.runOnUiThread(java.lang.Runnable {
                activityChannel.invokeMethod("getNoteText", result.text!!)
                process++
                checkProcess()
            })
        } else {
            notifyClient("Error during transcription.")
            Log.i(logTag,"Error during Note Transcription: Recieved nil text from Azure ASR Services.")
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
            Log.i(logTag,"[AzureManager:getText] Runtime Error: " + error.localizedDescription)
        }
    }*/
    /* Callback function for Azure MICROPHONE ASR
     * Notifies all observers of Note Transcript Completion.*/
    private fun handleASRResult(result: SpeechRecognitionResult) {
        if (result.text is String) {
            Log.i(logTag,"[AppDelegate (Thread: " + Thread.currentThread().name + "] Recieved Microphone text from ASR Recognizer: " + result.text)
        } else {
            Log.i(logTag,"Error during Microphone ASR Result handling")
            return
        }
    }

    /*============================== TEXT-TO-SPEECH ===========================*/
    fun speakText(s: String) {
        currentSpeech = s
        Log.i(logTag,"Initializing the Speech Synthesizer..")
        synthesizer = SpeechSynthesizer(speechConfig)
        Log.i(logTag,"Attaching Completion Event Listener to Synthesizer..")
        synthesizer!!.SynthesisCompleted.addEventListener { s, e -> synthesisCompletedEventHandler(s,e) }

        Log.i(logTag, "[${Thread.currentThread().name}] Speaking: $s")
        runOnUiThread {
            try {
            synthesizer?.SpeakText(s)
            } catch (err: Error){
                throw RuntimeException("Error during speakText: ${err.localizedMessage}")
            } catch (a: Throwable){
                throw RuntimeException("Throwable thrown: ${a.localizedMessage}")
            }
        }
    }

    var playBleep = 0
    var currentSpeech = ""
    private fun synthesisCompletedEventHandler(sender: Any, results: SpeechSynthesisEventArgs) {
        Log.i(logTag,"TTS Finished speaking: $currentSpeech.")
        lastSpoken = currentSpeech
        synthesizer?.close()
        synthesizer?.StopSpeakingAsync()
        when {

            positivePhrases.contains(lastSpoken) -> {
                this.playBleep = 1
                Log.i(logTag, "${this.playBleep}")
                lastSpoken = ""
                Log.i(logTag,"Playing Positive Beep..")
                positiveTone.startTone(ToneGenerator.TONE_CDMA_ALERT_CALL_GUARD, 200) // 200 is duration in ms
                runBlocking {
                    val job = launch {
                        delay(250)
                        onIsBeepFinished(false)
                    }
                }
                lastSpoken = ""
                return
            }
            negativePhrases.contains(lastSpoken) -> {
                this.playBleep = -1
                Log.i(logTag,"Playing Negative Beep..")
                negativeTone.startTone(ToneGenerator.TONE_CDMA_NETWORK_BUSY_ONE_SHOT, 200) // 200 is duration in ms
                runBlocking {
                    val job = launch {
                        delay(250)
                        onIsBeepFinished(false)
                    }
                    job.join()
                    lifecycleState.wakewordLifecycleEnded.postValue(true)
                }
                lastSpoken = ""
                return
            }
            else -> {
                lifecycleState.wakewordLifecycleEnded.postValue(true)
                startWakeword()
            }
        }

    }

    override fun onResume() {
        super.onResume()
        noteManager!!.onResume(this.context)
    }

    override fun onPause() {
        super.onPause()
        noteManager!!.onPause(this.context)
    }
    /*==================== INTENT RECOGNITION ===============================*/
    fun handleIntentRecognized(sender: Any, e: IntentRecognitionEventArgs) {
        val result: IntentRecognitionResult = e.result
        var jsonResult = e.result.getProperties().getProperty(PropertyId.LanguageUnderstandingServiceResponse_JsonResult);
        Log.i(logTag, "Intent Recognition received: ${e.result.intentId}")
        this@MainActivity.runOnUiThread(java.lang.Runnable {
            if (result.intentId!! == "makeANote") {
                Log.i(logTag,"[INTENT] Make a Note")
                noteState.makingNote.postValue(true)
                speakText("What is your note?")
            } else if (result.intentId!! == "startProtocol") {
                Log.i(logTag, "[DEBUG] Invoking Protocol through activityChannel:")
                activityChannel.invokeMethod("startProtocol", null, object : MethodChannel.Result {

                    override fun success(o: Any?) {
                        if (o is String) {
                            speakText(o)
                        } else {
                            Log.i(logTag, "[Channel Callback] Return value wasn't a string. ")
                        }
                    }


                    override fun error(s: String, s1: String?, o2: Any?) {
                        Log.i(logTag, "[Channel Callback ERROR] " + s + " s1: " + s1 + "o2: " + o2)
                    }

                    override fun notImplemented() {
                        Log.i(logTag, "[Channel Callback] Function isn't implemented")
                    }
                })
            } else if (result.intentId!! == "makeAStepNote") {
                //If we're not already in the note making process, begin.
                //Notify the front-end we are making a step-note
                activityChannel.invokeMethod("makeAStepNote", null, object : MethodChannel.Result {
                    override fun success(o: Any?) {
                        if (o is String) {
                            speakText(o)
                            if (o == "What is your step note?") {
                                Log.i(logTag, "[INTENT] Record a (Step) Note")
                                noteState.makingNote.postValue(true)
                                noteState.startRecording = true
                            }
                        } else {
                            Log.i(logTag, "[Channel Callback] Return value wasn't a string. ")
                        }
                    }

                    override fun error(s: String, s1: String?, o2: Any?) {
                        Log.i(logTag, "[Channel Callback ERROR] " + s)
                    }

                    override fun notImplemented() {
                        Log.i(logTag, "[Channel Callback] Function isn't implemented")
                    }
                })
            } else if (result.intentId!! == "next") {
                activityChannel.invokeMethod("next", null, object : MethodChannel.Result {

                    override fun success(o: Any?) {
                        if (o is String) {
                            speakText(o)
                        } else {
                            Log.i(logTag, "[Channel Callback] Return value wasn't a string. ")
                        }
                    }

                    override fun error(s: String, s1: String?, o2: Any?) {
                        Log.i(logTag, "[Channel Callback ERROR] " + s)
                    }

                    override fun notImplemented() {
                        Log.i(logTag, "[Channel Callback] Function isn't implemented")
                    }
                })
            } else if (result.intentId!! == "previous") {
                activityChannel.invokeMethod("previous", null, object : MethodChannel.Result {

                    override fun success(o: Any?) {
                        if (o is String) {
                            speakText(o)
                        } else {
                            Log.i(logTag, "[Channel Callback] Return value wasn't a string. ")
                        }
                    }


                    override fun error(s: String, s1: String?, o2: Any?) {
                        Log.i(logTag, "[Channel Callback ERROR] " + s)
                    }

                    override fun notImplemented() {
                        Log.i(logTag, "[Channel Callback] Function isn't implemented")
                    }
                })
            } else if (result.intentId!! == "repeat") {
                activityChannel.invokeMethod("repeat", null, object : MethodChannel.Result {
                    override fun success(o: Any?) {
                        if (o is String) {
                            speakText(o)
                        } else {
                            Log.i(logTag, "[Channel Callback] Return value wasn't a string. ")
                        }
                    }

                    override fun error(s: String, s1: String?, o2: Any?) {
                        Log.i(logTag, "[Channel Callback ERROR] " + s)
                    }

                    override fun notImplemented() {
                        Log.i(logTag, "[Channel Callback] Function isn't implemented")
                    }
                })
            } else if (result.intentId!! == "help") {
                activityChannel.invokeMethod("help", null, object : MethodChannel.Result {
                    override fun success(o: Any?) {
                        if (o is String) {
                            speakText(o)
                        } else {
                            Log.i(logTag, "[Channel Callback] Return value wasn't a string. ")
                        }
                    }

                    override fun error(s: String, s1: String?, o2: Any?) {
                        Log.i(logTag, "[Channel Callback ERROR] " + s)
                    }

                    override fun notImplemented() {
                        Log.i(logTag, "[Channel Callback] Function isn't implemented")
                    }
                })
            } else if (result.intentId!! == "jump") {
                //@TODO: Hardcoded jump values due to no slots in NLU
                activityChannel.invokeMethod("jump", jsonResult, object : MethodChannel.Result {
                    override fun success(o: Any?) {
                        if (o is String) {
                            speakText(o)
                        } else {
                            Log.i(logTag, "[Channel Callback] Return value wasn't a string. ")
                        }
                    }

                    override fun error(s: String, s1: String?, o2: Any?) {
                        Log.i(logTag, "[Channel Callback ERROR] " + s + " s1: " + s1 + "o2: " + o2)
                    }

                    override fun notImplemented() {
                        Log.i(logTag, "[Channel Callback] Function isn't implemented")
                    }
                })

            } else if (result.intentId!! == "setTimer") {
                speakText("starting timer")
                //@TODO: Hardcoded jump values due to no slots in NLU
                activityChannel.invokeMethod("setTimer", jsonResult, object : MethodChannel.Result {
                    override fun success(o: Any?) {
                        if (o is String) {
                            speakText(o)
                        } else {
                            Log.i(logTag, "[Channel Callback] Return value wasn't a string. ")
                        }
                    }

                    override fun error(s: String, s1: String?, o2: Any?) {
                        Log.i(logTag, "[Channel Callback ERROR] " + s + " s1: " + s1 + "o2: " + o2)
                    }

                    override fun notImplemented() {
                        Log.i(logTag, "[Channel Callback] Function isn't implemented")
                    }
                })

            } else {
                speakText("Sorry I didn't get that")
                //speakText("What is your note?")
            }
        }) //End of UI Thread
    } //End of Classify
    var pipelineState = false
    /*==================== OBSERVER PATTERN   ================================*/
    /* Recieve notifications when system wishes to pause*/
    private fun togglePipeline(pipelineToggle: Boolean) {
        if(pipelineToggle != pipelineState ) {
            if (pipelineToggle) {
                Log.i(logTag,"Listening Wakeword Recognizer")
                startWakeword()
            } else {
                Log.i(logTag,"FLOW ERROR: Tried to Toggle False on pipeline...")
            }
        }
    }
    /*===================== OBSERVER PATTERNS ===========================*/

    private fun startObservers() {
        Log.i(logTag, "Starting Observers..")
        /*============== COMMUNICATION OBSERVERS ================*/
        /*============== NOTE AUDIO SAVED ===============*/
        noteState.audioPath.observe(this, Observer { newAudioPath ->
            Log.i(logTag,"Audio Path given by NoteManager.")
            if (newAudioPath is String) {

                this@MainActivity.runOnUiThread(Runnable {
                    Log.i(logTag,"Sending to Flutter..")
                    activityChannel.invokeMethod("getNoteAudioPath", newAudioPath)
                    process++
                    checkProcess()
                })
                getTextFromWav(newAudioPath)
            } else {
                Log.i(logTag, "Note Observer received non-string value")
            }
        })
        noteState.makingNote.observe(this, { new ->
            Log.i(logTag, "Making Note: $new")
            makingNote = new
        })
        lifecycleState.wakewordLifecycleEnded.observe(this, { new ->
            Log.i(logTag, "Wakeword Lifecycle Ended: $new")
            activityChannel.invokeMethod("wakewordLifecycleEnded", new)
        })
        bluetoothStateObject.bluetoothStatus.observe(this, { new ->
            run {
                Log.i(logTag, "BluetoothState Change: ${new}");
                bluetoothChannel.invokeMethod("status", new)
            }
        })
    }

    /* Check if both assets have been sent to flutter, and call finalization "FinishNote" */
    fun checkProcess() {
        if (process == 2) {
            process = 0
            noteState.makingNote.postValue(false);
            Log.i(logTag,"Transcript + Audio sent to Flutter, Finalizing note..")
            this@MainActivity.runOnUiThread(java.lang.Runnable {
                activityChannel.invokeMethod("finishNote", null, object : MethodChannel.Result {
                    //@TODO: Your note was added is playing after a new command cycle
                    override fun success(o: Any?) {
                        if (o is String) {
                            speakText(o)
                        } else {
                            Log.i(logTag, "[Channel Callback] Return value wasn't a string. ")
                        }
                    }


                    override fun error(s: String, s1: String?, o2: Any?) {
                        Log.i(logTag, "[Channel Callback ERROR] " + s)
                    }

                    override fun notImplemented() {
                        Log.i(logTag, "[Channel Callback] Function isn't implemented")
                    }
                })
            })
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
            )
        if (EasyPermissions.hasPermissions(this, *perms)) {
            notifyClient("Permissions exist!")
            return true
        } else {
            notifyClient("Requesting permissions")
            val req: PermissionRequest = PermissionRequest.Builder(this, 69, *perms).build()
            EasyPermissions.requestPermissions(req)
            return false
        }
    }

    /* Passes string value directly to the Flutter notfiyClient function */
    fun notifyClient(message: String) {
        this@MainActivity.runOnUiThread(java.lang.Runnable {
            activityChannel.invokeMethod("notifyClient", message)
        })
    }
    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        EasyPermissions.onRequestPermissionsResult(requestCode, permissions, grantResults)
    }

    override fun onPermissionsGranted(requestCode: Int, perms: MutableList<String>) {
        Log.i(logTag,"All permissions granted by user. Code: $requestCode")
    }

    override fun onPermissionsDenied(requestCode: Int, perms: MutableList<String>) {
        Log.i(logTag,"All permissions denied by user. Code: $requestCode")
        //@TODO: Display Error Dialogue
    }
    private fun copyAssetToCacheAndGetFilePath(filename: String): Uri? {

        val cacheFile = File("$cacheDir/$filename")
        if (!cacheFile.exists()) {
            try {
                val iss: InputStream = this.assets.open(filename)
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
        Log.i(logTag,"Loaded asset ${cacheFile.toURI()}")
        Log.i(logTag,"Uri.fromFile asset ${Uri.fromFile(cacheFile)}")
        return Uri.fromFile(cacheFile)
    }
    /*==================== PLAYBACK FUNCTIONS ===================*/
    private var mediaPlayer: MediaPlayer? = MediaPlayer()
    private fun playAudio(uri: Uri){
        mediaPlayer?.setDataSource(uri.path)

        mediaPlayer?.prepare()
    }
    /*========================= LISTENER ===========================*/
    override fun onPlayerError(error: PlaybackException) {
        print("[EXOPLAYER] Error during Playback : $error")
    }

    override fun onPlayerStateChanged(playWhenReady: Boolean, playbackState: Int) {
        Log.i(logTag, "Playback State changed:..")
        when(playbackState) {
            Player.STATE_IDLE -> { Log.i(logTag, "[${Thread.currentThread().name}] Playback finished.") }
            Player.STATE_READY -> { Log.i(logTag, "[${Thread.currentThread().name}] Ready for Playback") }
            Player.STATE_ENDED -> { Log.i(logTag, "[${Thread.currentThread().name}] Finished playing all media.") }
            Player.STATE_BUFFERING -> { Log.i(logTag, "[${Thread.currentThread().name}] Buffering..") }
        }
    }

    override fun onIsPlayingChanged(isPlaying: Boolean) {
        if(isPlaying){
            Log.i(logTag, "Audio is Currently Playing..")
        } else {
            //exoPlayer!!.stop()
            Log.i(logTag, "Audio has stopped playing, releasing resources..")
            if(this.playBleep == -1) {
                Log.i(logTag,"Negative Beep finished.")
                this.playBleep = 0
                Log.i(logTag, "${this.playBleep}")
                startWakeword()
            } else if(this.playBleep == 1) {
                Log.i(logTag,"Positive Beep finished.")
                this.playBleep = 0
                if(noteState.makingNote.value!!){
                    ///PCM
                    noteManager?.start(context.getExternalFilesDir(null)?.absolutePath + "recording_" + (System.currentTimeMillis() / 1000).toString())
                } else {
                    Log.i(logTag,"Listening for Intents..")
                    runOnUiThread { intentRecognizer!!.recognizeOnceAsync() }

                }
            } else if(this.playBleep == 69){
                //PLAYING NOTE DO NOTHING
                Log.i(logTag,"Note finished playing.")
                this.playBleep = 0
            }
        }
    }

    fun onIsBeepFinished(isPlaying: Boolean) {
        if(isPlaying){
            Log.i(logTag, "Audio is Currently Playing..")
        } else {
            //exoPlayer!!.stop()
            Log.i(logTag, "Audio has stopped playing, releasing resources..")
            if(this.playBleep == -1) {
                Log.i(logTag,"Negative Beep finished.")
                this.playBleep = 0
                Log.i(logTag, "${this.playBleep}")
                startWakeword()
            } else if(this.playBleep == 1) {
                Log.i(logTag,"Positive Beep finished.")
                this.playBleep = 0
                Log.i(logTag, "${this.playBleep}")
                if(noteState.makingNote.value!!){
                    val randomName = (System.currentTimeMillis() / 1000).toString()
                    Log.i(logTag,"Spooling NoteManager for Recording to filename: $randomName")
                    noteManager!!.start("${context.getExternalFilesDir(null)?.absolutePath}${File.separator}recording_${randomName}")
                } else {
                    Log.i(logTag,"Listening for Intents..")
                    intentRecognizer!!.recognizeOnceAsync()
                }
            } else if(this.playBleep == 69){
                //PLAYING NOTE DO NOTHING
                Log.i(logTag,"Note finished playing.")
                this.playBleep = 0
                Log.i(logTag, "${this.playBleep}")
            }
        }
    }


   override fun onPlaybackStateChanged(playbackState: Int) {
        Log.i(logTag, "Playback State changed:..")
        when(playbackState) {
            Player.STATE_IDLE -> { Log.i(logTag, "[${Thread.currentThread().name}] Playback finished.") }
            Player.STATE_READY -> { Log.i(logTag, "[${Thread.currentThread().name}] Ready for Playback") }
            Player.STATE_ENDED -> { Log.i(logTag, "[${Thread.currentThread().name}] Finished playing all media.") }
            Player.STATE_BUFFERING -> { Log.i(logTag, "[${Thread.currentThread().name}] Buffering..") }
        }
    }

    override fun onSpeechDetected() {
        Log.i(logTag,"Speech detected!")
    }

    override fun onNoiseDetected() {
        Log.i(logTag,"Noise detected! Stopping..")
        noteManager?.stop()
    }
}

