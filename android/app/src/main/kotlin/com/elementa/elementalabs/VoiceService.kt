package com.elementa.elementalabs

import android.app.*
import android.content.Intent
import android.media.AudioManager
import android.media.MediaPlayer
import android.media.ToneGenerator
import android.net.Uri
import android.os.*
import android.util.Log
import androidx.core.app.NotificationCompat
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlinx.coroutines.runBlocking
import java.io.File
import java.io.FileOutputStream
import java.io.InputStream
import java.util.concurrent.Future
/*=========== MAIN DEPS ========*/
import androidx.lifecycle.Observer
import com.google.android.exoplayer2.MediaItem
import com.google.android.exoplayer2.PlaybackException
import com.google.android.exoplayer2.Player
import com.google.android.exoplayer2.SimpleExoPlayer
import com.microsoft.cognitiveservices.speech.*
import com.microsoft.cognitiveservices.speech.intent.IntentRecognitionEventArgs
import com.microsoft.cognitiveservices.speech.intent.IntentRecognitionResult
import com.microsoft.cognitiveservices.speech.intent.IntentRecognizer
import com.microsoft.cognitiveservices.speech.intent.LanguageUnderstandingModel
import com.microsoft.cognitiveservices.speech.audio.AudioConfig
import android.os.PowerManager;
import android.content.Context;
import android.net.wifi.WifiManager;
import com.microsoft.cognitiveservices.speech.PropertyId
import android.accessibilityservice.AccessibilityService
import android.service.voice.VoiceInteractionService
import android.view.accessibility.AccessibilityEvent


class VoiceService : VoiceInteractionService(), Player.Listener, VoiceRecorder.Listener {
    inner class MyBinder : Binder() {
        // Return this instance of Voice Service so MainActivity can call public methods
        val service: VoiceService
            get() = this@VoiceService
    }

    protected var mWakeLock: PowerManager.WakeLock? = null
    protected var wifiLock: WifiManager.WifiLock? = null
    private var microphoneStream : MicrophoneStream? = null
    /*===================== SERVICE MANAGEMENT ====================*/
    /*=================== GOOGLE           =======================*/
    private var exoPlayer: SimpleExoPlayer? = null
    private var playbackPosition: Long = 0
    /*================= AZURE SDK ====================*/
    private var synthesizer: SpeechSynthesizer? = null
    private var noteRecognizer: SpeechRecognizer? = null
    private var intentRecognizer: IntentRecognizer? = null
    val intentModel = LanguageUnderstandingModel.fromAppId("e76c5d71-abeb-4968-ac13-f92471a2a127")
    var listeningForIntents: Boolean = false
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
    private var isWakewordActive: Boolean = false
    private var wakewordWaiting : Boolean = false
    /*===================== BEEP TONES ==================*/
    var positiveTone: ToneGenerator = ToneGenerator(AudioManager.STREAM_ALARM, 50)
    var negativeTone: ToneGenerator = ToneGenerator(AudioManager.STREAM_ALARM, 50)
    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        super.onStartCommand(intent, flags, startId)
        startForeground(1,notificationToDisplayServiceInfor())
        Log.i(logTag, "SERVICE START COMMAND")
        return START_NOT_STICKY;
    }
    override fun onRebind(intent: Intent?) {
        super.onRebind(intent)
        Log.i(logTag, "SERVICE REBIND")
    }



    override fun onDestroy() {
        super.onDestroy()
        Log.i(logTag, "SERVICE DESTROYED..")
    }

    /**
     * Return the communication channel to the service.  May return null if
     * clients can not bind to the service.  The returned
     * [android.os.IBinder] is usually for a complex interface
     * that has been [described using
 * aidl]({@docRoot}guide/components/aidl.html).
     *
     *
     * *Note that unlike other application components, calls on to the
     * IBinder interface returned here may not happen on the main thread
     * of the process*.  More information about the main thread can be found in
     * [Processes and
 * Threads]({@docRoot}guide/topics/fundamentals/processes-and-threads.html).
     *
     * @param intent The Intent that was used to bind to this service,
     * as given to [ Context.bindService][android.content.Context.bindService].  Note that any extras that were included with
     * the Intent at that point will *not* be seen here.
     *
     * @return Return an IBinder through which clients can call on to the
     * service.
     */
    override fun onBind(intent: Intent?): IBinder? {
        return null
    }

    private fun createMicrophoneStream() : MicrophoneStream? {
        if(microphoneStream != null){
            microphoneStream!!.close()
            microphoneStream = null
        }
        microphoneStream = MicrophoneStream()
        microphoneStream!!.initMic()
        return microphoneStream
    }
    var dir: File? = null
    override fun onCreate() {
        super.onCreate()
        //@TODO: Maybe recreate stream every new azure object
        dir = applicationContext.getExternalFilesDir(null)
        microphoneStream = createMicrophoneStream()
        //audioConfiguration?.impl.
        Log.i(logTag, "SERVICE CREATED")
        val pm : PowerManager = getSystemService(Context.POWER_SERVICE) as PowerManager;
        this.mWakeLock = pm.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "elementa:wakelock");
        this.mWakeLock?.acquire(10*60*1000L);
        wifiLock = (getSystemService(Context.WIFI_SERVICE) as WifiManager)
            .createWifiLock(WifiManager.WIFI_MODE_FULL_HIGH_PERF, "elementa:wifilock")

        wifiLock?.acquire()
        /*============ MAIN INITILIAZATION ===============*/
        Log.i(logTag,"Configuring Azure Subcription..")
        speechConfig = SpeechConfig.fromSubscription("8a490f415de745bd86b0ba8edb8b1e6e", "westeurope")
        speechConfigNLU = SpeechConfig.fromSubscription("580ca395d1d84ed09b6a2ea92b942bf3", "westeurope")
        val logFile = File(dir, "logfile_speech.txt")
        speechConfig?.setProperty(PropertyId.Speech_LogFilename, logFile.absolutePath)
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
        speechConfig!!.enableAudioLogging()
        Log.i(logTag, "Creating Note Manager..")
        noteManager = RecordAudio.instance
        Log.i(logTag, "Instantiating Note Manager...")
        if(microphoneStream != null) {
            noteManager!!.onCreate(this.applicationContext, microphoneStream!!)
        } else {
            Log.e(logTag, "[ERROR] Note Manager could not be created as Microphone Stream was null. Attempting fresh reini")
            noteManager!!.onCreate(this.applicationContext, createMicrophoneStream()!!)
        }
        Log.i(logTag, "Note Manager has been instantiated!")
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
                Log.i(logTag, "[MAIN ACTIVITY] Voice Interaction Lifecycle start invocation")
                togglePipeline(true)
            } else if (call.method == "startSpokestack") {
                togglePipeline(true)
            }
            else if (call.method == "overrideWakeword") {
                wakewordActivated()
            } else if (call.method == "closeSpokestack") {
                togglePipeline(false)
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
        startObservers()
    }
    //@TODO: Future memory management improvement ==> Remove wakeword recognizer and use intent recognizer to retrieve keyword functions
    private fun refreshAudioSetup(){
        initializeAudioConfig()
        initializeWakewordRecognizer()
        initializeIntentRecognizer()
        noteManager?.setMicrophoneStream(microphoneStream!!)
    }
    private fun initializeAudioConfig(){
        Log.i(logTag,"Configuring Audio Configuration..")
        audioConfiguration = AudioConfig.fromStreamInput(microphoneStream)
        val logFile = File(dir, "logfile_audio.txt")
        audioConfiguration?.setProperty(PropertyId.Speech_LogFilename, logFile.absolutePath)
        audioConfiguration!!.setProperty(PropertyId.SpeechServiceConnection_EnableAudioLogging, "true")

    }
    private fun initializeWakewordRecognizer(){
        Log.i(logTag,"Initializing the Wakeword Recognizer..")
        wakewordRecognizer = KeywordRecognizer(audioConfiguration)

        Log.i(logTag,"Attaching Recognition Event Listener to Wakeword Recognizer..")

        wakewordRecognizer!!.recognized.addEventListener { s, e -> this.wakewordActivated() }
        wakewordRecognizer!!.canceled.addEventListener { s, e -> this.wakewordCancelled() }
    }
    private fun initializeIntentRecognizer(){
        Log.i(logTag,"Initializing Intent Recognizer..")
        intentRecognizer = IntentRecognizer(speechConfigNLU, audioConfiguration)
        Log.i(logTag,"Attaching Recognition Event Listener to Intent Recognizer..")
        intentRecognizer!!.recognized.addEventListener { s, e -> handleIntentRecognized(s, e) }
        intentRecognizer!!.addIntent("Test", "test")
        intentRecognizer!!.addIntent(intentModel,"makeANote","makeANote")
        intentRecognizer!!.addIntent(intentModel,"makeAStepNote", "makeAStepNote")
        intentRecognizer!!.addIntent(intentModel,"startProtocol",  "startProtocol")
        intentRecognizer!!.addIntent(intentModel,"next",  "next")
        intentRecognizer!!.addIntent(intentModel,"previous",  "previous")
        intentRecognizer!!.addIntent(intentModel,"jump", "jump")
        intentRecognizer!!.addIntent(intentModel, "repeat", "repeat")
        intentRecognizer!!.addIntent(intentModel, "setTimer", "setTimer")
        intentRecognizer!!.addIntent(intentModel, "help", "help")
    }
    private fun notificationToDisplayServiceInfor(): Notification {
        createNotificationChannel()
        val notificationIntent = Intent(this, MainActivity::class.java)
        val pendingIntent = PendingIntent.getActivity(
            this,
            0, notificationIntent, 0
        )
        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("Elementa Voice Service")
            .setContentText("Interact with your experiments")
            .setSmallIcon(R.drawable.ic_launcher_foreground)
            .setContentIntent(pendingIntent)
            .build()
    }

    private val CHANNEL_ID = "VoiceServiceChannel"
    private fun createNotificationChannel() {
        val serviceChannel = NotificationChannel(
            CHANNEL_ID,
            "Voice Service Channel",
            NotificationManager.IMPORTANCE_DEFAULT
        )
        val manager = getSystemService(
            NotificationManager::class.java
        )
        manager.createNotificationChannel(serviceChannel)
    }
    /*=============== MAIN SERVICE COMPONENTS =============*/
    var pipelineState = false
    /*==================== OBSERVER PATTERN   ================================*/
    /* Recieve notifications when system wishes to pause*/
    private fun togglePipeline(pipelineToggle: Boolean) {
        if(pipelineToggle != pipelineState ) {
            pipelineState = pipelineToggle
            if (pipelineToggle) {
                Log.i(logTag,"Flutter invoked Start Voice Interaction Lifecycle")
                wakewordWaiting = true
                createMicrophoneStream()
            } else {
                Log.i(logTag,"Flutter invoked KILL Voice Interaction Lifecycle")
                releaseAzure()
            }
        } else {
            Log.e(logTag, "[LOGICAL ERROR] Flutter tried to invoke lifecycle break")
        }
    }
    /*===================== OBSERVER PATTERNS ===========================*/

    private fun startObservers() {
        Log.i(logTag, "Starting Observers..")
        /*============== THREAD COMMUNICATION OBSERVERS ================*/
        val microphoneObserver = Observer<Boolean> { newMicState ->
            run {
                Log.i(logTag, "Microphone State: $newMicState")
                if (newMicState) {
                    //RecordAudio object is ready, attach new Recognizers
                    refreshAudioSetup()
                    //Restart lifecycle
                    Log.i(logTag, "[VOICE SERVICE] Restarting Voice Interaction lifecycle..")
                    if(listeningForIntents){
                        listeningForIntents = false
                        Log.i(logTag,"Listening for Intents..")
                        intentRecognizer!!.recognizeOnceAsync()
                    } else if(wakewordWaiting) {
                        wakewordWaiting = false
                        Log.i(logTag, "Listening for Wakeword..")
                        wakewordRecognizer!!.recognizeOnceAsync(wakewordModel)
                    }
                }
            }
        }
        microphoneReady.observeForever(microphoneObserver)
        /*============== NOTE AUDIO SAVED ===============*/
        val audioPath_Observer = Observer<String?> { newAudioPath ->
            Log.i(logTag,"Audio Path given by NoteManager.")
            if (newAudioPath is String) {

                runOnUiThread({
                    Log.i(logTag, "Sending to Flutter..")
                    activityChannel.invokeMethod("getNoteAudioPath", newAudioPath)
                    process++
                    checkProcess()
                })
                getTextFromWav(newAudioPath)
            } else {
                Log.i(logTag, "Note Observer received non-string value")
            }
        }
        noteState.audioPath.observeForever(audioPath_Observer)
        val makingNote_Observer =  Observer<Boolean?> { new ->
            Log.i(logTag, "Making Note: $new")
            makingNote = new
        }
        noteState.makingNote.observeForever(makingNote_Observer)
        val bluetooth_Observer = Observer<String?> { new ->
            run {
                Log.i(logTag, "BluetoothState Change: ${new}");
                bluetoothChannel.invokeMethod("status", new)
            }
        }
        bluetoothStateObject.bluetoothStatus.observeForever(bluetooth_Observer)
    }

    /* Check if both assets have been sent to flutter, and call finalization "FinishNote" */
    fun checkProcess() {
        if (process == 2) {
            process = 0
            noteState.makingNote.postValue(false);
            Log.i(logTag,"Transcript + Audio sent to Flutter, Finalizing note..")
            runOnUiThread(java.lang.Runnable {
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

    /*==================================  WAKEWORD HANDLER   ======================================*/
    private fun releaseAzure() {
        Log.i(logTag, "User exiting experiment")
        try {
            Log.i(logTag, "Stopping wakeword resources.")
            wakewordRecognizer?.close()
            Log.i(logTag, "Releasing Azure Resources..")
            intentRecognizer?.close()

        } catch (error: Error) {
            Log.i(logTag, "Error during release of Azure resources..: " + error.localizedMessage!!)
        }
    }
    /*==================== WAKEWORD HANDLER   ================================*/

    fun wakewordActivated() {
        Log.i(logTag,"Wakeword was recognized..")
        isWakewordActive = false;
        Log.i(logTag, "[VOICE SERVICE] Closing Wakeword Recogninizer..")
        //wakewordRecognizer?.close()
        speakText("How can I help?")
    }
    fun wakewordCancelled() {
        Log.i(logTag, "Wakeword was cancelled.")
        notifyClient("Wakeword cancelled.")
        isWakewordActive = false;
    }
    private fun startWakeword() {
        if(!isWakewordActive){
            if(microphoneReady.value == true) {
                isWakewordActive = true
                wakewordWaiting = false
                try {
                    Log.i(logTag, "[Voice Service] Attempting to launch Wakeword Recognizer..")
                    wakewordRecognizer!!.recognizeOnceAsync(wakewordModel)
                } catch (error: Error) {
                    Log.i(logTag, "Error during startWakeword: ${error.localizedMessage}")
                }
            } else {
                wakewordWaiting = true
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

            val task: Future<SpeechRecognitionResult> = noteRecognizer!!.recognizeOnceAsync()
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
            runOnUiThread(java.lang.Runnable {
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
       // runOnUiThread({
            synthesizer = SpeechSynthesizer(speechConfig)
            Log.i(logTag, "Attaching Completion Event Listener to Synthesizer..")
            synthesizer!!.SynthesisCompleted.addEventListener { s, e ->
                synthesisCompletedEventHandler(s, e)
            }
            //android.os.Process.setThreadPriority(android.os.Process.THREAD_PRIORITY_AUDIO);
            Log.i(logTag, "[${Thread.currentThread().name}] Speaking: $s")
            synthesizer?.SpeakText(s)
       // })

    }

    var playBleep = 0
    var currentSpeech = ""
    private fun synthesisCompletedEventHandler(sender: Any, results: SpeechSynthesisEventArgs) {
        Log.i(logTag,"TTS Finished speaking: $currentSpeech.")
        lastSpoken = currentSpeech
        Log.i(logTag,"Attempting to call 'close()' on synthesizer")
        synthesizer?.close()
        //synthesizer?.StopSpeakingAsync()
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
                }
                lastSpoken = ""
                return
            }
            else -> {
                Log.i(logTag, "[VOICE SERVICE] Voice Command lifecycle ended. Restarting..")
                wakewordWaiting = true
                createMicrophoneStream()
            }
        }

    }
    /*==================== INTENT RECOGNITION ===============================*/
    fun handleIntentRecognized(sender: Any, e: IntentRecognitionEventArgs) {
        val result: IntentRecognitionResult = e.result
        var jsonResult = e.result.getProperties().getProperty(PropertyId.LanguageUnderstandingServiceResponse_JsonResult);
        Log.i(logTag, "Intent Recognition received: ${e.result.intentId}")
        //runOnUiThread(java.lang.Runnable {
            if(result.intentId!! == "test"){
                Log.i(logTag,"[INTENT] Test")
                speakText("This is a test, it is supposed to be relatively long to catch any buffer overflows or limits in transcription. The speech service should be able to interact with the phone on sleep as we have acquired a wake lock. This should be enough for now I guess, I'm not sure how long that ladies speech was. I think it was almost as long as I've been talking by now. So I'll stop talking. I love dicks.")
            } else if (result.intentId!! == "makeANote") {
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
        //}) //End of UI Thread
       // intentRecognizer!!.close()
    } //End of Classify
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
                Log.i(logTag,"[voice service] LIFECYCLE RESTARTING..")
                wakewordWaiting = true
                createMicrophoneStream()
            } else if(this.playBleep == 1) {
                Log.i(logTag,"Positive Beep finished.")
                this.playBleep = 0
                Log.i(logTag, "${this.playBleep}")
                if(noteState.makingNote.value!!){
                    val randomName = (System.currentTimeMillis() / 1000).toString()
                    Log.i(logTag,"Spooling NoteManager for Recording to filename: $randomName")
                    //@TODO: confirm getApplicationContext usage when app is closed
                    noteManager!!.start("${getApplicationContext().getExternalFilesDir(null)?.absolutePath}${File.separator}recording_${randomName}")
                } else {
                    listeningForIntents = true
                    createMicrophoneStream()
                    Log.i(logTag,"creating new microphone stream")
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
    private fun runOnUiThread(runnable: Runnable) {
        Handler(Looper.getMainLooper()).post(runnable)
    }
    /* Passes string value directly to the Flutter notfiyClient function */
    fun notifyClient(message: String) {
        runOnUiThread(java.lang.Runnable {
            activityChannel.invokeMethod("notifyClient", message)
        })
    }
}