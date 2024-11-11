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
import android.provider.Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS
import android.provider.Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS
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
import com.microsoft.cognitiveservices.speech.*
import com.microsoft.cognitiveservices.speech.audio.AudioConfig
import com.microsoft.cognitiveservices.speech.intent.*
import io.flutter.plugin.common.FlutterException
import io.flutter.plugin.common.MethodCall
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

    private var bluetoothManager: BluetoothManager? = null
    private val mBinder: IBinder = MyBinder()

    private var synthesisCompletedEventHandler : (() -> Unit)? = null
    private var beepAudioFinishedPlaying : (() -> Unit)? = null
    private var intentCallback : ((SpeechRecognitionEventArgs) -> Unit)? = null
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
    private var speechRecognizer: SpeechRecognizer? = null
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
    private var questionPhrases : Set<String> = setOf("... This step contains a table, do you want to open it in table mode?", "do you want to sync this table with the ELN and go back to the protocol?")
    private var positivePhrases : Set<String> =
        setOf("How can I help?", "What is your note?", "What is your step note?", "¿Cuál es su nota?", "Wie lautet Ihre Notiz?", "Quelle est votre note?", "¿Cuál es su nota de paso?", "Wie lautet Ihre Schrittnotiz", "Quelle est votre note d'étape ?")
    private var makeANotePhrases : Set<String> = setOf("What is your note?", "What is your step note?", "¿Cuál es su nota?", "Wie lautet Ihre Notiz?", "Quelle est votre note?", "¿Cuál es su nota de paso?", "Wie lautet Ihre Schrittnotiz", "Quelle est votre note d'étape ?");
    private var negativePhrases : Set<String> = setOf("Sorry I didn't get that", "This was not the intent you should speak.", "Starting timer", "Your note has been saved", "Invalid sample number", "Maximum number of timers reached",
    "Número de muestra no válido", " Ungültige Musternummer", "Numéro d'échantillon non valide",
    "Invalid timer number", "Número de temporizador no válido"," Ungültige timer nummer", "Numéro de minuterie non valide",
    "Número máximo de temporizadores alcanzado", "Maximale Anzahl von Timern erreicht", "Nombre maximum de temporisations atteint",
    "Désolé, je n'ai pas compris.", "Entschuldigung, das habe ich nicht verstanden.", "Perdón, no lo entendí", 
    "Tu nota ha sido guardada", "Ihre Notiz wurde gespeichert", "Votre note a été enregistrée", 
    "Timer 1 cancelled", "temporizador 1 cancelado", "Timer 1 abgebrochen", "Minuterie 1 annulée",
    "Timer 2 cancelled", "temporizador 2 cancelado", "Timer 2 abgebrochen", "Minuterie 2 annulée",
    "Timer 3 cancelled", "temporizador 3 cancelado", "Timer 3 abgebrochen", "Minuterie 3 annulée",
        "There is no timer running", "No hay temporizador en marcha", "Es ist kein Timer aktiv", "Il n'y a pas de minuterie en marche",
    "Allright, staying here"
    )
    private var nuetralPhrases: Set<String> = setOf(
        "Timer 1 has ended", "Timer 2 has ended", "Timer 3 has ended",
        "Temporizador 1 ha terminado", "Temporizador 2 ha terminado", "Temporizador 3 ha terminado",
        "Timer 1 ist abgelaufen", "Timer 2 ist abgelaufen", "Timer 3 ist abgelaufen",
        "Minuterie 1 est terminée", "Minuterie 2 est terminée", "Minuterie 3 est terminée",
    )
    private var lastSpoken = ""
    private val logTag = javaClass.simpleName
    private var positiveBeep: MediaItem? = null
    private var negativeBeep: MediaItem? = null
    private var isWakewordActive: Boolean = false
    private var wakewordOverride : Boolean = false
    private var pendingSpinnerUpdateValue : Boolean? = null
    private var pendingStopButtonUpdateValue : Boolean = false
    public var voiceAssistantMode : String = "protocolMode"
    /*==================== METHOD CHANNELS ==============*/
    lateinit var voiceChannel: MethodChannel
    lateinit var uiChannel: MethodChannel
    lateinit var protocolChannel: MethodChannel
    lateinit var tableChannel: MethodChannel
    /*===================== BEEP TONES ==================*/
    private var positiveTone: ToneGenerator = ToneGenerator(AudioManager.STREAM_ALARM, 50)
    private var negativeTone: ToneGenerator = ToneGenerator(AudioManager.STREAM_ALARM, 50)

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        super.onStartCommand(intent, flags, startId)
        logger.i(logTag, "ONSTARTCOMMAND CALLED")
        return START_NOT_STICKY
    }

    override fun onDestroy() {
        logger.i(logTag, "ACCESSABILITY SERVICE ONDESTROY() CALLED")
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

    private fun startForegroundService(){
            logger.i(logTag, "[Voice Service] Starting Foreground Service..")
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

    private fun refreshMicrophoneStream(){
            //User switched between background and foreground, requiring us to reboot our microphone stream
            awaitingMicrophoneStreamReboot = false
            microphoneStream?.close()
            microphoneStream = null
            audioEngine?.setupMicrophoneInput()
            microphoneStream = MicrophoneStream.instance
            microphoneStream?.initMic(audioEngine?.setupMicrophoneInput())
            microphoneStream?.start()
    }

    private fun verifyMicrophoneStream() {
        if(awaitingMicrophoneStreamReboot){
            logger.i(logTag, "Previous recorder was on UI Thread, Re-creating for background mode")
            refreshMicrophoneStream()
        } else {
            logger.i(logTag, "Previous recorder is now invalid, recreating microphone")
            microphoneStream?.close()
            audioEngine?.setupMicrophoneInput()
            microphoneStream?.initMic(audioEngine?.setupMicrophoneInput())
            microphoneStream?.start()
        }
        refreshAudioSetup()
        triggerPipeline()
    }
    private var dir: File? = null
    fun tableChannelHandler(call: MethodCall, result: MethodChannel.Result) {
            val intent = call.method;
            logger.i(logTag, intent)
            if(intent == "recordCellValue") {
                logger.i(logTag, "[Table Mode] Recording Cell Value")
                speakText("What is the value?")
            } else if(intent == "TTS"){
                val speechText = call.arguments as String
                speakText(speechText)
            } else if(intent == "startWakeword"){
                playBleep = PipelineState.listenForWakeword
                keywordRecognizer!!.recognizeOnceAsync(wakewordModel)
              //  audioEngine!!.releaseAudioFocus()
            }
    }
    fun protocolChannelHandler(call: MethodCall, result: MethodChannel.Result) {
            val intent = call.method;
            
            logger.i(logTag, intent)
            if(intent  == "secretSalsa"){
                speakText("Everybody say way hoe. way hoe")
            }
            else if(intent  == "None"){
                logger.e(logTag, "Got None from flutter")
                speakText(SORRY_I_DIDNT_GET_THAT[CURRENT_TTS_LANGUAGE]!!)

            }
            else if(call.method == "setNoProtocolMode"){
                noProtocolMode = call.arguments as Boolean
            }
            else if (call.method == "TTS") {
                val transcript = call.arguments as String
                logger.i(logTag, "Got TTS called from Flutter with $transcript")
                speakText(transcript)
            }
            else if (call.method == "SSML") {
                val transcript = call.arguments as String
                logger.i(logTag, "Got SSML called from Flutter with $transcript")
                speakSSML(transcript)
            }
            else if (call.method == "cancelTimer") {
                val args = call.arguments as? HashMap<String, Any>
                val index = args?.get("index") as? Int
                val silentKill = args?.get("silentKill") as? Boolean
                stopTimer(index!!, silentKill!!)
            }
            else if (intent == "setTimer") {
            val args = call.arguments as? HashMap<String, Any>
            val number = args?.get("number") as? Int
            val secondNumber = args?.get("secondNumber") as? Int;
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
                val args = call.arguments as? HashMap<String, Any>
                val number = args?.get("number") as? Int
                    if(!timerRunning){
                        setTimer(number!!, -1, 1, true)
                        } else{
                        if(!timerTwoRunning){
                            setTimer(number!!, -1, 2, true)   
                        } else{
                            if(!timerThreeRunning){
                                    setTimer(number!!, -1, 3, true)
                            } else {
                                    speakText(MAXIMUM_TIMERS_REACHED[CURRENT_TTS_LANGUAGE]!!)
                            }
                        }
                    }
            } else if (intent == "timerUpdate") {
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
                val args = call.arguments as? HashMap<String, Any>
                val number = args?.get("number") as? Int
                logger.i(logTag, "NUMBER");
                logger.i(logTag, number.toString());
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
            } 
            else if(intentOverride){ //Manual override deems lifecycle restart
                overrideIntent()
            }
    }

    fun initializeMethodChannels(voiceChannel: MethodChannel, protocolChannel: MethodChannel, tableChannel: MethodChannel, uiChannel: MethodChannel){
        protocolChannel.setMethodCallHandler { call, result -> protocolChannelHandler(call, result) }
        tableChannel.setMethodCallHandler { call, result -> tableChannelHandler(call, result) }
        voiceChannel.setMethodCallHandler { call, result -> voiceChannelHandler(call, result) }
        this.protocolChannel = protocolChannel
        this.tableChannel = tableChannel
        this.voiceChannel = voiceChannel
        this.uiChannel = uiChannel
        startObservers()
    }

    fun voiceChannelHandler(call: MethodCall, result: MethodChannel.Result) {
        if (call.method == "catchWakeword") {
            catchWakeword = call.arguments as Boolean
            logger.i(logTag, "catch wakeword $catchWakeword")
        } else if (call.method == "stopTTS") {
            synthesizer!!.StopSpeakingAsync()
        } else if (call.method == "setSSMLLanguage") {
            val str = call.arguments as String
            CURRENT_SSML_LANGUAGE = str
        } else if (call.method == "setLanguageTTS") {
            val str = call.arguments as String
            CURRENT_TTS_LANGUAGE = str
        } else if (call.method == "setVoiceInputLanguage") {
            val str = call.arguments as String
            intentModel = LanguageUnderstandingModel.fromAppId(LANGUAGE_APPIDS[str]!!)
            CURRENT_LANGUAGE = str
            speechRecognitionConfig?.speechRecognitionLanguage = str
            sourceLanguageConfig = SourceLanguageConfig.fromLanguage(str)
        } else if (call.method == "setVoiceSpeed") {
            val str = call.arguments as String
            CURRENT_VOICE_SPEED = str
        } else if (call.method == "setSSMLSpeaker") {
            val str = call.arguments as String
            SSML_SPEAKER = str;
        } else if (call.method == "setTTSSpeaker") {
            val str = call.arguments as String
            TTS_SPEAKER = str;
        } else if (call.method == "loadState") {
            jsonTokenizer = JSONTokener(call.arguments as String?)
            experimentJSON = jsonTokenizer?.nextValue() as JSONObject
            experimentObject.selectedStep = experimentJSON!!.getInt("selectedStep")
            experimentObject.didModifyExperiment =
                experimentJSON!!.getBoolean("didModifyExperiment")
            val protocolArray = experimentJSON!!.getJSONArray("protocolSteps")
            val sampleArray = experimentJSON!!.getJSONArray("samples")
            experimentObject.protocolCount = experimentJSON!!.getInt("protocolCount")

            var str: String
            //Overwrite existing samples
            experimentObject.samples = arrayOf()
            for (i in 0 until sampleArray.length()) {
                val sample = sampleArray.getJSONObject(i)
                val sampleObj = SampleObject(
                    sample.getString("name"),
                    sample.getString("location"),
                    sample.getString("locationDrawer"),
                    sample.getString("locationBox"),
                    sample.getInt("locationPosition")
                )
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

        } else if (call.method == "setWakeword") {
            val str = call.arguments as String
            try {
                wakewordModel =
                    KeywordRecognitionModel.fromFile(copyAssetToCacheAndGetFilePath(str)!!.path)
                CURRENT_WAKEWORD = str
                result.success(true)
            } catch (e: FlutterException) {
                result.success(false)
            }
        } else if (call.method == "setAzureConfig") {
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
        } else if (call.method == "transcribeNote") {
            val str = call.arguments as String
            logger.i(logTag, "Flutter wants to transcribe $str")
            getTextFromWav(str, result)
        } else if (call.method == "deleteFile") {
            val path = call.arguments as String
            logger.i(logTag, "Flutter wants to delete file $path")
            val file = File(path)
            result.success(file.delete())
        } else if (call.method == "overrideWakeword") {
            wakewordOverride = true
            keywordRecognizer?.stopRecognitionAsync()
            keywordActivated()
        } else if (call.method == "stopNote") {
            logger.i(logTag, "[Voice Service] Stopping Note..")
            manuallyStopNote()
        } else if (call.method == "stopASR") {
            logger.i(logTag, "[Voice Service] Stop ASR called. (intentOverride = true)")
            intentOverride = true
            intentRecognizer!!.stopContinuousRecognitionAsync()
        } else {
            result.notImplemented()
        }
    }
    fun setupAudioChain(bluetoothManager: BluetoothManager){
        this.audioEngine = AudioEngine(applicationContext, bluetoothManager)
        microphoneStream = MicrophoneStream.instance
        microphoneStream?.initMic(audioEngine?.setupMicrophoneInput())

        noteManager = NoteManager()
        noteManager!!.onCreate(this.applicationContext, microphoneStream!!)
    }
    override fun onCreate() {
        super.onCreate()
        firebaseAnalytics = Firebase.analytics
        incorrectClosure = false
        dir = applicationContext.getExternalFilesDir(null)

        //audioConfiguration?.impl.
        val pm : PowerManager = getSystemService(Context.POWER_SERVICE) as PowerManager
        this.mWakeLock = pm.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "elementa:wakelock")
        this.mWakeLock?.acquire(10*60*1000L)
   /*     val intent = Intent()
        val packageName = packageName
        if (pm.isIgnoringBatteryOptimizations(packageName)) {
            logger.i(logTag, "ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS")
            intent.setAction(ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS);
        } else {

            logger.i(logTag, "ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS")
            intent.setAction(ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS);
            intent.setData(Uri.parse("package:" + packageName));
        }
        startActivity(intent);*/
        wifiLock = (getSystemService(Context.WIFI_SERVICE) as WifiManager)
            .createWifiLock(WifiManager.WIFI_MODE_FULL_HIGH_PERF, "elementa:wifilock")

        wifiLock?.acquire()
        /*============ MAIN INITILIAZATION ===============*/
        
        val first = Uri.parse("asset:///positive-beep.wav")
        val second = Uri.parse("asset:///negative-beep.wav")
        positiveBeep = MediaItem.fromUri(first)
        negativeBeep = MediaItem.fromUri(second)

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

    fun cancelWakeword(result: MethodChannel.Result){
        keywordRecognizer?.close()
        result.success(true)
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
        intentRecognizer!!.recognized.addEventListener { _, e -> intentCallback!!(e)}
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
    fun startPipeline(result: MethodChannel.Result, luisAppID: String, audioCallback: () -> Unit, synthesisCallback: () -> Unit, intentCallback: ((SpeechRecognitionEventArgs) -> Unit)) {
        logger.i(logTag, "Loading Azure Resources..")
        try {
            playBleep = PipelineState.listenForWakeword

            synthesisCompletedEventHandler = synthesisCallback
            beepAudioFinishedPlaying = audioCallback
            this.intentCallback = intentCallback
            sourceLanguageConfig = SourceLanguageConfig.fromLanguage("en-US")
            if (onPremiseMode) {
                speechRecognitionConfig = SpeechConfig.fromHost(URI(azureSTTEndpoint))
                speechSynthesisConfig = SpeechConfig.fromHost(URI(azureTTSEndpoint))
            } else {
                speechRecognitionConfig = SpeechConfig.fromSubscription(subscriptionKey, region)
                speechSynthesisConfig = SpeechConfig.fromSubscription(subscriptionKey, region)
            }
            speechSynthesisConfig?.speechSynthesisVoiceName = "en-US-JennyNeural"
            val logFile = File(dir, "logfile_speech.txt")
            speechSynthesisConfig?.setProperty(PropertyId.Speech_LogFilename, logFile.absolutePath)
            wakewordModel =
                KeywordRecognitionModel.fromFile(copyAssetToCacheAndGetFilePath("ascenscia.table")!!.path)
            speechRecognitionConfig!!.enableAudioLogging()
            verifyMicrophoneStream()
        } catch(e: Error){
            result.success(false)
        }
        result.success(true)
    }
    fun stopPipeline(): Boolean {
        logger.i(logTag, "[Voice Service] Stopping Pipeline...")
        return releaseAzure()
    }

    fun triggerPipeline(){
        if(!IS_INTERNET_AVAILABLE){
            //@TODO: Play audio file with "No internet"
            logger.i(logTag, "Tried to Refresh Recognizers with no internet!")
        } else {
            logger.i(logTag, "Pipeline State: $playBleep")
            if(playBleep == PipelineState.listenForIntent){
                listeningForIntents = false
                logger.i(logTag,"Listening for Intents..")
                intentRecognizer!!.recognizeOnceAsync()
            } else if(playBleep == PipelineState.listenForWakeword) {
                intentRecognizer!!.stopContinuousRecognitionAsync()
                updateSpinnerUI(false)
                logger.i(logTag, "Listening for Wakeword..")
                keywordRecognizer!!.recognizeOnceAsync(wakewordModel)
             //   audioEngine!!.releaseAudioFocus()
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

                    
                }
            }
        }
        /*============== NOTE RECORDED TO BUFFER ===========*/
         noteRecorded_Observer = Observer<Boolean> { noteRecorded ->
            if (noteRecorded == true) {
                playBleep = PipelineState.listenForWakeword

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
             if(new){ this.playBleep = PipelineState.recordAudio }
        }
        NoteState.makingNote.observeForever(makingNote_Observer)
         speechActive_Observer = Observer<Boolean> {
            talking ->
             voiceChannel.invokeMethod("toggleSpeechActive", talking)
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
    private fun releaseAzure() : Boolean {
        try {
            keywordRecognizer?.stopRecognitionAsync()
            keywordRecognizer?.close()
            intentRecognizer?.stopContinuousRecognitionAsync()
            intentRecognizer?.close()
            synthesizer?.close()
            microphoneStream?.close();
            microphoneStream = null
        } catch (error: Error) {
            logger.i(logTag, "Error during release of Azure resources..: " + error.localizedMessage!!)
            return false
        } catch (e : Throwable){
            incorrectClosure = true
            logger.i(logTag, "Error during Azure Resource disposal: " + e.localizedMessage!!)
            return false
        }
        return true
    }

    private fun keywordActivated() {
            isWakewordActive = false
            updateSpinnerUI(true)
            playBleep = PipelineState.listenForIntent
            playBleep(true)
    }
        
    private fun wakewordCancelled(event: SpeechRecognitionCanceledEventArgs) {
        logger.i(
            logTag,
            "Wakeword was cancelled. ${event.reason} ${event.errorDetails} ${event.errorCode}"
        )
            isWakewordActive = false
        when(event.errorCode) {
            CancellationErrorCode.ServiceTimeout -> { logger.i(logTag, "[${Thread.currentThread().name}] Playback finished.") }
            CancellationErrorCode.NoError -> TODO()
            CancellationErrorCode.AuthenticationFailure -> TODO()
            CancellationErrorCode.BadRequest -> TODO()
            CancellationErrorCode.TooManyRequests -> TODO()
            CancellationErrorCode.Forbidden -> TODO()
            CancellationErrorCode.ConnectionFailure -> TODO()
            CancellationErrorCode.ServiceError -> TODO()
            CancellationErrorCode.ServiceUnavailable -> TODO()
            CancellationErrorCode.RuntimeError -> TODO()
            CancellationErrorCode.ServiceRedirectTemporary -> TODO()
            CancellationErrorCode.ServiceRedirectPermanent -> TODO()
            CancellationErrorCode.EmbeddedModelError -> TODO()
            null -> TODO()
        }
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
 fun speakSSML(s: String) {
        audioEngine?.requestAudioFocus()
        val cleanText = s.replace("_", " ").replace("&", "and ").replace(">", "&gt ").replace("<", "&lt ").replace("\"", "&quot ")
        logger.i(logTag, cleanText);
        val ssml = """
            <speak version="1.0" xmlns="http://www.w3.org/2001/10/synthesis" xml:lang="$CURRENT_SSML_LANGUAGE">
                <voice name="${SSML_SPEAKER}">
                    <lexicon uri="https://lexiconssml.blob.core.windows.net/lexicon/lexicon.xml"/>
                    <prosody rate="${CURRENT_VOICE_SPEED}.00%" pitch="+0Hz">
                        $cleanText
                    </prosody>
                </voice>
            </speak>
            """
        speechActive.postValue(true)
        currentSpeech = s
        speechSynthesisConfig?.speechSynthesisLanguage = CURRENT_TTS_LANGUAGE
        speechSynthesisConfig?.speechSynthesisVoiceName = SSML_SPEAKER
            synthesizer = SpeechSynthesizer(speechSynthesisConfig)

            synthesizer!!.SynthesisCompleted.addEventListener { _, _ ->
                this.synthesisCompletedEventHandler!!.invoke();
            }
            synthesizer!!.SynthesisCanceled.addEventListener { a, e ->
                logger.e(logTag, "Speak SSML FAILED!")
                logger.e(logTag, e.result.reason.toString())
                logger.e(logTag, e.result.resultId)
                logger.e(logTag, e.result.audioLength.toString())
                logger.e(logTag, e.result.audioDuration.toString())
                speakText(s)

            }
            //android.os.Process.setThreadPriority(android.os.Process.THREAD_PRIORITY_AUDIO) 
            synthesizer?.SpeakSsmlAsync(ssml)

    }
    
        /*============================== TEXT-TO-SPEECH PROTOCOL ===========================*/
        private fun speakText(s: String) {
            audioEngine?.requestAudioFocus()

        speechActive.postValue(true)
        currentSpeech = s
            speechSynthesisConfig?.speechSynthesisLanguage = CURRENT_TTS_LANGUAGE
            speechSynthesisConfig?.speechSynthesisVoiceName = TTS_SPEAKER
            synthesizer = SpeechSynthesizer(speechSynthesisConfig)

            synthesizer!!.SynthesisCompleted.addEventListener { _, _ ->
                synthesisCompletedEventHandler!!.invoke()
            }
            //android.os.Process.setThreadPriority(android.os.Process.THREAD_PRIORITY_AUDIO) 
            synthesizer?.SpeakTextAsync(s);
    }

    private var playBleep : PipelineState = PipelineState.listenForWakeword
    private var currentSpeech = ""
    fun synthesisCompletedEventHandler_ProtocolMode() {
        lastSpoken = currentSpeech
        logger.i(logTag, lastSpoken)
        logger.i(logTag, this.playBleep.toString())
        synthesizer?.close()
      //  audioEngine?.releaseAudioFocus()
        speechActive.postValue(false)
        //synthesizer?.StopSpeakingAsync()
        when {
            makeANotePhrases.any{ keyword -> lastSpoken.contains(keyword, ignoreCase = true) } -> {

                logger.i(logTag, "Last spoke was a Note Query..Calling MakeAnNote()");
                makeANote()
                lastSpoken = ""
                playBleep(true)
                return
            }
            questionPhrases.any{ keyword -> lastSpoken.contains(keyword, ignoreCase = true) } -> {
                var foundQuestionPhrase = questionPhrases.find { keyword -> lastSpoken.contains(keyword, ignoreCase = true) }
                    if (foundQuestionPhrase != null) {
                        if(foundQuestionPhrase == "... This step contains a table, do you want to open it in table mode?"){
                            runOnUiThread {
                                protocolChannel.invokeMethod("intentFilter", mapOf("lastIntent" to "openTable", "intentFilter" to "confirmYesNo"))
                            }
                            this.playBleep = PipelineState.listenForIntent
                            lastSpoken = ""
                            playBleep(true)
                            return
                        }
                    } else {
                        println("No keywords found in the input string.")
                    } 
            }
            
            positivePhrases.contains(lastSpoken) -> {
                this.playBleep = PipelineState.listenForIntent
                lastSpoken = ""
                playBleep(true)
                return
            }
            negativePhrases.contains(lastSpoken) -> {
                this.playBleep = PipelineState.listenForWakeword
                lastSpoken = ""
                playBleep(false)
                return
            }
            nuetralPhrases.contains(lastSpoken) -> {
                lastSpoken = ""
                return
            }
            else -> {
                logger.i(logTag, "[VOICE SERVICE] Voice Command lifecycle ended. Restarting..")
                playBleep = PipelineState.listenForWakeword
                verifyMicrophoneStream()
            }
        }

    }
    val tableModeConfig = TableModeConfig()
    fun synthesisCompletedEventHandler_TableMode() {
        lastSpoken = currentSpeech
        logger.i(logTag, lastSpoken)
        logger.i(logTag, this.playBleep.toString())
        synthesizer?.close()
    //    audioEngine?.releaseAudioFocus()
        speechActive.postValue(false)
        //synthesizer?.StopSpeakingAsync()
        when {
            questionPhrases.any{ keyword -> lastSpoken.contains(keyword, ignoreCase = true) } -> {
                var foundQuestionPhrase = questionPhrases.find { keyword -> lastSpoken.contains(keyword, ignoreCase = true) }
                    if (foundQuestionPhrase != null) {
                        if(foundQuestionPhrase == "do you want to sync this table with the ELN and go back to the protocol?"){
                            runOnUiThread {
                                tableChannel.invokeMethod("intentFilter", mapOf("lastIntent" to "syncTable", "intentFilter" to "confirmYesNo"))
                            }
                            this.playBleep = PipelineState.listenForIntent
                            lastSpoken = ""
                            playBleep(true)
                            return
                        }
                    } else {
                        println("No keywords found in the input string.")
                    } 
            }

            lastSpoken == tableModeConfig.what_is_the_value -> {
                playBleep = PipelineState.recordSpeech
                lastSpoken = ""
                logger.i(logTag, "[Table Mode] Input Cell Phrase detected!")
                playBleep(true)
                return
            }
            lastSpoken.contains(tableModeConfig.input_cell_phrase) -> {
                playBleep = PipelineState.recordSpeech
                lastSpoken = ""
                logger.i(logTag, "[Table Mode] Input Cell Phrase detected!")
                playBleep(true)
                return
            }
            tableModeConfig.negativePhrases.contains(lastSpoken) -> {
                this.playBleep = PipelineState.listenForWakeword
                lastSpoken = ""
                logger.i(logTag, "[Table Mode] Negative Phrase detected! Invocating listen for Wakeword..")
                playBleep(false)
                return
            }
            else -> {
                logger.i(logTag, "[Table Mode] Voice Command lifecycle ended. Restarting..")
                playBleep = PipelineState.listenForWakeword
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
        logger.i(logTag, "Intent Recognizer was cancelled. ${e.errorCode} ${e.errorDetails}")
        if(incorrectClosure) {
            intentRecognizer?.close()
        } else {
            when(e.errorCode) {
                CancellationErrorCode.ServiceTimeout -> { logger.i(logTag, "[${Thread.currentThread().name}] Playback finished.") }
                CancellationErrorCode.NoError -> TODO()
                CancellationErrorCode.AuthenticationFailure -> TODO()
                CancellationErrorCode.BadRequest -> TODO()
                CancellationErrorCode.TooManyRequests -> TODO()
                CancellationErrorCode.Forbidden -> TODO()
                CancellationErrorCode.ConnectionFailure -> TODO()
                CancellationErrorCode.ServiceError -> TODO()
                CancellationErrorCode.ServiceUnavailable -> TODO()
                CancellationErrorCode.RuntimeError -> TODO()
                CancellationErrorCode.ServiceRedirectTemporary -> TODO()
                CancellationErrorCode.ServiceRedirectPermanent -> TODO()
                CancellationErrorCode.EmbeddedModelError -> TODO()
                null -> TODO()
            }
        }
    }
    fun handleIntentSpeechRecognized_ProtocolMode(event: SpeechRecognitionEventArgs){
        val result = event.result
        if(result.text == null || result.text == ""){
            logger.e(logTag, "[HandleIntentSpeechRecognized] Result text was empty, calling noIntentFound")
            noIntentFound()
        } else {
            callLuisAPI_ProtocolMode(result.text)
        }
    }
    fun handleIntentSpeechRecognized_TableMode(event: SpeechRecognitionEventArgs){
        val result = event.result
        if(result.text == ""){
            logger.e(logTag, "[HandleIntentSpeechRecognized] Result text was empty, calling noIntentFound")
            noIntentFound()
        } else {
            logger.i(logTag, "[Table Mode] Intent Speech Recognized: $result , sending to Flutter")
            callLuisAPI_TableMode(result.text)
        }
    }
    private fun noIntentFound(){
        if(intentOverride){
            overrideIntent()
        } else {
            logger.e(logTag, "[NoIntentFound] Couldn't find intent, calling Sorry I didnt get that")
            speakText(SORRY_I_DIDNT_GET_THAT[CURRENT_TTS_LANGUAGE]!!)
        }
    }

    private fun overrideIntent(){
        intentOverride = false
        playBleep = PipelineState.listenForWakeword
        playBleep(false)
    }
    private fun playBleep(positive: Boolean){
       // audioEngine?.requestAudioFocus()
        if(positive){
            positiveTone.startTone(ToneGenerator.TONE_CDMA_ALERT_CALL_GUARD, 200)
        } else {
            negativeTone.startTone(ToneGenerator.TONE_CDMA_NETWORK_BUSY_ONE_SHOT, 200)
        }
        runBlocking {
            launch {
                delay(250)
                beepAudioFinishedPlaying!!.invoke()
            }
        }
    }
    private fun callLuisAPI_ProtocolMode(query: String){

        logger.i(logTag, "[Protocol Mode] Calling LUIS for utterance $query ...")
        runOnUiThread {
            protocolChannel.invokeMethod("predictLUIS", query)
        }
    }
    private fun callLuisAPI_TableMode(query: String){

        logger.i(logTag, "[Table Mode] Calling LUIS for utterance $query ...")
        runOnUiThread {
            tableChannel.invokeMethod("predictLUIS", query)
        }
    }
    /*======================== ACTIVITY-SERVICE UI COMMUNICATION =========================*/
    private fun updateStopButtonUI(value: Boolean) {
        if(attachedToUI) {
            try {
                runOnUiThread {
                    uiChannel.invokeMethod("toggleStopButton", value)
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
                if(voiceAssistantMode == "tableMode"){
                    runOnUiThread {
                        uiChannel.invokeMethod("toggleSpinnerTable", value)
                    }
                } else{
                    runOnUiThread {
                        uiChannel.invokeMethod("toggleSpinner", value)
                    }
                }
            } catch (e: FlutterException) {
                logger.e(logTag, e.toString())
            }
        } else {
            pendingSpinnerUpdateValue = value
        }
    }

    private fun updateSpinnerTableUI(value: Boolean) {
        if(attachedToUI) {
            try {
                runOnUiThread {
                    uiChannel.invokeMethod("toggleSpinnerTable", value)
                }
            } catch (e: FlutterException) {
                logger.e(logTag, e.toString())
            }
        } else {
            pendingSpinnerUpdateValue = value
        }
    }

    private fun updateTimerUI(stopTimer : Boolean, timerNumber: Int){
        if(attachedToUI){
            if(stopTimer){
                if(timerNumber == 1){
                    runOnUiThread{
                        uiChannel.invokeMethod("updateTimer", 0)
                    }

                } else if(timerNumber == 2){
                    runOnUiThread{
                        uiChannel.invokeMethod("updateTimerTwo", 0)
                    }

                } else if(timerNumber == 3){
                    runOnUiThread{
                        uiChannel.invokeMethod("updateTimerThree", 0)
                    }
                }
            } else {
                if(timerNumber == 1){
                    runOnUiThread{
                        uiChannel.invokeMethod("updateTimer", timeLeft/1000)
                    }

                } else if(timerNumber == 2){
                    runOnUiThread{
                        uiChannel.invokeMethod("updateTimerTwo", timeLeftTwo/1000)
                    }

                } else if(timerNumber == 3){
                    runOnUiThread{
                        uiChannel.invokeMethod("updateTimerThree", timeLeftThree/1000)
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
        playBleep = PipelineState.recordAudio
        updateStopButtonUI(true)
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
                        voiceChannel.invokeMethod("makeNoteWithAudioPath", arguments)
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
    fun beepFinishedPlaying_TableMode() {
        logger.i(logTag, "BEEP FINISHED WITH $playBleep on Table Mode")
        synthesizer = null
        if(this.playBleep == PipelineState.listenForWakeword) {
            listeningForIntents = false
            logger.i(logTag, "${this.playBleep}")
            verifyMicrophoneStream()
        } else if(this.playBleep == PipelineState.listenForIntent) {
            listeningForIntents = true
            verifyMicrophoneStream()
        } else if(this.playBleep == PipelineState.recordSpeech) {
            recordShortSpeech()
        } else {
            logger.e(logTag, "[TABLE MODE] Invalid Pipeline State inside beepFinishedPlaying $playBleep")
        }

    }
    fun beepFinishedPlaying_ProtocolMode() {
        logger.i(logTag, "BEEP FINISHED WITH $playBleep on Protocol Mode")
            synthesizer = null
            if(this.playBleep == PipelineState.listenForWakeword) {
                listeningForIntents = false
                logger.i(logTag, "${this.playBleep}")
                verifyMicrophoneStream()
            } else if(this.playBleep == PipelineState.listenForIntent) {
                listeningForIntents = true
                verifyMicrophoneStream()
            }
            else if(this.playBleep == PipelineState.recordAudio){

                makeANote()
                logger.i(logTag, "${this.playBleep}")
                if(NoteState.makingNote.value!!){
                    val randomName = (System.currentTimeMillis() / 1000).toString()
                    //@TODO: confirm getApplicationContext usage when app is closed
                    noteManager!!.start("${applicationContext.getExternalFilesDir(null)?.absolutePath}${File.separator}recording_${randomName}")
                }
            } else {
                logger.e(logTag, "[PROTOCOL MODE] Invalid Pipeline State inside beepFinishedPlaying $playBleep")
            }

    }

    fun recordShortSpeech() {
        logger.i(logTag, "[Speech Recognizer] Recording Short Speech..")
        speechRecognizer = SpeechRecognizer(speechRecognitionConfig)
        speechRecognizer!!.recognized.addEventListener { _, e -> handleShortSpeechRecognized(e)}
        speechRecognizer!!.recognizeOnceAsync()
        playBleep = PipelineState.listenForWakeword
    }
    var emptyVoiceInputCounter = 0

    fun handleShortSpeechRecognized(speechRecognitionEventArgs: SpeechRecognitionEventArgs){
        val cellInput = speechRecognitionEventArgs.result.text
        if(cellInput == null || cellInput == ""){
            if(emptyVoiceInputCounter == 0){
                logger.i(logTag, "[Short Speech Recognizer] No speech detected, retrying...")
                emptyVoiceInputCounter++
                playBleep = PipelineState.recordSpeech
                playBleep(true)
            } else {
                emptyVoiceInputCounter = 0
                runOnUiThread {
                    tableChannel.invokeMethod("inputCellValue", cellInput)
                }
            }
        } else if(cellInput.lowercase().replace(".", "") == "pause"){
            runOnUiThread {
                tableChannel.invokeMethod("pause", null)
            }
        }
        else {
            runOnUiThread {
                tableChannel.invokeMethod("inputCellValue", cellInput)
            }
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
            voiceChannel.invokeMethod("notifyClient", message)
        }
    }

         /*======================== TIMER CODE =========================*/
    private fun setTimer(number: Int, secondNumber: Int, timerNumber: Int, inSeconds: Boolean){
             val notification: Notification = NotificationCompat.Builder(
                 this, CHANNEL_ID
             )
                 .setContentTitle("Ascenscia Service")
                 .setContentText("Timer running")
                 .setPriority(NotificationCompat.PRIORITY_HIGH) // Use high priority
                 .build()
             startForeground(1, notification);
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

}