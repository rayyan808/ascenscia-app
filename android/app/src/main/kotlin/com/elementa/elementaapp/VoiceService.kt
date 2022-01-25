package com.elementa.elementaapp

import android.app.*
import android.content.Intent
import android.media.AudioManager
import android.media.MediaPlayer
import android.media.ToneGenerator
import android.net.Uri
import android.os.*
import android.util.Log
import androidx.core.app.NotificationCompat
import com.google.gson.Gson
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
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.net.wifi.WifiManager;
import com.microsoft.cognitiveservices.speech.PropertyId
import android.service.voice.VoiceInteractionService
import io.flutter.plugin.common.FlutterException
import io.flutter.plugin.common.JSONUtil
import io.flutter.plugin.common.MethodChannel
import io.sentry.GsonSerializer
import org.json.JSONArray
import org.json.JSONObject
import org.json.JSONTokener


class VoiceService : VoiceInteractionService(), Player.Listener, VoiceRecorder.Listener {
    inner class MyBinder : Binder() {
        // Return this instance of Voice Service so MainActivity can call public methods
        val service: VoiceService
            get() = this@VoiceService
    }
    private var pendingNotes: Array<NoteObject> = emptyArray()
    private var currentNote: NoteObject = NoteObject()
    private var experimentObject: ExperimentObject = ExperimentObject()
    private var jsonTokenizer: JSONTokener? = null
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
    private var sourceLanguageConfig : SourceLanguageConfig? = null
    /*=============== ELEMENTA =======================*/
    private var noteManager : RecordAudio? = null
    private var noteQuery = false
    private var makingNote = false
    private var process = 0
    private var errorMessages = setOf<String>("Sorry I didn't get that", "You can't make a step note until you start the protocol.", "I can't recognize this number.", "I can't find a step with this number", "This experiment doesn't have a protocol", "There are no steps before this one.", "There are no steps after this one.",
        "Sorry I didn't get that")
    private var positivePhrases : Set<String> =
        setOf("How can I help?", "What is your note?", "What is your step note?")
    private var negativePhrases : Set<String> = setOf("Sorry I didn't get that", "Starting timer", "Processing your note")
    private var nuetralPhrases: Set<String> = setOf("Your note was added","Your timer has ended")
    private var lastSpoken = ""
    private val logTag = javaClass.simpleName
    private var positiveBeep: MediaItem? = null
    private var negativeBeep: MediaItem? = null
    private var isWakewordActive: Boolean = false
    private var wakewordWaiting : Boolean = false
    private var isIntentActive : Boolean = false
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
        Log.i(logTag, "[VOICE SERVICE] Voice Service is now RE-BINDED to MainActivity")
    }
    override fun onDestroy() {
        super.onDestroy()
        Log.i(logTag, "SERVICE DESTROYED..")
    }

    override fun onBind(intent: Intent?): IBinder? {
        Log.i(logTag, "[VOICE SERVICE] Voice service is now BOUND to MainActivity")
        return MyBinder()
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
        /*=============================== PLATFORM CHANNEL API ========================*/
        platformChannel.setMethodCallHandler {
            // Note: this method is invoked on the main thread.
                call, result ->
                if(call.method == "isInternetAvailable"){
                    result.success(isOnline(this.applicationContext))
                } else {
                Log.i(logTag, "Method not implemented")
                result.notImplemented()
            }
        }
        /*============================== ACTIVITY CHANNEL API ==========================*/
        activityChannel.setMethodCallHandler {
            // Note: this method is invoked on the main thread.
                call, result ->
            if(call.method == "isInternetAvailable"){
                result.success(isOnline(applicationContext))
            }
            else if (call.method == "loadState") {
                Log.i(logTag, "[MAIN ACTIVITY] LOADING STATE MODEL...")
                Log.i(logTag, "JSON RECEIVED: ${call.arguments!!}")
                jsonTokenizer = JSONTokener(call.arguments as String?)
                experimentJSON = jsonTokenizer?.nextValue() as JSONObject
                experimentObject.selectedStep = experimentJSON!!.getInt("selectedStep")
                experimentObject.didModifyExperiment = experimentJSON!!.getBoolean("didModifyExperiment")
                val protocolArray = experimentJSON!!.getJSONArray("protocols")
                var str = ""
                //Reset Notes List
                experimentObject.pendingNotes = arrayOf()
                //Reset Protocol List
                experimentObject.protocols = arrayOf()
                experimentObject.protocolCount = protocolArray.length()
                for (i in 0 until protocolArray.length()) {
                    str = protocolArray.getJSONObject(i).getString("description")
                    Log.i(logTag, "[LOAD EXPERIMENT] Protocol found: $str")
                    experimentObject.protocols = experimentObject.protocols.plusElement(str)
                }
                
                Log.i(logTag, "index: ${experimentObject.selectedStep} protocols = ${experimentObject.protocols} notes = ${experimentObject.protocolCount}")

            } else if (call.method == "startVoiceAssistant") {
                Log.i(logTag, "[MAIN ACTIVITY] Voice Interaction Lifecycle start invocation")
               /// if(isInternetAvailable()) {
                    togglePipeline(true)
             //   }
            }
            else if(call.method == "setLanguage"){
                val str = call.arguments as String
                Log.i(logTag,"[Voice Service] The language was set on $str")
                sourceLanguageConfig = SourceLanguageConfig.fromLanguage(str)
            }
            else if(call.method == "transcribeNote"){
                val str = call.arguments as String
                Log.i(logTag,"[Voice Service] Transcribing Note: $str")
                getTextFromWav(str)
            }
            else if(call.method == "releaseAzure"){
                releaseAzure()
            }
            else if (call.method == "overrideWakeword") {
                if(isOnline(applicationContext)) {
                    wakewordActivated()
                }
            } else if (call.method == "stopVoiceAssistant") {
                Log.i(logTag, "[MAIN ACTIVITY] Voice Interaction Lifecycle end invocation")
                togglePipeline(false)
                // SHOULD WE ADD RELEASE AZURE HERE?
            } else if (call.method == "TTS") {
                val transcript = call.arguments
                speakText(transcript.toString())
            } else {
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
    fun toggleUIAttachement(bool : Boolean){
        attachedToUI = bool
    }
    fun updateState(){
        activityChannel.invokeMethod("updateState", Gson().toJson(experimentObject))
        experimentObject.pendingNoteCount = 0
        experimentObject.pendingNotes = arrayOf()
    }
    fun didModifyExperiment() : Boolean {
        return experimentObject.didModifyExperiment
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
        wakewordRecognizer!!.canceled.addEventListener { s, e -> this.wakewordCancelled(e) }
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
        intentRecognizer!!.addIntent(intentModel, "secretSalsa", "secretSalsa")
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
            .setSmallIcon(R.mipmap.ic_launcher)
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
                        updateSpinnerUI(false)
                        wakewordWaiting = false
                        Log.i(logTag, "Listening for Wakeword..")
                        wakewordRecognizer!!.recognizeOnceAsync(wakewordModel)
                    }
                }
            }
        }
        microphoneReady.observeForever(microphoneObserver)
        /*============== NOTE RECORDED TO BUFFER ===========*/
        val noteRecorded_Observer = Observer<Boolean> { noteRecorded ->
            Log.i(logTag,"Note recorded to BUFFER..Processing Note..")
            if (noteRecorded == true) {
                speakText("Processing your note")
                noteState.recorded.postValue(false)
            }
        }
        noteState.recorded.observeForever(noteRecorded_Observer)
        /*============== NOTE AUDIO SAVED ===============*/
        val audioPath_Observer = Observer<String?> { newAudioPath ->
            Log.i(logTag,"Audio Path given by NoteManager.")
            if (newAudioPath is String) {
                currentNote.audioFile = newAudioPath
                addNote()
               // getTextFromWav(newAudioPath)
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

    /* Once the note object has been constructed with audio file path, it can be added to the notes stream (UI or Background Object) */
    fun addNote() {
            noteState.makingNote.postValue(false);
            experimentObject.didModifyExperiment = true

        if(currentNote.isStepNote) {
            currentNote.id = experimentObject.selectedStep
            currentNote.stepNumber = experimentObject.selectedStep
        }
            if(attachedToUI){
                updateNotesUI()
                //@TODO: Get a confirmation from UI, if no confirmation then add to experimentObject for later pushing.
            } else {
                Log.i(logTag, "Transcript + Audio assigned to currentNote, appending currentNote to pendingNotes")
                experimentObject.pendingNotes = experimentObject.pendingNotes.plus(currentNote)
            }
            //@TODO: Check if resetting currentNote values is necessary
    }

    /*==================================  WAKEWORD HANDLER   ======================================*/
    private fun releaseAzure() {
        Log.i(logTag, "User exiting experiment")
        try {
            Log.i(logTag, "Stopping and Closing Azure Wakeword resources.")
            wakewordRecognizer?.stopRecognitionAsync()
            wakewordRecognizer?.close()
            Log.i(logTag, "Stopping and Closing Azure Intent Resources..")

            intentRecognizer?.close()

        } catch (error: Error) {
            Log.i(logTag, "Error during release of Azure resources..: " + error.localizedMessage!!)
        }
    }
    /*==================== WAKEWORD HANDLER   ================================*/
    private fun isOnline(context: Context): Boolean {
        val connectivityManager =
            context.getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
        val capabilities =
            connectivityManager.getNetworkCapabilities(connectivityManager.activeNetwork)
        if (capabilities != null) {
            if (capabilities.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR)) {
                Log.i("Internet", "NetworkCapabilities.TRANSPORT_CELLULAR")
                return true
            } else if (capabilities.hasTransport(NetworkCapabilities.TRANSPORT_WIFI)) {
                Log.i("Internet", "NetworkCapabilities.TRANSPORT_WIFI")
                return true
            } else if (capabilities.hasTransport(NetworkCapabilities.TRANSPORT_ETHERNET)) {
                Log.i("Internet", "NetworkCapabilities.TRANSPORT_ETHERNET")
                return true
            }
        } else {
            Log.i("Internet", "Capabilities was null!")
        } 
        return false
    }
    fun wakewordActivated() {
        Log.i(logTag,"Wakeword was recognized..")
        if(isOnline(applicationContext)) {
            isWakewordActive = false;
            Log.i(logTag, "[VOICE SERVICE] Closing Wakeword Recogninizer..")
            updateSpinnerUI(true)
            speakText("How can I help?")
        } else {
            sendInternetToFlutter(isOnline(applicationContext));
            updateSpinnerUI(false);
        }
    }
    fun wakewordCancelled(event: SpeechRecognitionCanceledEventArgs) {
        Log.i(logTag, "Wakeword was cancelled. ${event.reason} ${event.errorDetails} ${event.errorCode} Re-starting..")
        isWakewordActive = false; wakewordWaiting = true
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
        var currentNoteTranscriptConcat : String = ""
        val audioConfig: AudioConfig = AudioConfig.fromWavFileInput(audioPath)
        Log.i(logTag, "[Voice Service] the lan in the gettextfrom wav is ${sourceLanguageConfig}}")
        try {
            Log.i(logTag,"Transcribing Note Audio File @ $audioPath..")
            val noteRecognizer = SpeechRecognizer(speechConfig!!, sourceLanguageConfig, audioConfig)
            noteRecognizer.recognized.addEventListener { _, e ->
                currentNoteTranscriptConcat += e.result.text
                Log.i(logTag, "[Voice Service] [NOTE TRANSCRIPT] Detected: ${e.result.text}")
            }
            noteRecognizer.speechEndDetected.addEventListener { _, _ ->
                Log.i(logTag, "Speech end has been detected. Total concat: $currentNoteTranscriptConcat")
                Log.i(logTag, "[NOTE OBJECT] Appending new transcript to description..")
                Log.i(logTag, "[NOTE OBJECT] Calling Update Transcript...")
                val arguments: HashMap<String, Any> = HashMap()
                arguments["description"] = currentNoteTranscriptConcat
                arguments["audioFile"] = audioPath
                runOnUiThread {
                    activityChannel.invokeMethod("updateTranscript", arguments)
                }
             }
            noteRecognizer.speechStartDetected.addEventListener { _, _ ->  Log.i(logTag, "[Voice Service] Speech started. ") }
            noteRecognizer.startContinuousRecognitionAsync()
           /* assert(task != null)
            val noteText = task.get()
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
                else -> {   Log.i(logTag,"?????????????????")}
            }*/
        } catch(error: Error) {
            Log.i(logTag,"[AzureManager:getText] Runtime Error: " + error.localizedMessage)
        }
    }

    /* Callback function from WAV Azure ASR
     * Notifies all observers of Note Transcript Completion.*/
    private fun handleNoteASRResult(e: RecognitionEventArgs) {

            //let obj = result.text?.propertyListFromStringsFileFormat()
            //Log.i(logTag,"Debug for confidence: \n")
            //Log.i(logTag,String(data: try! JSONSerialization.data(withJSONObject: obj, options: .prettyPrinted), encoding: .utf8 )!)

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
            Log.i(logTag, "Attaching Completion Event Listener to Synthesizer..")
            synthesizer!!.SynthesisCompleted.addEventListener { s, e ->
                synthesisCompletedEventHandler(s, e)
            }
            //android.os.Process.setThreadPriority(android.os.Process.THREAD_PRIORITY_AUDIO);
            Log.i(logTag, "[${Thread.currentThread().name}] Speaking: $s")
            synthesizer?.SpeakText(s)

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
            nuetralPhrases.contains(lastSpoken) -> {
                Log.i(logTag,"Nuetral phrase was spoken. Lifecycle unaffected")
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
        print(jsonResult)
        //runOnUiThread(java.lang.Runnable {
            if(result.intentId!!  == "secretSalsa"){
                Log.i(logTag,"[INTENT] Easter egg")
                speakText("Everybody say way hoe. way hoe")
            }
            else if(result.intentId!!  == "test"){
                Log.i(logTag,"[INTENT] Test")
                speakText("This is a test, it is supposed to be relatively long to catch any buffer overflows or limits in transcription. The speech service should be able to interact with the phone on sleep as we have acquired a wake lock. This should be enough for now I guess, I'm not sure how long that ladies speech was. I think it was almost as long as I've been talking by now. So I'll stop talking.")
            } else if (result.intentId!! == "makeANote") {
                Log.i(logTag,"[INTENT] Make a Note")
                noteState.makingNote.postValue(true)
                currentNote = NoteObject()
                experimentObject.pendingNoteCount++
                speakText("What is your note?")
            } else if (result.intentId!! == "startProtocol") {
                if(experimentObject.protocolCount > 0) {
                    Log.i(logTag, "[DEBUG] Invoking Start Protocol (index =0, modified=true, speak=protocols[0]")
                    experimentObject.selectedStep = 0
                    //activityChannel.invokeMethod("selectedIndex", experimentObject.selectedStep) //Update UI
                    experimentObject.didModifyExperiment = true
                    experimentObject.experimentStarted = true
                    speakText(experimentObject.protocols[0])

                    updateUI()
                } else {
                    Log.i(logTag, "[DEBUG] Invoking Start Protocol (no protocols found)")
                    speakText("This experiment doesn't have a protocol.")
                }
            } else if (result.intentId!! == "makeAStepNote") {
                if(experimentObject.selectedStep <0){
                    speakText("You can't make a step note until you start the protocol.")
                } else {
                    currentNote = NoteObject()
                    currentNote.isStepNote = true
                    currentNote.stepNumber = experimentObject.selectedStep
                    experimentObject.pendingNoteCount++
                    speakText("What is your step note?")
                    Log.i(logTag, "[INTENT] Record a (Step) Note")
                    noteState.makingNote.postValue(true)
                    noteState.startRecording = true
                }
            } else if (result.intentId!! == "next") {
                if(experimentObject.selectedStep < 0){
                    speakText("You did not start the protocol yet.")
                }else if(experimentObject.selectedStep > experimentObject.protocolCount-1){
                    speakText("There are no steps after this one.")
                } else {
                    Log.i(logTag, "[INTENT] Performing next intent..")
                    experimentObject.didModifyExperiment = true
                    experimentObject.selectedStep++;
                    updateUI()
                    speakText(experimentObject.protocols[experimentObject.selectedStep])
                    //activityChannel.invokeMethod("selectedIndex", experimentObject.selectedStep) //Update UI
                }
            } else if (result.intentId!! == "previous") {
                if(experimentObject.selectedStep < 0){
                    speakText("You did not start the protocol yet.")
                }else if(experimentObject.selectedStep == 0){
                    speakText("There are no steps before this one.")
                } else {
                    experimentObject.didModifyExperiment = true
                    experimentObject.selectedStep--;
                    updateUI()
                    speakText(experimentObject.protocols[experimentObject.selectedStep])
                    //activityChannel.invokeMethod("selectedIndex", experimentObject.selectedStep) //Update UI //@TODO: Create updateUI function that is toggled when UI active ONLY
                }
            } else if (result.intentId!! == "repeat") {
                if(experimentObject.selectedStep < 0){
                    speakText("You did not start the protocol yet.")
                } else {
                    updateUI()
                    speakText(experimentObject.protocols[experimentObject.selectedStep])
                }
            } else if (result.intentId!! == "help") {
                speakText("I can help you in a lot of ways.. First you have to start your experiment by saying Start Protocol" +
                    "Navigate your protocol with the commands Next Previous and Repeat..." +
                    "You can also jump to a step by saying Jump to.. followed by the step you want to navigate to" +
                    " Make notes by saying Make a note... or Make a note on a certain step by saying" +
                    "Make a step note.. You can always check the help section, which is on the top right of this screen." +
                    "I hope you have a wonderful experiment!")
            } else if (result.intentId!! == "jump") {
                if(experimentObject.selectedStep == -1){
                    speakText("You did not start the protocol yet.")
                } else {
                    val x = extractIntentResultValue(jsonResult)?.minus(1)
                    if (x != null) {
                        if(x > -1 && x < experimentObject.protocolCount) {
                            experimentObject.selectedStep = x
                            experimentObject.didModifyExperiment = true
                            updateUI()
                            speakText(experimentObject.protocols[experimentObject.selectedStep])
                        } else {
                            speakText("Invalid step number")
                        }
                    } else {
                        speakText("Sorry I didn't catch the step number")
                    }
                }

            } else if (result.intentId!! == "setTimer") {
                val timeInMinutes = extractIntentResultValue(jsonResult)
                if(timeInMinutes != null) {
                    speakText("Starting timer for $timeInMinutes minutes")
                    val timeInMs = timeInMinutes * 60 * 1000
                    Log.i(logTag, "[Set Timer Intent] Setting timer for ${timeInMs.toLong()} (ms)")
                    runOnUiThread {
                        object : CountDownTimer(timeInMs.toLong(), 1000) {

                            override fun onTick(millisUntilFinished: Long) {
                                Log.i(
                                    logTag,
                                    "[Set Timer Intent] Time left: $millisUntilFinished (ms)"
                                )
                            }

                            override fun onFinish() {
                                Log.i(logTag, "[Set Timer Intent] Time ended.")
                                speakText("Your timer has ended")
                            }
                        }.start()
                    }
                } else {
                    speakText("Sorry I didn't catch the number of minutes")
                }
            } else {
                speakText("Sorry I didn't get that")
            }
        //}) //End of UI Thread
    } //End of Classify
    private fun extractIntentResultValue(x: String) : Int? {
        val jsonTokenizer = JSONTokener(x)
        val jsonObject : JSONObject = jsonTokenizer.nextValue() as JSONObject
        val entity = jsonObject.getJSONArray("entities")[0] as JSONObject
        val resStr = entity.getJSONObject("resolution").get("value") as String?
        val res : Int? = resStr?.toInt()
        Log.i(logTag, "[INTENT RESULT EXTRACTOR] Found resolution value [$res]")
        return res
    }
    /*======================== ACTIVITY-SERVICE UI COMMUNICATION =========================*/
    private fun updateSpinnerUI(value: Boolean) {
        if(attachedToUI) {
            try {
                runOnUiThread {
                    activityChannel.invokeMethod("toggleSpinner", value)
                }
            } catch (e: FlutterException) {
                Log.e(logTag, e.localizedMessage)
            }
        }
    }
    private fun updateUI() {
        if(attachedToUI) {
            Log.i(logTag, "[VOICE SERVICE] Updating UI..")
            try {
                runOnUiThread {
                    activityChannel.invokeMethod(
                        "selectedStep",
                        experimentObject.selectedStep
                    )
                }
            } catch (e: FlutterException) {
                Log.e(logTag, e.localizedMessage)
            }
        } else {
            Log.i(logTag, "[VOICE SERVICE] Running in assistant mode.")
        }
    }
    /* If user is currently attached to the UI, we simply push all data through the activity channel*/
    private fun updateNotesUI() {
        if(attachedToUI) {
            Log.i(logTag, "[VOICE SERVICE] Updating Notes UI Tab..")
            try {
                //send note transcript and audio
                    val x : String = if(currentNote.isStepNote) {  "true" } else  {"false"}
                    val arguments: HashMap<String, Any> = HashMap()
                    arguments["isStepNote"] = currentNote.isStepNote
                    arguments["stepNumber"] = currentNote.stepNumber
                    arguments["audioFile"] = currentNote.audioFile
                    runOnUiThread {
                        activityChannel.invokeMethod("makeNoteWithAudioPath", arguments)
                    }
            } catch (e: FlutterException) {
                Log.e(logTag, "${e.localizedMessage}")
            }
        }
    }
    private fun sendInternetToFlutter(available: Boolean){
        runOnUiThread {
            activityChannel.invokeMethod("isInternetAvailable", available)
        }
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