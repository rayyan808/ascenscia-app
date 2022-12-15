package com.elementa.elementaapp

/*=========== MAIN DEPS ========*/
import android.accessibilityservice.AccessibilityService
import android.app.*
import android.content.Context
import android.content.Intent
import android.icu.text.SimpleDateFormat
import android.media.AudioManager
import android.media.MediaPlayer
import android.media.MediaTimestamp
import android.media.ToneGenerator
import android.net.Uri
import android.net.wifi.WifiManager
import android.os.*
import android.view.accessibility.AccessibilityEvent
import androidx.core.app.NotificationCompat
import androidx.lifecycle.MutableLiveData
import androidx.lifecycle.Observer
import com.elementa.elementaapp.NoteState.audioPath
import com.elementa.elementaapp.NoteState.makingNote
import com.elementa.elementaapp.NoteState.recorded
import com.google.android.exoplayer2.MediaItem
import com.google.android.exoplayer2.PlaybackException
import com.google.android.exoplayer2.Player
import com.google.firebase.analytics.FirebaseAnalytics
import com.google.firebase.analytics.ktx.analytics
import com.google.firebase.ktx.Firebase
import com.google.gson.Gson
import com.microsoft.cognitiveservices.speech.*
import com.microsoft.cognitiveservices.speech.audio.AudioConfig
import com.microsoft.cognitiveservices.speech.intent.*
import io.flutter.plugin.common.FlutterException
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlinx.coroutines.runBlocking
import org.json.JSONObject
import org.json.JSONTokener
import java.io.File
import java.io.FileOutputStream
import java.io.InputStream
import java.time.LocalDateTime
import java.util.*
import kotlin.collections.HashMap
import kotlin.concurrent.fixedRateTimer


class VoiceService : AccessibilityService(), Player.Listener {

    companion object {
        var isServiceActive : Boolean = false
        private var voiceService: VoiceService? = null
        fun getSharedInstance(): VoiceService? {
            return voiceService
        }

    }
    /*================== LIVE DATA OBSERVERS ==============*/
    lateinit var microphoneObserver : Observer<Boolean>
    lateinit var speechActive_Observer : Observer<Boolean>
    lateinit var noteRecorded_Observer : Observer<Boolean>
    lateinit var audioPath_Observer : Observer<String?>
    lateinit var makingNote_Observer : Observer<Boolean?>
    /*============ OBJECTS AND SYSTEM MANAGERS ===========*/
    private var currentNote: NoteObject = NoteObject()
    private var experimentObject: ExperimentObject = ExperimentObject()
    private var jsonTokenizer: JSONTokener? = null
    private var mWakeLock: PowerManager.WakeLock? = null
    private var wifiLock: WifiManager.WifiLock? = null
    private var microphoneStream : MicrophoneStream? = null
    /*===================== SERVICE MANAGEMENT ====================*/
    private var connectionManager : ConnectionManager? = null
    private var audioEngine : AudioEngine? = null
    /*================= AZURE SDK ====================*/
    private var synthesizer: SpeechSynthesizer? = null
    private var intentRecognizer: IntentRecognizer? = null
    private var intentModel: LanguageUnderstandingModel? = LanguageUnderstandingModel.fromAppId("e76c5d71-abeb-4968-ac13-f92471a2a127")
    private var listeningForIntents: Boolean = false
    private var wakewordRecognizer: KeywordRecognizer? = null
    private var speechConfig: SpeechConfig? = null
    private var speechConfigNLU: SpeechConfig? = null
    private var audioConfiguration: AudioConfig? = null
    private var wakewordModel: KeywordRecognitionModel? = null
    private var sourceLanguageConfig : SourceLanguageConfig? = null
    /*================= GOOGLE ===================== */
    private lateinit var firebaseAnalytics: FirebaseAnalytics
    /*=============== ELEMENTA =======================*/
    private var intentFilter : String? = null
    private var catchWakeword : Boolean = false
    var awaitingMicrophoneStreamReboot : Boolean = false
    private var noteManager : NoteManager? = null
    private var makingNote = false
    private var speechActive : MutableLiveData<Boolean> = MutableLiveData(false)
    private var timerNotification : Boolean = false
    private var labOperatorMode : Boolean = false
    private var timeLeft : Int = 0
    private var timerRunning : Boolean = false
    private var intentOverride : Boolean = false
    //private var abbreviationsList : List<String> = listOf("A1", "A2", "A3", "A4", "A5", "A6", "A6", "A7", "A8", "A9", "A10", "A11", "A12", "B1", "B2", " B3", "B4", "B5", "B6", "B7", "B8", "B9", "B10", "B11", "B12", "C1", "C2", "C3", "C4", "C5", "C6", "C7", "C8", "C9", "C10", "C11", "C12", "D1", "D2", "D3", "D4", "D5", "D6", "D7", "D8", "D9", "D10", "D11", "D12", "E1", "E2", "E3", "E4", "E5", "E6", "E7", "E8", "E9", "E10", "E11", "E12", "F1", "F2", "F3", "F4", "F5", "F6", "F7", "F8", "F9", "F10", "F11", "F12", "G1", "G2", "G3", "G4", "G5", "G6", "G7", "G8", "G9", "G10", "G11", "G12", "H1", "H2", "H3", "H4", "H5", "H6", "H7", "H8", "H9", "H10", "H11", "H12")
    //private var errorMessages = setOf<String>("Sorry I didn't get that", "You can't make a step note until you start the protocol.", "I can't recognize this number.", "I can't find a step with this number", "This experiment doesn't have a protocol", "There are no steps before this one.", "There are no steps after this one.", "Sorry I didn't get that")
    private var positivePhrases : Set<String> =
        setOf("How can I help?", "What is your note?", "What is your step note?")
    private var negativePhrases : Set<String> = setOf("Sorry I didn't get that", "This was not the intent you should speak.", "Starting timer", "Processing your note", "Invalid sample number", "There is already a timer running")
    private var nuetralPhrases: Set<String> = setOf("Your note was added","Your timer has ended")
    private var lastSpoken = ""
    private val logTag = javaClass.simpleName
    private var positiveBeep: MediaItem? = null
    private var negativeBeep: MediaItem? = null
    private var isWakewordActive: Boolean = false
    private var wakewordWaiting : Boolean = false
    private var wakewordOverride : Boolean = false
    private var pendingSpinnerUpdateValue : Boolean? = null
    private var pendingStopButtonUpdateValue : Boolean = false
    /*===================== BEEP TONES ==================*/
    private var positiveTone: ToneGenerator = ToneGenerator(AudioManager.STREAM_ALARM, 50)
    private var negativeTone: ToneGenerator = ToneGenerator(AudioManager.STREAM_ALARM, 50)

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        super.onStartCommand(intent, flags, startId)
        logger.i(logTag, "ONSTARTCOMMAND CALLED")
        startVoiceAssisant()
        return START_NOT_STICKY
    }

    override fun onDestroy() {
        logger.i(logTag, "ACCESSABILITY SERVICE ONDESTROY() CALLED")
        microphoneReady.removeObserver(microphoneObserver)
        speechActive.removeObserver(speechActive_Observer)
        audioPath.removeObserver(audioPath_Observer)
        NoteState.makingNote.removeObserver(makingNote_Observer)
        recorded.removeObserver(noteRecorded_Observer)
        super.onDestroy()

    }
    override fun onServiceConnected() {

        super.onServiceConnected()
        logger.i(logTag, "ONSERVICECONNECTED CALLED")
        voiceService = this
        startVoiceAssisant()
    }
    private fun startVoiceAssisant(){
        if(!isServiceActive) {
            logger.i(logTag, "[Voice Service] Starting Foreground Service..")
            startForeground(1, notificationToDisplayServiceInfor())
            isServiceActive = true
            microphoneStream?.start()
        }
    }
    fun stopVoiceAssisant(){
        if(isServiceActive) {
            isServiceActive = false
            logger.i(logTag, "[Voice Service] Stopping Foreground Service & Removing accessability")
            releaseAzure()
            microphoneStream?.close()
            noteManager?.stop()
            noteManager = null
            audioEngine?.release()
            this.stopForeground(STOP_FOREGROUND_REMOVE) //Remove ourselves from the notification bar
            this.disableSelf()
            this.stopSelf() //Remove ourselves from the RAM
        }
    }
    override fun onRebind(intent: Intent?) {
        super.onRebind(intent)
        logger.i(logTag, "[VOICE SERVICE] Voice Service is now RE-BINDED to MainActivity")
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        logger.i(logTag, "Accessability event occured $event")
    }

    override fun onInterrupt() {
        logger.i(logTag, "Accessability Service Interrupted..")
    }

    override fun onUnbind(intent: Intent?): Boolean {
        logger.i(logTag, "ONUNBIND CALLED")
        stopVoiceAssisant()
        voiceService = null
        return super.onUnbind(intent)
    }
    /*override fun onBind(intent: Intent?): IBinder{
        startVoiceAssisant()
        return MyBinder()
    }*/

    private fun refreshMicrophoneStream(){
            //User switched between background and foreground, requiring us to reboot our microphone stream
            awaitingMicrophoneStreamReboot = false
            microphoneStream?.close()
            microphoneStream = null
            microphoneStream = MicrophoneStream.instance
            microphoneStream?.initMic()
            microphoneStream?.start()
    }
    private fun verifyMicrophoneStream() {
        if(awaitingMicrophoneStreamReboot){
            logger.i(logTag, "Previous recorder was on UI Thread, Re-creating for background mode")
            refreshMicrophoneStream()
        }/*else if(microphoneStream?.isRecorderValid() == true){
            logger.i(logTag, "Previous recorder is valid, skipping microphone recreate.")
            microphoneReady.postValue(true)
        }*/ else {
            logger.i(logTag, "Previous recorder is now invalid, recreating microphone")
            microphoneStream?.close()
            microphoneStream?.initMic()
            microphoneStream?.start()
        }
      /*  if(microphoneStream != null){ //Close our pre-existing object and dispose
            logger.i(logTag, "[VOICE SERVICE] Re-booting MicrophoneStream..")
            microphoneStream!!.close()
            microphoneStream = null
        }
        microphoneStream!!.initMic()*/
    }

    private var dir: File? = null
    override fun onCreate() {
        super.onCreate()
        firebaseAnalytics = Firebase.analytics
        incorrectClosure = false
        connectionManager = ConnectionManager(applicationContext)
        dir = applicationContext.getExternalFilesDir(null)
        microphoneStream = MicrophoneStream.instance

        microphoneStream?.initMic()
        //audioConfiguration?.impl.
        logger.i(logTag, "SERVICE CREATED")
        val pm : PowerManager = getSystemService(Context.POWER_SERVICE) as PowerManager
        this.mWakeLock = pm.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "elementa:wakelock")
        this.mWakeLock?.acquire(10*60*1000L)
        wifiLock = (getSystemService(Context.WIFI_SERVICE) as WifiManager)
            .createWifiLock(WifiManager.WIFI_MODE_FULL_HIGH_PERF, "elementa:wifilock")

        wifiLock?.acquire()
        /*============ MAIN INITILIAZATION ===============*/
        sourceLanguageConfig = SourceLanguageConfig.fromLanguage("en-US")
        speechConfig = SpeechConfig.fromSubscription("8a490f415de745bd86b0ba8edb8b1e6e", "westeurope")
        speechConfigNLU = SpeechConfig.fromSubscription("580ca395d1d84ed09b6a2ea92b942bf3", "westeurope")
        speechConfig?.setSpeechSynthesisVoiceName("en-US-JennyNeural");
        val logFile = File(dir, "logfile_speech.txt")
        speechConfig?.setProperty(PropertyId.Speech_LogFilename, logFile.absolutePath)
        val first = Uri.parse("asset:///positive-beep.wav")
        val second = Uri.parse("asset:///negative-beep.wav")
        positiveBeep = MediaItem.fromUri(first)
        negativeBeep = MediaItem.fromUri(second)


        wakewordModel = KeywordRecognitionModel.fromFile(copyAssetToCacheAndGetFilePath("keyword.table")!!.path)
        speechConfig!!.enableAudioLogging()
        noteManager = NoteManager()
      //  if(microphoneStream != null) {
            noteManager!!.onCreate(this.applicationContext, microphoneStream!!)
      /* } else {
           logger.e(
                logTag,
                "[ERROR] Note Manager could not be created as Microphone Stream was null. Attempting fresh reini"
            )
            verifymicrophoneStream?()
            noteManager!!.onCreate(this.applicationContext, microphoneStream!!)
        }*/
        /*============================== ACTIVITY CHANNEL API ==========================*/
        activityChannel.setMethodCallHandler {
            // Note: this method is invoked on the main thread.
                call, result ->
            if(call.method == "isInternetAvailable"){
                result.success(connectionManager?.isOnline())
            } else if(call.method == "protocolStarted"){
                experimentObject.selectedStep = 0
            } else if(call.method == "stopTTS") {
                if(speechActive.value == true){
                    synthesizer?.StopSpeakingAsync()
                }
            }
            else if(call.method == "filterIntent"){
                intentFilter = call.arguments as? String
            } else if(call.method == "catchWakeword"){
                catchWakeword = call.arguments as Boolean
                logger.i(logTag, "catch wakeword ${catchWakeword}")
            }
            else if (call.method == "loadState") {
                jsonTokenizer = JSONTokener(call.arguments as String?)
                experimentJSON = jsonTokenizer?.nextValue() as JSONObject
                experimentObject.selectedStep = experimentJSON!!.getInt("selectedStep")
                experimentObject.didModifyExperiment = experimentJSON!!.getBoolean("didModifyExperiment")
                val protocolArray = experimentJSON!!.getJSONArray("protocols")
                val sampleArray = experimentJSON!!.getJSONArray("samples")
                var str : String
                //Overwrite existing samples
                experimentObject.samples = arrayOf()
                for(i in 0 until sampleArray.length()){
                    val sample = sampleArray.getJSONObject(i)
                    val sampleObj = SampleObject(sample.getString("name"),sample.getString("location"),sample.getString("locationDrawer"),sample.getString("locationBox"),sample.getInt("locationPosition"))
                    experimentObject.samples = experimentObject.samples.plusElement(sampleObj)
                }
                experimentObject.sampleCount = sampleArray.length()
                //Reset Notes List
                experimentObject.pendingNotes = arrayOf()
                //Reset Protocol List
                experimentObject.protocols = arrayOf()
                experimentObject.protocolCount = protocolArray.length()
                for (i in 0 until protocolArray.length()) {
                    str = protocolArray[i] as String
                   // val x = protocolArray.getJSONObject(i)
                  //  str = x.getString("")
                    experimentObject.protocols = experimentObject.protocols.plusElement(str)
                }
                
                //logger.i(logTag, "index: ${experimentObject.selectedStep} protocols = ${experimentObject.protocols} notes = ${experimentObject.protocolCount} samples= ${experimentObject.samples}")

            } else if (call.method == "startVoiceAssistant") {
               /// if(isInternetAvailable()) {
                    togglePipeline(true)
             //   }
            }
            else if(call.method == "setWakeword"){
                val str = call.arguments as String
                try {
                    wakewordModel = KeywordRecognitionModel.fromFile(copyAssetToCacheAndGetFilePath(str)!!.path)
                    result.success(true)
                }
                catch (e : FlutterException){
                    result.success(false)
                }
            }
            else if(call.method == "setLanguage"){
                val str = call.arguments as String
                intentModel = LanguageUnderstandingModel.fromAppId(LANGUAGE_APPIDS[str]!!)
                CURRENT_LANGUAGE = str;
                speechConfigNLU?.speechRecognitionLanguage = str
                //  sourceLanguageConfig = SourceLanguageConfig.fromLanguage(str)
            // @TODO Rayyan if you want to refactor this is where i places the code
            }else if(call.method == "setLabOperatorMode"){
                intentModel = LanguageUnderstandingModel.fromAppId("c1e635ef-e5ab-4a5c-a2f8-c2683fbfd1cd");
                labOperatorMode = call.arguments as Boolean
            } else if(call.method == "setLanguageTTS"){
                val str = call.arguments as String
                CURRENT_TTS_LANGUAGE = str;
            }
            else if(call.method == "transcribeNote"){
                val str = call.arguments as String
                logger.i(logTag, "Flutter wants to transcribe $str")
                getTextFromWav(str, result)
            }
            else if(call.method == "releaseAzure"){
                releaseAzure()
                stopSelf()
            }
            else if (call.method == "overrideWakeword") {
                if(catchWakeword) {
                    logger.i(logTag, "Catched wakeword!")
                    negativeTone.startTone(ToneGenerator.TONE_CDMA_ALERT_CALL_GUARD, 200) // 200 is duration in ms
                    this.playBleep = -1
                    runOnUiThread {
                        activityChannel.invokeMethod("wakewordActivated", null)
                    }
                    runBlocking {
                        launch {
                            delay(210) //@TODO: Note ms duration of Tone OR attach mediaPlayer completion callback for .WAV
                            onIsBeepFinished()
                        }
                    }
                    catchWakeword = false;
                } else{
                wakewordOverride = true
                wakewordRecognizer?.stopRecognitionAsync()
                if (connectionManager?.isOnline() == true) {
                    wakewordActivated()
                }}
            }
            else if (call.method == "stopNote") {
                manuallyStopNote()
            }
             else if (call.method == "stopVoiceAssistant") {
                togglePipeline(false)
            } else if (call.method == "TTS") {
                val transcript = call.arguments
                speakText(transcript.toString())
            } else if(call.method == "stopASR") {
                intentOverride = true
                logger.i(logTag, "Stop ASR called")
                intentRecognizer!!.stopContinuousRecognitionAsync()
            } else {
                result.notImplemented()
            }
        }

        /*============================== EXOPLAYER  API ==========================*/


        startObservers()
    }
    fun toggleUIAttachement(bool : Boolean){
        attachedToUI = bool
        if(pendingSpinnerUpdateValue != null){
            //Update the UI with the last stacked update value during detachment
            updateSpinnerUI(pendingSpinnerUpdateValue!!)
            pendingSpinnerUpdateValue = null
        }
    }
    private fun updateState(){
        logger.i(logTag, "Updating UI with backend state model...")
        activityChannel.invokeMethod("updateState", Gson().toJson(experimentObject))
        experimentObject.pendingNoteCount = 0
        experimentObject.pendingNotes = arrayOf()
        experimentObject.timelineEvents = hashMapOf()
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
        audioConfiguration = AudioConfig.fromStreamInput(microphoneStream!!)
        val logFile = File(dir, "logfile_audio.txt")
        audioConfiguration?.setProperty(PropertyId.Speech_LogFilename, logFile.absolutePath)
        audioConfiguration!!.setProperty(PropertyId.SpeechServiceConnection_EnableAudioLogging, "true")

    }
    private fun initializeWakewordRecognizer(){
        wakewordRecognizer = KeywordRecognizer(audioConfiguration)

        wakewordRecognizer!!.recognized.addEventListener { _, _ -> this.wakewordActivated() }
        wakewordRecognizer!!.canceled.addEventListener { _, e -> this.wakewordCancelled(e) }
    }
    private fun initializeIntentRecognizer(){
        speechConfigNLU?.speechRecognitionLanguage = CURRENT_LANGUAGE
        intentRecognizer = IntentRecognizer(speechConfigNLU, audioConfiguration)
        intentRecognizer!!.recognized.addEventListener { _, e -> handleIntentRecognized(e) }
        intentRecognizer!!.canceled.addEventListener { _, e -> handleIntentCancelled(e) }

        // @TODO Rayyan if you want to refactor this is where i places the code
        if(labOperatorMode){
            intentRecognizer!!.addIntent("confirm", "confirm")
            intentRecognizer!!.addIntent("continue", "continue")
            intentRecognizer!!.addIntent("done", "done")
            intentRecognizer!!.addIntent("tare", "tare")
            intentRecognizer!!.addIntent("print", "print")
            intentRecognizer!!.addIntent("eln", "eln")
        }else{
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
        intentRecognizer!!.addIntent(intentModel, "sampleSearch", "sampleSearch")
        intentRecognizer!!.addIntent(intentModel, "timerUpdate", "timerUpdate")
        intentRecognizer!!.addIntent(intentModel, "stopTimer", "stopTimer")
        }
    }
    private fun notificationToDisplayServiceInfor(): Notification {
        createNotificationChannel()
        val notificationIntent = Intent(this, MainActivity::class.java)
        val pendingIntent = PendingIntent.getActivity(
            this,
            0, notificationIntent, PendingIntent.FLAG_IMMUTABLE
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
            NotificationManager.IMPORTANCE_HIGH
        )
        val manager = getSystemService(
            NotificationManager::class.java
        )
        manager.createNotificationChannel(serviceChannel)
    }
    /*=============== MAIN SERVICE COMPONENTS =============*/
    private var pipelineState = false
    /*==================== OBSERVER PATTERN   ================================*/
    /* Recieve notifications when system wishes to pause*/
    private fun togglePipeline(pipelineToggle: Boolean) {
        if(pipelineToggle != pipelineState ) {
            pipelineState = pipelineToggle
            if (pipelineToggle) {
                wakewordWaiting = true
                verifyMicrophoneStream()
            } else {
                releaseAzure()
            }
        }
    }
    /*===================== OBSERVER PATTERNS ===========================*/

    private fun startObservers() {
        /*============== THREAD COMMUNICATION OBSERVERS ================*/
         microphoneObserver = Observer<Boolean> { newMicState ->
            run {
                if (newMicState) {
                    //MicrophoneStream object is ready, attach new Recognizers
                    refreshAudioSetup()
                    //Restart lifecycle
                    if(listeningForIntents){
                        listeningForIntents = false
                        logger.i(logTag,"Listening for Intents..")
                        intentRecognizer!!.recognizeOnceAsync()
                    } else if(wakewordWaiting) {
                        updateSpinnerUI(false)
                        wakewordWaiting = false
                        logger.i(logTag, "Listening for Wakeword..")
                        wakewordRecognizer!!.recognizeOnceAsync(wakewordModel)
                    }
                }
            }
        }
        microphoneReady.observeForever(microphoneObserver)
        /*============== NOTE RECORDED TO BUFFER ===========*/
         noteRecorded_Observer = Observer<Boolean> { noteRecorded ->
            if (noteRecorded == true) {
                speakText("Processing your note")
                recorded.postValue(false)
                updateStopButtonUI(false)
            }
        }
        recorded.observeForever(noteRecorded_Observer)
        /*============== NOTE AUDIO SAVED ===============*/
         audioPath_Observer = Observer<String?> { newAudioPath ->
            if (newAudioPath is String) {
                currentNote.audioFile = newAudioPath
                addNote()
               // getTextFromWav(newAudioPath)
            } else {
                logger.i(logTag, "Note Observer received non-string value")
            }
        }
        audioPath.observeForever(audioPath_Observer)
         makingNote_Observer =  Observer<Boolean?> { new ->
            makingNote = new
        }
        NoteState.makingNote.observeForever(makingNote_Observer)
         speechActive_Observer = Observer<Boolean> {
            talking ->
             activityChannel.invokeMethod("toggleSpeechActive", talking)
            if(!talking){
                //Check if timer notification is waiting
                if(timerNotification){
                    timerNotification = false
                    speakText("Your timer has ended")
                }
            }
        }
        speechActive.observeForever(speechActive_Observer)
    }

    /* Once the note object has been constructed with audio file path, it can be added to the notes stream (UI or Background Object) */
    private fun addNote() {
            NoteState.makingNote.postValue(false)
            experimentObject.didModifyExperiment = true
            currentNote.timeStamp = LocalDateTime.now().toString()
        if(currentNote.isStepNote) {
            currentNote.id = experimentObject.selectedStep
            currentNote.stepNumber = experimentObject.selectedStep
        } else {
            currentNote.stepNumber = -1
        }
        updateNotesUI() //@TODO: Check if resetting currentNote values is necessary
    }

    /*==================================  WAKEWORD HANDLER   ======================================*/
    private var incorrectClosure : Boolean = false
    private fun releaseAzure() {
        try {
            wakewordRecognizer?.stopRecognitionAsync()
            wakewordRecognizer?.close()
            intentRecognizer?.stopContinuousRecognitionAsync()
            intentRecognizer?.close()
            synthesizer?.close()
        } catch (error: Error) {
            logger.i(logTag, "Error during release of Azure resources..: " + error.localizedMessage!!)
        } catch (e : Throwable){
            incorrectClosure = true
            logger.i(logTag, "Error during Azure Resource disposal: " + e.localizedMessage!!)
        }
    }
    /*==================== WAKEWORD HANDLER   ================================*/
    private fun wakewordActivated() {
        if(connectionManager?.isOnline() == true) {
            isWakewordActive = false
            wakewordWaiting = false
            updateSpinnerUI(true)
            //speakText("How can I help?")
            if(catchWakeword) {
                logger.i(logTag, "Catched wakeword!")
                negativeTone.startTone(ToneGenerator.TONE_CDMA_ALERT_CALL_GUARD, 200) // 200 is duration in ms
                this.playBleep = -1
                runOnUiThread {
                    activityChannel.invokeMethod("wakewordActivated", null)
                }
                runBlocking {
                    launch {
                        delay(210) //@TODO: Note ms duration of Tone OR attach mediaPlayer completion callback for .WAV
                        onIsBeepFinished()
                    }
                }
                catchWakeword = false;
            } else {
                howCanIHelp()
            }
        } else {
            sendInternetToFlutter(connectionManager!!.isOnline())
            updateSpinnerUI(false)
        }
    }
    private fun wakewordCancelled(event: SpeechRecognitionCanceledEventArgs) {
        logger.i(
            logTag,
            "Wakeword was cancelled. ${event.reason} ${event.errorDetails} ${event.errorCode}"
        )
        if(catchWakeword){
            logger.i(
                logTag,
                "Wakeword WAS CATCHED AND NOW HUH"
            )
            listeningForIntents = false
            wakewordWaiting = true
            verifyMicrophoneStream();
        } else {
            logger.i(
                logTag,
                "SOME NORMAL SHIT GOING ON"
            )
            isWakewordActive = false
            //Unless we attempted a shutdown or overrided the wakeword, attempt to restart
            when {
                incorrectClosure -> {
                    wakewordRecognizer?.close()

                }
                wakewordOverride -> {
                    //User switched screen off after override
                    listeningForIntents = true
                    verifyMicrophoneStream()
                }
                else -> {
                    wakewordWaiting = true
                    verifyMicrophoneStream()
                }
            }
        }
    }

    /*============================== WAV-TO-TEXT ============================*/
    /* Azure ASR Function */
    private fun getTextFromWav(audioPath: String, result: MethodChannel.Result) {
        var currentNoteTranscriptConcat = ""
        val audioConfig: AudioConfig = AudioConfig.fromWavFileInput(audioPath)
        try {
            val noteRecognizer = SpeechRecognizer(speechConfig!!, sourceLanguageConfig, audioConfig)
            // val phraseList: PhraseListGrammar = PhraseListGrammar.fromRecognizer(noteRecognizer)
            // for (s in abbreviationsList) {
            //     phraseList.addPhrase(s)
            // }
            noteRecognizer.recognized.addEventListener { _, e ->
                currentNoteTranscriptConcat += e.result.text
            }
            noteRecognizer.speechEndDetected.addEventListener { _, _ ->
                logger.i(logTag, "Speech end has been detected. Total concat: $currentNoteTranscriptConcat")
                runOnUiThread {
                   result.success(currentNoteTranscriptConcat)
                }
             }
            noteRecognizer.startContinuousRecognitionAsync()
        } catch(error: Error) {
            logger.i(logTag,"[AzureManager:getText] Runtime Error: " + error.localizedMessage)
        }
    }

    /*============================== TEXT-TO-SPEECH ===========================*/
 fun speakText(s: String) {
        speechActive.postValue(true)
        currentSpeech = s
            speechConfig?.setSpeechSynthesisLanguage(CURRENT_TTS_LANGUAGE)
            speechConfig?.setSpeechSynthesisVoiceName(LANGUAGE_SPEAKER[CURRENT_TTS_LANGUAGE]!!)
            synthesizer = SpeechSynthesizer(speechConfig)
           // val fut = synthesizer?.getVoicesAsync().await()
               // logger.i(logTag, fut.toString())
            synthesizer!!.SynthesisCompleted.addEventListener { _, _ ->
                synthesisCompletedEventHandler()
            }
            //android.os.Process.setThreadPriority(android.os.Process.THREAD_PRIORITY_AUDIO);
            synthesizer?.SpeakText(s)

    }
    /*============================ HOW CAN I HELP BEEP REPLACEMENT ===========*/
    /* This function is used to inject a TONE/WAV beep into the TTS-Intent command cycle
    */
    fun howCanIHelp() {
        this.playBleep = 1 //Enter the onIsBeepFinished lifecycle
        positiveTone.startTone(ToneGenerator.TONE_CDMA_ALERT_CALL_GUARD, 200) // 200 is duration in ms
        runBlocking {
            launch {
                delay(210) //@TODO: Note ms duration of Tone OR attach mediaPlayer completion callback for .WAV
                onIsBeepFinished()
            }
        }
    }
    private var playBleep = 0
    private var currentSpeech = ""
    private fun synthesisCompletedEventHandler() {
        lastSpoken = currentSpeech
        synthesizer?.close()
        speechActive.postValue(false)
        //synthesizer?.StopSpeakingAsync()
        when {

            positivePhrases.contains(lastSpoken) -> {
                this.playBleep = 1
                lastSpoken = ""
                positiveTone.startTone(ToneGenerator.TONE_CDMA_ALERT_CALL_GUARD, 200) // 200 is duration in ms
                runBlocking {
                    launch {
                        delay(250)
                        onIsBeepFinished()
                    }
                }
                lastSpoken = ""
                return
            }
            negativePhrases.contains(lastSpoken) -> {
                this.playBleep = -1
                negativeTone.startTone(ToneGenerator.TONE_CDMA_NETWORK_BUSY_ONE_SHOT, 200) // 200 is duration in ms
                runBlocking {
                    launch {
                        delay(250)
                        onIsBeepFinished()
                    }
                }
                lastSpoken = ""
                return
            }
            nuetralPhrases.contains(lastSpoken) -> {
                lastSpoken = ""
                return
            }
            else -> {
                logger.i(logTag, "[VOICE SERVICE] Voice Command lifecycle ended. Restarting..")
                wakewordWaiting = true
                verifyMicrophoneStream()
            }
        }

    }
    /* Manually finish the Note taking process
    * @TODO: Link the function with an appropiate user input */
    private fun manuallyStopNote() {
        if (NoteState.makingNote.value == true) {
            requestStopNote.postValue(true)
        }
    }
    /*==================== INTENT RECOGNITION ===============================*/
    private fun handleIntentCancelled(e: IntentRecognitionCanceledEventArgs){
        logger.i(logTag, "Intent Recognizer was cancelled. ${e.reason} ${e.errorDetails}")
        if(incorrectClosure) {
            intentRecognizer?.close()
        }
    }
    private fun handleIntentRecognized(e: IntentRecognitionEventArgs) {
        wakewordOverride = false //No longer in a state of overriding
        val jsonResult = e.result.properties.getProperty(PropertyId.LanguageUnderstandingServiceResponse_JsonResult)
        val result: IntentRecognitionResult = e.result
        val b : Bundle = Bundle()
        b.putString("jsonResult", jsonResult)
        b.putString("reason", result.reason.toString())
        firebaseAnalytics.logEvent(result.intentId!!, b)
        //val timeStamp: String = SimpleDateFormat("yyyyMMdd_HHmmss").format(Date())
        //runOnUiThread(java.lang.Runnable {
            if(intentFilter != null){
                if(result.intentId!! != intentFilter) {
                    logger.i(logTag, "ENABLED BUT NO INTENT FOUND")
                    //Filter is enabled and the intent was NOT valid, utilize empty-block to restart lifecycle
                    speakText("This was not the intent you should speak.") //No intent recognized
                } else {
                    //Filter is enabled and the intent was valid
                    logger.i(logTag, "THE INTENT WAS FOUND")
                    runOnUiThread {
                        activityChannel.invokeMethod("intentCaught", null);
                    }
                    if(intentFilter == "makeANote"){
                        makeANote()
                    }
                    intentFilter = null
                }
                return; //Exit routine
            }
            if(result.intentId!!  == "secretSalsa"){
                speakText("Everybody say way hoe. way hoe")
            }
            else if(result.intentId!!  == "test"){
                speakText("This is a test, it is supposed to be relatively long to catch any buffer overflows or limits in transcription. The speech service should be able to interact with the phone on sleep as we have acquired a wake lock. This should be enough for now I guess, I'm not sure how long that ladies speech was. I think it was almost as long as I've been talking by now. So I'll stop talking.")
            } else if (result.intentId!! == "makeANote") {
                makeANote()
            } 
            // LABOPERATOR COMMANDS
            // @TODO Rayyan if you want to refactor this is where i places the code

            else if (result.intentId!! == "continue") {
                speakText("performing continue command for this substep")
                runOnUiThread {
                        activityChannel.invokeMethod("labOperatorCommand", "continue")
                }
            }
            else if (result.intentId!! == "confirm") {
                speakText("performing confirm command for this substep")
                runOnUiThread {
                        activityChannel.invokeMethod("labOperatorCommand", "confirm")
                }
            }
            else if (result.intentId!! == "done") {
                speakText("performing done command for this substep")
                runOnUiThread {
                        activityChannel.invokeMethod("labOperatorCommand", "done")
                }
            }
            else if (result.intentId!! == "tare") {
                speakText("performing tare command for this substep")
                runOnUiThread {
                        activityChannel.invokeMethod("labOperatorCommand", "set_zero")
                }
            }
            else if (result.intentId!! == "print") {
                speakText("performing print command for this substep")
                   runOnUiThread {
                        activityChannel.invokeMethod("labOperatorCommand", "print")
                }
            }
            else if (result.intentId!! == "startProtocol") {
                if(experimentObject.protocolCount > 0) {
                    experimentObject.selectedStep = 0
                    experimentObject.timelineEvents = experimentObject.timelineEvents.plus(Pair(result.intentId!!, "| ${LocalDateTime.now()}"))
                    //activityChannel.invokeMethod("selectedIndex", experimentObject.selectedStep) //Update UI
                    experimentObject.didModifyExperiment = true
                    experimentObject.experimentStarted = true
                    speakText(experimentObject.protocols[0])
                    updateUI()
                } else {
                    logger.i(logTag, "[DEBUG] Invoking Start Protocol (no protocols found)")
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
                    NoteState.makingNote.postValue(true)
                    NoteState.startRecording = true
                    updateStopButtonUI(true)
                    updateUI()
                }
            } else if (result.intentId!! == "next") {
                when {
                    experimentObject.selectedStep < 0 -> {
                        speakText("You did not start the protocol yet.")
                    }
                    experimentObject.selectedStep >= experimentObject.protocolCount-1 -> {
                        speakText("There are no steps after this one.")
                    }
                    else -> {
                        experimentObject.didModifyExperiment = true
                        experimentObject.timelineEvents = experimentObject.timelineEvents.plus(Pair(result.intentId!!, "Stepped from ${experimentObject.selectedStep+1} to ${experimentObject.selectedStep+1+1} | ${LocalDateTime.now()}"))
                        experimentObject.selectedStep++
                        updateUI()
                        speakText(experimentObject.protocols[experimentObject.selectedStep])
                        //activityChannel.invokeMethod("selectedIndex", experimentObject.selectedStep) //Update UI
                    }
                }
            } else if (result.intentId!! == "previous") {
                when {
                    experimentObject.selectedStep < 0 -> {
                        speakText("You did not start the protocol yet.")
                    }
                    experimentObject.selectedStep == 0 -> {
                        speakText("There are no steps before this one.")
                    }
                    else -> {
                        experimentObject.didModifyExperiment = true
                        experimentObject.timelineEvents = experimentObject.timelineEvents.plus(Pair(result.intentId!!, "Stepped from ${experimentObject.selectedStep+1} to ${experimentObject.selectedStep+1-1} | ${LocalDateTime.now()}"))
                        experimentObject.selectedStep--
                        updateUI()
                        speakText(experimentObject.protocols[experimentObject.selectedStep])
                        //activityChannel.invokeMethod("selectedIndex", experimentObject.selectedStep) //Update UI //@TODO: Create updateUI function that is toggled when UI active ONLY
                    }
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
                            experimentObject.timelineEvents = experimentObject.timelineEvents.plus(Pair(result.intentId!!, "Jumped from ${experimentObject.selectedStep + 1} to ${x+1} | ${LocalDateTime.now()}"))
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

            } else if (result.intentId!! == "sampleSearch") {
                val x : Int? = extractIntentResultValue(jsonResult)?.minus(1)

                if ( x != null  && x > -1 && x < experimentObject.sampleCount) {
                         experimentObject.timelineEvents = experimentObject.timelineEvents.plus(Pair(result.intentId!!, "Searched for sample $x | ${LocalDateTime.now()}"))
                        updateUI()
                        var comma = ", "
                        var finalStr = "Your sample with name: ${experimentObject.samples[x].name} is located in "
                    if(experimentObject.samples[x].location != "Location undefined") { finalStr += "${experimentObject.samples[x].location} .. "}
                        if(experimentObject.samples[x].locationDrawer != "Drawer undefined") { finalStr += "${experimentObject.samples[x].locationDrawer} .. "}
                        if(experimentObject.samples[x].locationBox != "Box undefined") { finalStr += "${experimentObject.samples[x].locationBox} .. " }
                        if(experimentObject.samples[x].locationPosition != -1) { finalStr += "Position ${experimentObject.samples[x].locationPosition}." }
                        speakText(finalStr) //Non-Nuetral phrase restarts lifecycle
                    } else {
                        speakText("Invalid sample number")
                    }
            }
            else if (result.intentId!! == "setTimer") {
                if(!timerRunning){
                val timeInMinutes = extractIntentResultValue(jsonResult)
                if(timeInMinutes != null) {
                    speakText("Starting timer for $timeInMinutes minutes")
                    val timeInMs = timeInMinutes * 60 * 1000
                    logger.i(logTag, "[Set Timer Intent] Setting timer for ${timeInMs.toLong()} (ms)")
                    experimentObject.timelineEvents = experimentObject.timelineEvents.plus(Pair(result.intentId!!, "Timer set for ${timeInMinutes} minute(s) | ${LocalDateTime.now()} "))
                    updateUI()
                    timerRunning = true
                    runOnUiThread {
                            object : CountDownTimer(timeInMs.toLong(), 1000) {

                                override fun onTick(millisUntilFinished: Long) {
                                    timeLeft = millisUntilFinished.toInt()
                                    updateTimerUI()
                                }


                                override fun onFinish() {
                                    timeLeft = 0
                                    timerRunning = false
                                    logger.i(logTag, "[Set Timer Intent] Time ended.")
                                    if(speechActive.value == true) { timerNotification = true; } else {
                                        speakText("Your timer has ended")
                                    }
                                }
                            }.start()
                        }
                    } else {
                        speakText("Sorry I didn't catch the number of minutes")
                    }
                } else {
                    speakText("There is already a timer running")
                }
                } else if (result.intentId!! == "timerUpdate") {
                if(timerRunning){
                    val timeLeftinMinutes = (timeLeft / 1000) / 60
                    val timeLeftinSeconds = (timeLeft / 1000) % 60
                    if ( timeLeftinMinutes > 0) {
                        speakText("There is $timeLeftinMinutes minutes & $timeLeftinSeconds seconds left")
                    } else {
                        speakText("There is $timeLeftinMinutes minutes & $timeLeftinSeconds seconds left")
                    }
                } else {
                    speakText("There is no timer running")
                }
            } else if (result.intentId!! == "stopTimer") {
                if(timerRunning){
                    logger.i(logTag, "Stop timer called")
                    // @TODO RAYYAN COULD YOU STOP THE TIMER HERE. ONE OF THE WAYS IS TO MAKE AN VAL WITH THE COUNTDOWNTIMER AND EXECUTE TIMER.CANCEL()
                    updateTimerUI()
                } else {
                    speakText("There is no timer running")
                }
            } else {
                if(intentOverride){ //Manual override deems lifecycle restart
                    intentOverride = false
                    this.playBleep = -1
                    negativeTone.startTone(ToneGenerator.TONE_CDMA_NETWORK_BUSY_ONE_SHOT, 200) // 200 is duration in ms
                    runBlocking {
                        launch {
                            delay(250)
                            onIsBeepFinished()
                        }
                    }
                } else {
                    speakText("Sorry I didn't get that") //No intent recognized
                }
            }
        //}) //End of UI Thread
    } //End of Classify
    private fun extractIntentResultValue(x: String) : Int? {
        val jsonTokenizer = JSONTokener(x)
        val jsonObject : JSONObject = jsonTokenizer.nextValue() as JSONObject
        return if(jsonObject.isNull("entities")) {
            if (jsonObject.getString("query").contains("too")) { //Azure commonly misinterprets 2 for "too"
                2
            } else {  //Did not recognize as potential Integer
                logger.i(logTag, "[INTENT RESULT EXTRACTOR] Did not recognize as potential integer")
                null
            }
        } else {
            val entity = jsonObject.getJSONArray("entities")[0] as JSONObject
            val resStr = entity.getJSONObject("resolution").get("value") as String?
            val res: Int? = resStr?.toInt()
            logger.i(logTag, "[INTENT RESULT EXTRACTOR] Found resolution value [$res]")
            res
        }
    }
    /*======================== ACTIVITY-SERVICE UI COMMUNICATION =========================*/
    private fun updateStopButtonUI(value: Boolean) {
        if(attachedToUI) {
            try {
                runOnUiThread {
                    activityChannel.invokeMethod("toggleStopButton", value)
                }
            } catch (e: FlutterException) {
                logger.e(logTag, e.toString())
            }
        } else {
            pendingStopButtonUpdateValue = value
        }
    }
    private fun updateSpinnerUI(value: Boolean) {
        if(attachedToUI) {
            try {
                runOnUiThread {
                    activityChannel.invokeMethod("toggleSpinner", value)
                }
            } catch (e: FlutterException) {
                logger.e(logTag, e.toString())
            }
        } else {
            pendingSpinnerUpdateValue = value
        }
    }
    fun updateUI() {
        if(attachedToUI) {
            logger.i(logTag, "[VOICE SERVICE] Updating UI..")
            try {
                runOnUiThread {
                    updateState()
                }
            } catch (e: FlutterException) {
                logger.e(logTag, e.toString())
            }
        }
    }

    private fun updateTimerUI(){
        if(attachedToUI){
            activityChannel.invokeMethod("updateTimer", timeLeft/1000)
        }
    }
    /* Start Note Making lifecycle via Intent Trigger */
    private fun makeANote(){
        NoteState.makingNote.postValue(true)
        currentNote = NoteObject()
        currentNote.isStepNote = false
        currentNote.stepNumber = -1
        experimentObject.pendingNoteCount++
        experimentObject.didModifyExperiment = true
        speakText("What is your note?")
        updateStopButtonUI(true)
        updateUI()
    }
    /* If user is currently attached to the UI, we simply push all data through the activity channel*/
    private fun updateNotesUI() {
        if(attachedToUI) {
            logger.i(logTag, "[VOICE SERVICE] Updating Notes UI Tab..")
            try {
                //send note transcript and audio
                    val arguments: HashMap<String, Any> = HashMap()
                    arguments["isStepNote"] = currentNote.isStepNote
                    arguments["stepNumber"] = currentNote.stepNumber
                    arguments["audioFile"] = currentNote.audioFile
                    arguments["timeStamp"] = currentNote.timeStamp
                    runOnUiThread {
                        activityChannel.invokeMethod("makeNoteWithAudioPath", arguments)
                    }
            } catch (e: FlutterException) {
                logger.e(logTag, e.toString())
            }
        } else {
            //Store Note and it's relevant Timeline Event for future pushing when UI attaches
            experimentObject.pendingNotes = experimentObject.pendingNotes.plus(currentNote)
            if(currentNote.stepNumber == -1){
                experimentObject.timelineEvents = experimentObject.timelineEvents.plus(Pair("makeANote", "-1 | ${LocalDateTime.now()}"))
            } else {
                experimentObject.timelineEvents = experimentObject.timelineEvents.plus(Pair("makeAStepNote", "${experimentObject.selectedStep +1} | ${LocalDateTime.now()}"))
            }
        }
    }
    private fun sendInternetToFlutter(available: Boolean){
        runOnUiThread {
            activityChannel.invokeMethod("isInternetAvailable", available)
        }
    }

    /*========================= LISTENER ===========================*/
    override fun onPlayerError(error: PlaybackException) {
        print("[EXOPLAYER] Error during Playback : $error")
    }

    override fun onPlayerStateChanged(playWhenReady: Boolean, playbackState: Int) {
        logger.i(logTag, "Playback State changed:..")
        when(playbackState) {
            Player.STATE_IDLE -> { logger.i(logTag, "[${Thread.currentThread().name}] Playback finished.") }
            Player.STATE_READY -> { logger.i(logTag, "[${Thread.currentThread().name}] Ready for Playback") }
            Player.STATE_ENDED -> { logger.i(logTag, "[${Thread.currentThread().name}] Finished playing all media.") }
            Player.STATE_BUFFERING -> { logger.i(logTag, "[${Thread.currentThread().name}] Buffering..") }
        }
    }
    private fun onIsBeepFinished() {
            if(this.playBleep == -1) {
                logger.i(logTag, "WTF MAN ON BEEP IS FINISHED")
                listeningForIntents = false;
                this.playBleep = 0
                logger.i(logTag, "${this.playBleep}")
                wakewordWaiting = true
                verifyMicrophoneStream()
            } else if(this.playBleep == 1) {
                this.playBleep = 0
                logger.i(logTag, "${this.playBleep}")
                if(NoteState.makingNote.value!!){
                    val randomName = (System.currentTimeMillis() / 1000).toString()
                    //@TODO: confirm getApplicationContext usage when app is closed
                    noteManager!!.start("${applicationContext.getExternalFilesDir(null)?.absolutePath}${File.separator}recording_${randomName}")
                } else {
                    listeningForIntents = true
                    verifyMicrophoneStream()
                }
            } else if(this.playBleep == 69){
                //PLAYING NOTE DO NOTHING
                this.playBleep = 0
                logger.i(logTag, "${this.playBleep}")
            }
    }


    override fun onPlaybackStateChanged(playbackState: Int) {
        logger.i(logTag, "Playback State changed:..")
        when(playbackState) {
            Player.STATE_IDLE -> { logger.i(logTag, "[${Thread.currentThread().name}] Playback finished.") }
            Player.STATE_READY -> { logger.i(logTag, "[${Thread.currentThread().name}] Ready for Playback") }
            Player.STATE_ENDED -> { logger.i(logTag, "[${Thread.currentThread().name}] Finished playing all media.") }
            Player.STATE_BUFFERING -> { logger.i(logTag, "[${Thread.currentThread().name}] Buffering..") }
        }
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
        return Uri.fromFile(cacheFile)
    }

    /* Passes string value directly to the Flutter notfiyClient function */
    fun notifyClient(message: String) {
        runOnUiThread {
            activityChannel.invokeMethod("notifyClient", message)
        }
    }
}