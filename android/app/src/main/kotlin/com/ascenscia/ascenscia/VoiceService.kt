package com.ascenscia.ascenscia

/*=========== MAIN DEPS ========*/
import android.app.*
import android.content.Context
import android.content.Intent
import android.media.AudioManager
import android.media.ToneGenerator
import android.net.Uri
import android.net.wifi.WifiManager
import android.os.*
import androidx.core.app.NotificationCompat
import androidx.lifecycle.MutableLiveData
import androidx.lifecycle.Observer
import com.ascenscia.ascenscia.NoteState.audioPath
import com.ascenscia.ascenscia.NoteState.recorded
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
import java.net.URI
import java.time.LocalDateTime
import java.util.*


class VoiceService : Service(), Player.Listener {

    inner class MyBinder : Binder() {
        // Return this instance of MyService so clients can call public methods
        val service: VoiceService
            get() =// Return this instance of MyService so clients can call public methods
                this@VoiceService
    }
    private val mBinder: IBinder = MyBinder()


    /*================== LIVE DATA OBSERVERS ==============*/
    private lateinit var microphoneObserver : Observer<Boolean>
    private lateinit var speechActive_Observer : Observer<Boolean>
    private lateinit var noteRecorded_Observer : Observer<Boolean>
    private lateinit var audioPath_Observer : Observer<String?>
    private lateinit var makingNote_Observer : Observer<Boolean?>
    /*============ OBJECTS AND SYSTEM MANAGERS ===========*/
    private var currentNote: NoteObject = NoteObject()
    private var experimentObject: ExperimentObject = ExperimentObject()
    private var jsonTokenizer: JSONTokener? = null
    private var mWakeLock: PowerManager.WakeLock? = null
    private var wifiLock: WifiManager.WifiLock? = null
    private var microphoneStream : MicrophoneStream? = null
    /*===================== SERVICE MANAGEMENT ====================*/
    private var audioEngine : AudioEngine? = null
    /*================= AZURE SDK ====================*/
    private var synthesizer: SpeechSynthesizer? = null
    private var intentRecognizer: SpeechRecognizer? = null
    private var keywordRecognizer: KeywordRecognizer? = null
    private var intentModel: LanguageUnderstandingModel? = LanguageUnderstandingModel.fromAppId("e76c5d71-abeb-4968-ac13-f92471a2a127")
    private var listeningForIntents: Boolean = false
    private var speechRecognitionConfig: SpeechConfig? = null
    private var speechSynthesisConfig: SpeechConfig? = null
    private var luisAppID : String = "" 
    private var audioConfiguration: AudioConfig? = null
    private var wakewordModel: KeywordRecognitionModel? = null
    private var sourceLanguageConfig : SourceLanguageConfig? = null

    private var azureTTSEndpoint : String = "" 
    private var azureSTTEndpoint : String = "" 
    private var onPremiseMode : Boolean = false 
    private var subscriptionKey : String = "" 
    private var region : String = "" 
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
    private var timerNotificationTwo : Boolean = false
    private var timerNotificationThree : Boolean = false
    private var labOperatorMode : Boolean = false
    private var noProtocolMode : Boolean = false
    private lateinit var timer: CountDownTimer
    private lateinit var timerTwo: CountDownTimer
    private lateinit var timerThree: CountDownTimer
    private var timeLeft : Int = 0
    private var timeLeftTwo : Int = 0
    private var timeLeftThree : Int = 0
    private var timerRunning : Boolean = false
    private var timerTwoRunning : Boolean = false
    private var timerThreeRunning : Boolean = false
    private var intentOverride : Boolean = false
    //private var abbreviationsList : List<String> = listOf("A1", "A2", "A3", "A4", "A5", "A6", "A6", "A7", "A8", "A9", "A10", "A11", "A12", "B1", "B2", " B3", "B4", "B5", "B6", "B7", "B8", "B9", "B10", "B11", "B12", "C1", "C2", "C3", "C4", "C5", "C6", "C7", "C8", "C9", "C10", "C11", "C12", "D1", "D2", "D3", "D4", "D5", "D6", "D7", "D8", "D9", "D10", "D11", "D12", "E1", "E2", "E3", "E4", "E5", "E6", "E7", "E8", "E9", "E10", "E11", "E12", "F1", "F2", "F3", "F4", "F5", "F6", "F7", "F8", "F9", "F10", "F11", "F12", "G1", "G2", "G3", "G4", "G5", "G6", "G7", "G8", "G9", "G10", "G11", "G12", "H1", "H2", "H3", "H4", "H5", "H6", "H7", "H8", "H9", "H10", "H11", "H12")
    //private var errorMessages = setOf<String>("Sorry I didn't get that", "You can't make a step note until you start the protocol.", "I can't recognize this number.", "I can't find a step with this number", "This experiment doesn't have a protocol", "There are no steps before this one.", "There are no steps after this one.", "Sorry I didn't get that")
    private var positivePhrases : Set<String> =
        setOf("How can I help?", "What is your note?", "What is your step note?", "¿Cuál es su nota?", "Wie lautet Ihre Notiz?", "Quelle est votre note?", "¿Cuál es su nota de paso?", "Wie lautet Ihre Schrittnotiz", "Quelle est votre note d'étape ?")
    private var negativePhrases : Set<String> = setOf("Sorry I didn't get that", "This was not the intent you should speak.", "Starting timer", "Your note has been saved", "Invalid sample number", "Maximum number of timers reached",
    "Número de muestra no válido", " Ungültige Musternummer", "Numéro d'échantillon non valide",
    "Invalid timer number", "Número de temporizador no válido"," Ungültige timer nummer", "Numéro de minuterie non valide",
    "Número máximo de temporizadores alcanzado", "Maximale Anzahl von Timern erreicht", "Nombre maximum de temporisations atteint",
    "Désolé, je n'ai pas compris.", "Entschuldigung, das habe ich nicht verstanden.", "Perdón, no lo entendí", 
    "Tu nota ha sido guardada", "Ihre Notiz wurde gespeichert", "Votre note a été enregistrée", 
    "Timer 1 cancelled", "temporizador 1 cancelado", "Timer 1 abgebrochen", "Minuterie 1 annulée",
    "Timer 2 cancelled", "temporizador 2 cancelado", "Timer 2 abgebrochen", "Minuterie 2 annulée",
    "Timer 3 cancelled", "temporizador 3 cancelado", "Timer 3 abgebrochen", "Minuterie 3 annulée",)
    private var nuetralPhrases: Set<String> = setOf("Timer 1 has ended", "Timer 2 has ended", "Timer 3 has ended", 
    "Temporizador 1 ha terminado", "Temporizador 2 ha terminado", "Temporizador 3 ha terminado",
     "Timer 1 ist abgelaufen",  "Timer 2 ist abgelaufen",  "Timer 3 ist abgelaufen",
      "Minuterie 1 est terminée", "Minuterie 2 est terminée", "Minuterie 3 est terminée", )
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

    override fun onBind(p0: Intent?): IBinder {
        logger.i(logTag, "ON BIND CALLED")
        return mBinder 
    }

    /*fun onServiceConnected() {

        logger.i(logTag, "ONSERVICECONNECTED CALLED")
        voiceService = this
        startVoiceAssisant()
    }*/
    private fun startVoiceAssisant(){
            logger.i(logTag, "[Voice Service] Starting Foreground Service..")
            startForeground(1, notificationToDisplayServiceInfor())
            microphoneStream?.start()
    }
    fun stopVoiceAssisant(){
       // if(isServiceActive) {
           // isServiceActive = false
            logger.i(logTag, "[Voice Service] Stopping Foreground Service & Removing accessability")
            releaseAzure()
            microphoneStream?.close()
            noteManager?.stop()
            noteManager = null
            audioEngine?.release()
            this.stopForeground(STOP_FOREGROUND_REMOVE) //Remove ourselves from the notification bar
            //this.disableSelf()
            this.stopSelf() //Remove ourselves from the RAM
       // }
    }
    override fun onRebind(intent: Intent?) {
        super.onRebind(intent)
        logger.i(logTag, "[VOICE SERVICE] Voice Service is now RE-BINDED to MainActivity")
    }


    override fun onUnbind(intent: Intent?): Boolean {
        logger.i(logTag, "ONUNBIND CALLED")
        stopVoiceAssisant()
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
        dir = applicationContext.getExternalFilesDir(null)
        audioEngine = AudioEngine(applicationContext)
        microphoneStream = MicrophoneStream.instance
        microphoneStream?.initMic()

        //audioConfiguration?.impl.
        val pm : PowerManager = getSystemService(Context.POWER_SERVICE) as PowerManager
        this.mWakeLock = pm.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "elementa:wakelock")
        this.mWakeLock?.acquire(10*60*1000L)
        wifiLock = (getSystemService(Context.WIFI_SERVICE) as WifiManager)
            .createWifiLock(WifiManager.WIFI_MODE_FULL_HIGH_PERF, "elementa:wifilock")

        wifiLock?.acquire()
        /*============ MAIN INITILIAZATION ===============*/
        
        val first = Uri.parse("asset:///positive-beep.wav")
        val second = Uri.parse("asset:///negative-beep.wav")
        positiveBeep = MediaItem.fromUri(first)
        negativeBeep = MediaItem.fromUri(second)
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
            if(call.method == "protocolStarted"){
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
                logger.i(logTag, "catch wakeword $catchWakeword")
            }
            else if (call.method == "loadState") {
                jsonTokenizer = JSONTokener(call.arguments as String?)
                experimentJSON = jsonTokenizer?.nextValue() as JSONObject
                experimentObject.selectedStep = experimentJSON!!.getInt("selectedStep")
                experimentObject.didModifyExperiment = experimentJSON!!.getBoolean("didModifyExperiment")
                val protocolArray = experimentJSON!!.getJSONArray("protocolSteps")
                val sampleArray = experimentJSON!!.getJSONArray("samples")
                experimentObject.protocolCount = experimentJSON!!.getInt("protocolCount")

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
                experimentObject.protocolSteps = arrayOf()
                experimentObject.protocolStepCount = protocolArray.length()
                for (i in 0 until protocolArray.length()) {
                    str = protocolArray[i] as String
                   // val x = protocolArray.getJSONObject(i)
                  //  str = x.getString("")
                    experimentObject.protocolSteps = experimentObject.protocolSteps.plusElement(str)
                }
                
                //logger.i(logTag, "index: ${experimentObject.selectedStep} protocols = ${experimentObject.protocols} notes = ${experimentObject.protocolStepCount} samples= ${experimentObject.samples}")

            } else if (call.method == "startVoiceAssistant") {
                    togglePipeline(true)
            }
            else if(call.method == "setWakeword"){
                val str = call.arguments as String
                try {
                    wakewordModel = KeywordRecognitionModel.fromFile(copyAssetToCacheAndGetFilePath(str)!!.path)
                    CURRENT_WAKEWORD = str
                    result.success(true)
                }
                catch (e : FlutterException){
                    result.success(false)
                }
            }
            else if(call.method == "setAzureConfig"){
                val args = call.arguments as? HashMap<String, Any>
                var success = false 
                args?.let {
                    logger.i(logTag, args.toString())
                    onPremiseMode = args["onPremiseMode"] as? Boolean ?: false
                    if (!onPremiseMode) {
                        subscriptionKey = args["subscriptionKey"] as? String ?: "failure"
                        region = args["region"] as? String ?: ""
                    } else {
                        azureTTSEndpoint = args["azureTTSEndpoint"] as? String ?: "failure"
                        azureSTTEndpoint = args["azureSTTEndpoint"] as? String ?: "failure"
                    }
                    success = true
                }
                result.success(success) 
            }
            else if(call.method == "setSTTEndpoint"){
                azureSTTEndpoint = call.arguments as String
            }
            else if(call.method == "setLanguage"){
                val str = call.arguments as String
                intentModel = LanguageUnderstandingModel.fromAppId(LANGUAGE_APPIDS[str]!!)
                CURRENT_LANGUAGE = str 
                speechRecognitionConfig?.speechRecognitionLanguage = str
                sourceLanguageConfig = SourceLanguageConfig.fromLanguage(str)
            // @TODO Rayyan if you want to refactor this is where i places the code
            } else if(call.method == "setVoiceSpeed"){
                val str = call.arguments as String
                CURRENT_VOICE_SPEED = str 
            }else if(call.method == "setLabOperatorMode"){
                labOperatorMode = call.arguments as Boolean
            } 
            else if(call.method == "setNoProtocolMode"){
                noProtocolMode = call.arguments as Boolean
            }else if(call.method == "setLanguageTTS"){
                val str = call.arguments as String
                CURRENT_TTS_LANGUAGE = str 
            }
            else if(call.method == "setProtocolLanguageTTS"){
                val str = call.arguments as String
                CURRENT_PROTOCOL_TTS_LANGUAGE = str 
            }
            else if(call.method == "transcribeNote"){
                val str = call.arguments as String
                logger.i(logTag, "Flutter wants to transcribe $str")
                getTextFromWav(str, result)
            }
            else if(call.method == "deleteFile"){
                val path = call.arguments as String
                logger.i(logTag, "Flutter wants to delete file $path")
                val file = File(path)
                result.success(file.delete())
            }
            else if(call.method == "releaseAzure"){
                releaseAzure()
                stopSelf()
            }
            else if (call.method == "overrideWakeword") {
                wakewordOverride = true
                keywordRecognizer?.stopRecognitionAsync()
                keywordActivated()
            }
            else if (call.method == "stopNote") {
                manuallyStopNote()
            } else if (call.method == "cancelTimer") {
                val args = call.arguments as? HashMap<String, Any>
                val index = args?.get("index") as? Int 
                val silentKill = args?.get("silentKill") as? Boolean
                stopTimer(index!!, silentKill!!)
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
        logger.i(logTag, "SERVICE CREATED")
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
        initializeKeywordRecognizer()
        initializeIntentRecognizer()
        noteManager?.setMicrophoneStream(microphoneStream!!)
    }
    private fun initializeAudioConfig(){
        audioConfiguration = AudioConfig.fromStreamInput(microphoneStream!!)
        val logFile = File(dir, "logfile_audio.txt")
        audioConfiguration?.setProperty(PropertyId.Speech_LogFilename, logFile.absolutePath)
        audioConfiguration!!.setProperty(PropertyId.SpeechServiceConnection_EnableAudioLogging, "true")

    }
    private fun initializeKeywordRecognizer(){
        wakewordModel = KeywordRecognitionModel.fromFile(copyAssetToCacheAndGetFilePath(CURRENT_WAKEWORD)!!.path)
        keywordRecognizer = KeywordRecognizer(audioConfiguration)

        keywordRecognizer!!.recognized.addEventListener { _, _ -> this.keywordActivated() }
        keywordRecognizer!!.canceled.addEventListener { _, e -> this.wakewordCancelled(e) }
    }
    private fun initializeIntentRecognizer(){
        speechRecognitionConfig?.speechRecognitionLanguage = CURRENT_LANGUAGE
        intentRecognizer = SpeechRecognizer(speechRecognitionConfig!!, audioConfiguration)
        intentRecognizer!!.recognized.addEventListener { _, e -> handleIntentSpeechRecognized(e) }
        intentRecognizer!!.canceled.addEventListener { _, e -> handleIntentCancelled(e) }

        luisAppID = if(labOperatorMode){
            "b2c76734-0400-4dba-a53f-a4268d3c97bb"
        } else {
            LANGUAGE_APPIDS[CURRENT_LANGUAGE]!!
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
            .setContentTitle("Ascenscia Voice Service")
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
                logger.i(logTag, "Loading Azure Resources..") 
                sourceLanguageConfig = SourceLanguageConfig.fromLanguage("en-US")
                if(onPremiseMode){
                    speechRecognitionConfig = SpeechConfig.fromHost(URI(azureSTTEndpoint))
                    speechSynthesisConfig = SpeechConfig.fromHost(URI(azureTTSEndpoint))
                } else {
                    speechRecognitionConfig = SpeechConfig.fromSubscription(subscriptionKey, region)
                    speechSynthesisConfig = SpeechConfig.fromSubscription(subscriptionKey, region)
                }
                speechSynthesisConfig?.speechSynthesisVoiceName = "en-US-JennyNeural"
                val logFile = File(dir, "logfile_speech.txt")
                speechSynthesisConfig?.setProperty(PropertyId.Speech_LogFilename, logFile.absolutePath)
                wakewordModel = KeywordRecognitionModel.fromFile(copyAssetToCacheAndGetFilePath("ascenscia.table")!!.path)
                speechRecognitionConfig!!.enableAudioLogging()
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
                    if(!IS_INTERNET_AVAILABLE){
                        //@TODO: Play audio file with "No internet"
                        logger.i(logTag, "Tried to Refresh Recognizers with no internet!")
                    } else {
                        //Restart lifecycle
                        if(listeningForIntents){
                            listeningForIntents = false
                            logger.i(logTag,"Listening for Intents..")
                            intentRecognizer!!.recognizeOnceAsync()
                        } else if(wakewordWaiting) {
                            updateSpinnerUI(false)
                            wakewordWaiting = false
                            logger.i(logTag, "Listening for Wakeword..")
                            keywordRecognizer!!.recognizeOnceAsync(wakewordModel)
                        }
                    }
                    
                }
            }
        }
        microphoneReady.observeForever(microphoneObserver)
        /*============== NOTE RECORDED TO BUFFER ===========*/
         noteRecorded_Observer = Observer<Boolean> { noteRecorded ->
            if (noteRecorded == true) {
                speakText(YOUR_NOTE_HAS_BEEN_SAVED[CURRENT_TTS_LANGUAGE]!!)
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
                    speakText(TIMER_ONE_HAS_ENDED[CURRENT_TTS_LANGUAGE]!!)
                } else if(timerNotificationTwo){
                    timerNotificationTwo = false
                    speakText(TIMER_TWO_HAS_ENDED[CURRENT_TTS_LANGUAGE]!!)
                } else if(timerNotificationThree){
                    timerNotificationThree = false
                    speakText(TIMER_THREE_HAS_ENDED[CURRENT_TTS_LANGUAGE]!!)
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
            keywordRecognizer?.stopRecognitionAsync()
            keywordRecognizer?.close()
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
    private fun keywordActivated() {
            isWakewordActive = false
            wakewordWaiting = false
            updateSpinnerUI(true)
            howCanIHelp()
        }
        
    private fun wakewordCancelled(event: SpeechRecognitionCanceledEventArgs) {
        logger.i(
            logTag,
            "Wakeword was cancelled. ${event.reason} ${event.errorDetails} ${event.errorCode}"
        )
            isWakewordActive = false
            //Unless we attempted a shutdown or overrided the wakeword, attempt to restart
            when {
                incorrectClosure -> {
                    keywordRecognizer?.close()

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

    /*============================== WAV-TO-TEXT ============================*/
    /* Azure ASR Function */
    private fun getTextFromWav(audioPath: String, result: MethodChannel.Result) {
        var currentNoteTranscriptConcat = ""
        val audioConfig: AudioConfig = AudioConfig.fromWavFileInput(audioPath)
        try {
            val noteRecognizer = SpeechRecognizer(speechRecognitionConfig!!, sourceLanguageConfig, audioConfig)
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
        audioEngine?.requestAudioFocus()
        speechActive.postValue(true)
        currentSpeech = s
        speechSynthesisConfig?.speechSynthesisLanguage = CURRENT_TTS_LANGUAGE
        speechSynthesisConfig?.speechSynthesisVoiceName = LANGUAGE_SPEAKER[CURRENT_TTS_LANGUAGE]!!
            synthesizer = SpeechSynthesizer(speechSynthesisConfig)
            
           // val fut = synthesizer?.getVoicesAsync().await()
               // logger.i(logTag, fut.toString())
            synthesizer!!.SynthesisCompleted.addEventListener { _, _ ->
                synthesisCompletedEventHandler()
            }
            //android.os.Process.setThreadPriority(android.os.Process.THREAD_PRIORITY_AUDIO) 
            synthesizer?.SpeakTextAsync(s)

    }
    
        /*============================== TEXT-TO-SPEECH PROTOCOL ===========================*/
        private fun speakTextProtocolStep(s: String) {
            audioEngine?.requestAudioFocus()
         val cleanText = s.replace("_", " ").replace("&", "and ").replace("'", "&apos ").replace(">", "&gt ").replace("<", "&lt ").replace("\"", "&quot ")
         val ssml = """
            <speak version="1.0" xmlns="http://www.w3.org/2001/10/synthesis" xml:lang="$CURRENT_PROTOCOL_TTS_LANGUAGE">
                <voice name="${LANGUAGE_SPEAKER[CURRENT_PROTOCOL_TTS_LANGUAGE]!!}">
                    <lexicon uri="https://lexiconssml.blob.core.windows.net/lexicon/lexicon.xml"/>
                    <prosody rate="${CURRENT_VOICE_SPEED}.00%" pitch="+0Hz">
                        $cleanText
                    </prosody>
                </voice>
            </speak>
            """
        speechActive.postValue(true)
        currentSpeech = s
            speechSynthesisConfig?.speechSynthesisLanguage = CURRENT_PROTOCOL_TTS_LANGUAGE
            speechSynthesisConfig?.speechSynthesisVoiceName = LANGUAGE_SPEAKER[CURRENT_PROTOCOL_TTS_LANGUAGE]!!
            synthesizer = SpeechSynthesizer(speechSynthesisConfig)

           // val fut = synthesizer?.getVoicesAsync().await()
            // logger.i(logTag, fut.toString())
            synthesizer!!.SynthesisCompleted.addEventListener { _, _ ->
                synthesisCompletedEventHandler()
            }
            //android.os.Process.setThreadPriority(android.os.Process.THREAD_PRIORITY_AUDIO) 
            synthesizer?.SpeakSsmlAsync(ssml)
    }

    /*============================ HOW CAN I HELP BEEP REPLACEMENT ===========*/
    /* This function is used to inject a TONE/WAV beep into the TTS-Intent command cycle
    */
    private fun howCanIHelp() {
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
        logger.i(logTag, lastSpoken)
        synthesizer?.close()
        audioEngine?.releaseAudioFocus()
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
    private fun handleIntentCancelled(e: SpeechRecognitionCanceledEventArgs){
        logger.i(logTag, "Intent Recognizer was cancelled. ${e.reason} ${e.errorDetails}")
        if(incorrectClosure) {
            intentRecognizer?.close()
        }
    }
    private fun handleIntentSpeechRecognized(event: SpeechRecognitionEventArgs){
        val result = event.result
        if(result.text == ""){
            handleIntentRecognized("", null, null)
        } else {
            logger.i(logTag, "Sending ${result.text} to Flutter...")
            callLuisAPI(result.text) 
        }
        
    }
    private fun callLuisAPI(query: String){
        val input : HashMap<String, Any> = hashMapOf() 
        input["query"] = query 
        input["luisAppID"] = luisAppID 

        runOnUiThread {
            activityChannel.invokeMethod("predictLUIS", Gson().toJson(input), object: MethodChannel.Result {
                override fun success(result: Any?) {
                    println("MethodChannel.Result， success: $result")
                    val mappedResult: HashMap<String, Any> = result as HashMap<String, Any>
                    val intent = mappedResult["intent"] 
                    val number = mappedResult["number"]
                    val secondNumber = mappedResult["secondNumber"] 
                    handleIntentRecognized(intent as String, number as? Int, secondNumber as? Int) 
                }

                override fun error(errorCode: String, errorMessage: String?, errorDetails: Any?) {
                    println("callFlutterMethod error: $errorCode, $errorMessage,$errorDetails")
                }

                override fun notImplemented() {
                    throw Throwable("Android side not implebnted for Call LUIS API") 
                }
            }) 
        }
    }
    private fun handleIntentRecognized(intent: String, number: Int?, secondNumber: Int?) {
        logger.i(logTag, intent) 
        logger.i(logTag, number.toString()) 
        wakewordOverride = false //No longer in a state of overriding
        val b = Bundle()
        firebaseAnalytics.logEvent(intent, b)
        //val timeStamp: String = SimpleDateFormat("yyyyMMdd_HHmmss").format(Date())
        //runOnUiThread(java.lang.Runnable {
            if(intentFilter != null){
                if(intent != intentFilter) {
                    logger.i(logTag, "ENABLED BUT NO INTENT FOUND")
                    //Filter is enabled and the intent was NOT valid, utilize empty-block to restart lifecycle
                    speakText("This was not the command you should say.") //No intent recognized
                } else {
                    //Filter is enabled and the intent was valid
                    logger.i(logTag, "THE INTENT WAS FOUND")
                    runOnUiThread {
                        activityChannel.invokeMethod("intentCaught", null) 
                    }
                    if(intentFilter == "makeANote"){
                        makeANote()
                    }
                    intentFilter = null
                }
                return  //Exit routine
            }
            if(intent  == "secretSalsa"){
                speakText("Everybody say way hoe. way hoe")
            }
            else if(intent  == "None"){
                //speakText("Sorry, I didn't get that.")
                speakText(SORRY_I_DIDNT_GET_THAT[CURRENT_TTS_LANGUAGE]!!)
            
            } else if (intent == "makeANote") {
                makeANote()
            } 
            // LABOPERATOR COMMANDS
            // @TODO Rayyan if you want to refactor this is where i places the code

            else if (intent == "continue") {
                speakText("performing continue command for this substep")
                runOnUiThread {
                        activityChannel.invokeMethod("labOperatorCommand", "continue")
                }
            }
            else if (intent == "confirm") {
                speakText("performing confirm command for this substep")
                runOnUiThread {
                        activityChannel.invokeMethod("labOperatorCommand", "confirm")
                }
            }
            else if (intent == "done") {
                speakText("performing done command for this substep")
                runOnUiThread {
                        activityChannel.invokeMethod("labOperatorCommand", "done")
                }
            }
            else if (intent == "tare") {
                speakText("performing tare command for this substep")
                runOnUiThread {
                        activityChannel.invokeMethod("labOperatorCommand", "set_zero")
                }
            }
            else if (intent == "print") {
                speakText("performing print command for this substep")
                   runOnUiThread {
                        activityChannel.invokeMethod("labOperatorCommand", "print")
                }
            }

            // LABOPERATOR DEMO IUTA COMMANDS
            else if (intent == "weiter") {
                speakText("Wir gehen jetzt weiter in das protokoll")
                runOnUiThread {
                        activityChannel.invokeMethod("labOperatorCommand", "print")
                }
            }
            else if (intent == "uberspringen") {
                speakText("OK, ich überspringe diese sub-step")
                runOnUiThread {
                        activityChannel.invokeMethod("labOperatorCommand", "next")
                }
            }
            else if (intent == "bestatigen") {
                speakText("Bestätigen")
                   runOnUiThread {
                        activityChannel.invokeMethod("labOperatorCommand", "print")
                }
            } else if (intent == "pause") {
                speakText("Ich pausiere diese workflow")
                   runOnUiThread {
                        activityChannel.invokeMethod("labOperatorWorkflowRunStatePatch", false)
                }
            } else if (intent == "start") {
                speakText("Ich starte diese workflow")
                   runOnUiThread {
                        activityChannel.invokeMethod("labOperatorWorkflowRunStatePatch", true)
                }
            } else if (intent == "sendNote") {
                speakText("Die notiz wird nach LabOperator gesended")
                   runOnUiThread {
                        activityChannel.invokeMethod("labOperatorSendNotes", null)
                }
            } else if (intent == "startProtocol") {
                if(experimentObject.protocolCount > 0) {
                    experimentObject.selectedStep = 0
                    experimentObject.timelineEvents = experimentObject.timelineEvents.plus(Pair(intent, "| ${LocalDateTime.now()}"))
                    //activityChannel.invokeMethod("selectedIndex", experimentObject.selectedStep) //Update UI
                    experimentObject.didModifyExperiment = true
                    experimentObject.experimentStarted = true
                    speakTextProtocolStep(experimentObject.protocolSteps[0])
                    updateUI()
                } else {
                    logger.i(logTag, "[DEBUG] Invoking Start Protocol (no protocols found)")
                    speakText(THIS_EXPERIMENT_DOESNT_HAVE_A_PROTOCOL[CURRENT_TTS_LANGUAGE]!!)
                }
            } else if (intent == "makeAStepNote") {
                if(experimentObject.selectedStep <0){
                    speakText(YOU_CANT_MAKE_A_STEPNOTE[CURRENT_TTS_LANGUAGE]!!)
                } else {
                    currentNote = NoteObject()
                    currentNote.isStepNote = true
                    currentNote.stepNumber = experimentObject.selectedStep
                    experimentObject.pendingNoteCount++
                    speakText(WHAT_IS_YOUR_STEP_NOTE[CURRENT_TTS_LANGUAGE]!!)
                    NoteState.makingNote.postValue(true)
                    NoteState.startRecording = true
                    updateStopButtonUI(true)
                    updateUI()
                }
            } else if (intent == "next") {
                when {
                    experimentObject.selectedStep < 0 -> {
                        speakText(YOU_DID_NOT_START_THE_PROTOCOL[CURRENT_TTS_LANGUAGE]!!)
                    }
                    experimentObject.selectedStep >= experimentObject.protocolStepCount-1 -> {
                        speakText(THERE_ARE_NO_STEPS_AFTER[CURRENT_TTS_LANGUAGE]!!)
                    }
                    else -> {
                        experimentObject.didModifyExperiment = true
                        experimentObject.timelineEvents = experimentObject.timelineEvents.plus(Pair(intent, "Stepped from ${experimentObject.selectedStep+1} to ${experimentObject.selectedStep+1+1} | ${LocalDateTime.now()}"))
                        experimentObject.selectedStep++
                        updateUI()
                        speakTextProtocolStep(experimentObject.protocolSteps[experimentObject.selectedStep])
                        //activityChannel.invokeMethod("selectedIndex", experimentObject.selectedStep) //Update UI
                    }
                }
            } else if (intent == "previous") {
                when {
                    experimentObject.selectedStep < 0 -> {
                        speakText(YOU_DID_NOT_START_THE_PROTOCOL[CURRENT_TTS_LANGUAGE]!!)
                    }
                    experimentObject.selectedStep == 0 -> {
                        speakText(THERE_ARE_NO_STEPS_BEFORE[CURRENT_TTS_LANGUAGE]!!)
                    }
                    else -> {
                        experimentObject.didModifyExperiment = true
                        experimentObject.timelineEvents = experimentObject.timelineEvents.plus(Pair(intent, "Stepped from ${experimentObject.selectedStep+1} to ${experimentObject.selectedStep+1-1} | ${LocalDateTime.now()}"))
                        experimentObject.selectedStep--
                        updateUI()
                        speakTextProtocolStep(experimentObject.protocolSteps[experimentObject.selectedStep])
                        //activityChannel.invokeMethod("selectedIndex", experimentObject.selectedStep) //Update UI //@TODO: Create updateUI function that is toggled when UI active ONLY
                    }
                }
            } else if (intent == "repeat") {
                if(experimentObject.selectedStep < 0){
                    speakText(YOU_DID_NOT_START_THE_PROTOCOL[CURRENT_TTS_LANGUAGE]!!)
                } else {
                    updateUI()
                    speakTextProtocolStep(experimentObject.protocolSteps[experimentObject.selectedStep])
                }
            } else if (intent == "help") {
                speakText("I can help you in a lot of ways.. First you have to start your experiment by saying Start Protocol" +
                    "Navigate your protocol with the commands Next Previous and Repeat..." +
                    "You can also jump to a step by saying Jump to.. followed by the step you want to navigate to" +
                    " Make notes by saying Make a note... or Make a note on a certain step by saying" +
                    "Make a step note.. You can always check the help section, which is on the top right of this screen." +
                    "I hope you have a wonderful experiment!")
            } else if (intent == "jump") {
                if(experimentObject.selectedStep == -1){
                    speakText(YOU_DID_NOT_START_THE_PROTOCOL[CURRENT_TTS_LANGUAGE]!!)
                } else {
                    if (number != null) {
                        if(number > -1 && number -1 < experimentObject.protocolStepCount) {
                            experimentObject.timelineEvents = experimentObject.timelineEvents.plus(Pair(intent, "Jumped from ${experimentObject.selectedStep + 1} to ${number} | ${LocalDateTime.now()}"))
                            experimentObject.selectedStep = number -1
                            experimentObject.didModifyExperiment = true
                            updateUI()
                            speakTextProtocolStep(experimentObject.protocolSteps[experimentObject.selectedStep])
                        } else {
                            speakText(INVALID_STEP_NUMBER[CURRENT_TTS_LANGUAGE]!!)
                        }
                    } else {
                        speakText(SORRY_I_DIDNT_GET_STEP_NUMBER[CURRENT_TTS_LANGUAGE]!!)
                    }
                }

            } else if (intent == "switchProtocol") {
                logger.i(logTag, "Switching protocol was called") 
                logger.i(logTag, "${experimentObject.protocolCount}") 
                if ( number != null  && number > 0 && number.minus(1) < experimentObject.protocolCount) {
                speakText("Switching to protocol ${number}")
                    runOnUiThread {
                        activityChannel.invokeMethod("switchProtocol", number.minus(1))
                    } 
                }
                else 
                {
                    speakText("No protocol found with this number") //TODO ADD MULITLANGUAGE
                }
            }else if (intent == "sampleSearch") {
                if ( number != null  && number > 0 && number.minus(1) < experimentObject.sampleCount) {
                         experimentObject.timelineEvents = experimentObject.timelineEvents.plus(Pair(intent, "Searched for sample $number | ${LocalDateTime.now()}"))
                        updateUI()
                        var finalStr = "${YOUR_SAMPLE_WITH_NAME[CURRENT_TTS_LANGUAGE]!!} ${experimentObject.samples[number.minus(1)].name} ${IS_LOCATED_AT[CURRENT_TTS_LANGUAGE]!!} "
                    if(experimentObject.samples[number.minus(1)].location != "Location undefined") { finalStr += "${experimentObject.samples[number.minus(1)].location} .. "}
                        if(experimentObject.samples[number.minus(1)].locationDrawer != "Drawer undefined") { finalStr += "${experimentObject.samples[number.minus(1)].locationDrawer} .. "}
                        if(experimentObject.samples[number.minus(1)].locationBox != "Box undefined") { finalStr += "${experimentObject.samples[number.minus(1)].locationBox} .. " }
                        if(experimentObject.samples[number.minus(1)].locationPosition != -1) { finalStr += "Position ${experimentObject.samples[number.minus(1)].locationPosition}." }
                        speakText(finalStr) //Non-Nuetral phrase restarts lifecycle
                    } else {
                        speakText(INVALID_SAMPLE_NUMBER[CURRENT_TTS_LANGUAGE]!!)
                    }
            }
            else if (intent == "setTimer") {
                if(!timerRunning){
                    setTimer(number!!, secondNumber!!, 1, false)
                } else{
                    if(!timerTwoRunning){
                            setTimer(number!!, secondNumber!!, 2, false)   
                        } else{
                            if(!timerThreeRunning){
                                    setTimer(number!!, secondNumber!!, 3, false)
                            } else {
                                    speakText(MAXIMUM_TIMERS_REACHED[CURRENT_TTS_LANGUAGE]!!)
                            }
                        }
                    }  
            } else if (intent == "setTimerSeconds") {
                    if(!timerRunning){
                        setTimer(number!!, secondNumber!!, 1, true)
                        } else{
                        if(!timerTwoRunning){
                            setTimer(number!!, secondNumber!!, 2, true)   
                        } else{
                            if(!timerThreeRunning){
                                    setTimer(number!!, secondNumber!!, 3, true)
                            } else {
                                    speakText(MAXIMUM_TIMERS_REACHED[CURRENT_TTS_LANGUAGE]!!)
                            }
                        }
                    }
            } 
            else if (intent == "timerUpdate") {
                var timerUpdate = "";
                if(timerRunning){
                    val timeLeftinMinutes = (timeLeft / 1000) / 60
                    val timeLeftinSeconds = (timeLeft / 1000) % 60
                    if ( timeLeftinMinutes > 0) {
                        timerUpdate += "Timer 1: ${THERE_ARE[CURRENT_TTS_LANGUAGE]!!} $timeLeftinMinutes ${MINUTES_AND[CURRENT_TTS_LANGUAGE]!!} $timeLeftinSeconds ${SECONDS_LEFT[CURRENT_TTS_LANGUAGE]!!}. "
                    } else {
                        timerUpdate += "Timer 1: ${THERE_ARE[CURRENT_TTS_LANGUAGE]!!} $timeLeftinMinutes ${MINUTES_AND[CURRENT_TTS_LANGUAGE]!!} $timeLeftinSeconds ${SECONDS_LEFT[CURRENT_TTS_LANGUAGE]!!}. "
                    }
                }

                if(timerTwoRunning){
                    val timeLeftinMinutes = (timeLeftTwo / 1000) / 60
                    val timeLeftinSeconds = (timeLeftTwo / 1000) % 60
                    if ( timeLeftinMinutes > 0) {
                        timerUpdate += "Timer 2: ${THERE_ARE[CURRENT_TTS_LANGUAGE]!!} $timeLeftinMinutes ${MINUTES_AND[CURRENT_TTS_LANGUAGE]!!} $timeLeftinSeconds ${SECONDS_LEFT[CURRENT_TTS_LANGUAGE]!!}. "
                    } else {
                        timerUpdate += "Timer 2: ${THERE_ARE[CURRENT_TTS_LANGUAGE]!!} $timeLeftinMinutes ${MINUTES_AND[CURRENT_TTS_LANGUAGE]!!} $timeLeftinSeconds ${SECONDS_LEFT[CURRENT_TTS_LANGUAGE]!!}. "
                    }
                } 

                if(timerThreeRunning){
                    val timeLeftinMinutes = (timeLeftThree / 1000) / 60
                    val timeLeftinSeconds = (timeLeftThree / 1000) % 60
                    if ( timeLeftinMinutes > 0) {
                        timerUpdate += "Timer 3: ${THERE_ARE[CURRENT_TTS_LANGUAGE]!!} $timeLeftinMinutes ${MINUTES_AND[CURRENT_TTS_LANGUAGE]!!} $timeLeftinSeconds ${SECONDS_LEFT[CURRENT_TTS_LANGUAGE]!!}"
                    } else {
                        timerUpdate += "Timer 3: ${THERE_ARE[CURRENT_TTS_LANGUAGE]!!} $timeLeftinMinutes ${MINUTES_AND[CURRENT_TTS_LANGUAGE]!!} $timeLeftinSeconds ${SECONDS_LEFT[CURRENT_TTS_LANGUAGE]!!}"
                    }
                }
                
                if (timerUpdate != "") {
                    speakText(timerUpdate)
                } else {
                    speakText(THERE_IS_NO_TIMER_RUNNING[CURRENT_TTS_LANGUAGE]!!)
                }
            } else if (intent == "stopTimer") {
                if ( number != null  && number > 0 && number < 4){
                    if(timerRunning || timerTwoRunning || timerThreeRunning){
                        stopTimer(number, false)
                    } else {
                        speakText(THERE_IS_NO_TIMER_RUNNING[CURRENT_TTS_LANGUAGE]!!)
                    }
                } else{
                    // SOMETHING WITH NO NUMBER
                    speakText(INVALID_TIMER_NUMBER[CURRENT_TTS_LANGUAGE]!!);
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
                    //speakText("Sorry I didn't get that")
                    speakText(SORRY_I_DIDNT_GET_THAT[CURRENT_TTS_LANGUAGE]!!) //No intent recognized
                }
            }
        //}) //End of UI Thread
    } //End of Classify
     /*======================== TIMER CODE =========================*/
    private fun setTimer(number: Int, secondNumber: Int, timerNumber: Int, inSeconds: Boolean){
        if (number != -1) {
            var timeInMs = 0;
            if(inSeconds){
                timeInMs = number!! * 1000
            } else {
                timeInMs = number!! * 60 * 1000
            }
            if(inSeconds){
                speakText("Timer $timerNumber : ${STARTING_TIMER_FOR[CURRENT_TTS_LANGUAGE]!!} $number ${SECONDS[CURRENT_TTS_LANGUAGE]!!}")
            } else{
                if(secondNumber != -1 ) {
                    timeInMs = timeInMs + (secondNumber!! * 1000)
                    speakText("Timer $timerNumber : ${STARTING_TIMER_FOR[CURRENT_TTS_LANGUAGE]!!} $number ${MINUTES[CURRENT_TTS_LANGUAGE]!!} ${AND[CURRENT_TTS_LANGUAGE]!!} $secondNumber ${SECONDS[CURRENT_TTS_LANGUAGE]!!} ")
                } else{
                    speakText("Timer $timerNumber : ${STARTING_TIMER_FOR[CURRENT_TTS_LANGUAGE]!!} $number ${MINUTES[CURRENT_TTS_LANGUAGE]!!}")
                }
            } 
            logger.i(
                logTag,
                "[Set Timer Intent] Setting timer for ${timeInMs.toLong()} (ms)"
            )
            updateUI()
            if(timerNumber == 1){
                timerRunning = true
            } else if(timerNumber == 2){
                timerTwoRunning = true
            } else if(timerNumber == 3){
                timerThreeRunning = true
            }
            
            runOnUiThread {
                if(timerNumber == 1){
                timer = object : CountDownTimer(timeInMs.toLong(), 1000) {
                    override fun onTick(millisUntilFinished: Long) {
                        timeLeft = millisUntilFinished.toInt()
                        updateTimerUI(false, 1)
                    }
                    override fun onFinish() {
                        timeLeft = 0
                        timerRunning = false
                        logger.i(logTag, "[Set Timer Intent] Time ended.")
                        if (speechActive.value == true) {
                            timerNotification = true
                        } else {
                            speakText(TIMER_ONE_HAS_ENDED[CURRENT_TTS_LANGUAGE]!!)
                        }
                    }
                }.start()
                } else if(timerNumber == 2){
                    timerTwo = object : CountDownTimer(timeInMs.toLong(), 1000) {
                        override fun onTick(millisUntilFinished: Long) {
                            timeLeftTwo = millisUntilFinished.toInt()
                            updateTimerUI(false, 2)
                        }
    
    
                        override fun onFinish() {
                            timeLeftTwo = 0
                            timerTwoRunning = false
                            logger.i(logTag, "[Set Timer Intent] Time ended.")
                            if (speechActive.value == true) {
                                timerNotificationTwo = true
                            } else {
                                speakText(TIMER_TWO_HAS_ENDED[CURRENT_TTS_LANGUAGE]!!)
                            }
                        }
                    }.start()
                } else if(timerNumber == 3){
                    timerThree = object : CountDownTimer(timeInMs.toLong(), 1000) {
                        override fun onTick(millisUntilFinished: Long) {
                            timeLeftThree = millisUntilFinished.toInt()
                            updateTimerUI(false, 3)
                        }
    
    
                        override fun onFinish() {
                            timeLeftThree = 0
                            timerThreeRunning = false
                            logger.i(logTag, "[Set Timer Intent] Time ended.")
                            if (speechActive.value == true) {
                                timerNotificationThree = true
                            } else {
                                speakText(TIMER_THREE_HAS_ENDED[CURRENT_TTS_LANGUAGE]!!)
                            }
                        }
                    }.start()
            }
        else {
            speakText(SORRY_I_DIDNT_GET_THE_NUMBER_OF_MINUTES[CURRENT_TTS_LANGUAGE]!!)
        }
        }
    }
    }

    private fun stopTimer(number: Int, silentKill : Boolean){
        logger.i(logTag, "Stop timer called")
        when (number!!) {
            1 -> if (timerRunning) {
                timeLeft = 0
                timerRunning = false
                timer.cancel()
                updateTimerUI(true, 1)
                if(!silentKill){
                    if(speechActive.value == true) { 
                        timerNotification = true  } 
                        else {
                        speakText(TIMER_ONE_CANCELLED[CURRENT_TTS_LANGUAGE]!!)
                    }
                }
            }
            2 -> if (timerTwoRunning) {
                timeLeftTwo = 0
                timerTwoRunning = false
                timerTwo.cancel()
                updateTimerUI(true, 2)
                if(speechActive.value == true) { 
                    timerNotification = true  } 
                    else {
                    speakText(TIMER_TWO_CANCELLED[CURRENT_TTS_LANGUAGE]!!)
                }
            }
            3 -> if (timerThreeRunning) {
                timeLeftThree = 0
                timerThreeRunning = false
                timerThree.cancel()
                updateTimerUI(true, 3)
                if(speechActive.value == true) { 
                    timerNotification = true  } 
                    else {
                    speakText(TIMER_THREE_CANCELLED[CURRENT_TTS_LANGUAGE]!!)
                }
            }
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

    private fun updateTimerUI(stopTimer : Boolean, timerNumber: Int){
        if(attachedToUI){
            if(stopTimer){
                if(timerNumber == 1){
                    runOnUiThread{
                        activityChannel.invokeMethod("updateTimer", 0)
                    }

                } else if(timerNumber == 2){
                    runOnUiThread{
                        activityChannel.invokeMethod("updateTimerTwo", 0)
                    }

                } else if(timerNumber == 3){
                    runOnUiThread{
                        activityChannel.invokeMethod("updateTimerThree", 0)
                    }
                }
            } else {
                if(timerNumber == 1){
                    runOnUiThread{
                        activityChannel.invokeMethod("updateTimer", timeLeft/1000)
                    }

                } else if(timerNumber == 2){
                    runOnUiThread{
                        activityChannel.invokeMethod("updateTimerTwo", timeLeftTwo/1000)
                    }

                } else if(timerNumber == 3){
                    runOnUiThread{
                        activityChannel.invokeMethod("updateTimerThree", timeLeftThree/1000)
                    }
                }
            }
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
        speakText(WHAT_IS_YOUR_NOTE[CURRENT_TTS_LANGUAGE]!!)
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

    /*========================= LISTENER ===========================*/
    override fun onPlayerError(error: PlaybackException) {
        print("[EXOPLAYER] Error during Playback : $error")
    }

    @Deprecated("Deprecated in Java")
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
                listeningForIntents = false 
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