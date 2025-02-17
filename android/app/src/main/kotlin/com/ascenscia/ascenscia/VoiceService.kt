package com.ascenscia.ascenscia

import android.app.*
import android.content.Context
import android.content.Intent
import android.media.AudioManager
import android.media.ToneGenerator
import android.net.Uri
import android.net.wifi.WifiManager
import android.os.*
import com.google.android.exoplayer2.MediaItem
import com.google.firebase.analytics.FirebaseAnalytics
import com.google.firebase.analytics.ktx.analytics
import com.google.firebase.ktx.Firebase
import com.microsoft.cognitiveservices.speech.*
import com.microsoft.cognitiveservices.speech.audio.AudioConfig
import com.microsoft.cognitiveservices.speech.intent.*
import com.microsoft.cognitiveservices.speech.util.EventHandler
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
import java.util.concurrent.Executors
import kotlin.collections.ArrayDeque

class VoiceService : Service() {

    inner class MyBinder : Binder() {
        // Return this instance of MyService so clients can call public methods
        val service: VoiceService
            get() =// Return this instance of MyService so clients can call public methods
                this@VoiceService
    }
    companion object {
        @Volatile
        var instance: VoiceService? = null
            private set
        var isRunning = false
    }

    private val mBinder: IBinder = MyBinder()

    private var synthesisCompletedEventHandler : (() -> Unit)? = null
    private var beepAudioFinishedPlaying : (() -> Unit)? = null
    private var intentCallback : ((SpeechRecognitionEventArgs) -> Unit)? = null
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
    private var speechActive: Boolean = false
    private var recordingAudio : Boolean = false
    private var azureTTSEndpoint : String = "" 
    private var azureSTTEndpoint : String = "" 
    private var onPremiseMode : Boolean = false 
    private var subscriptionKey : String = "" 
    private var region : String = "" 
    /*================= GOOGLE ===================== */
    private lateinit var firebaseAnalytics: FirebaseAnalytics
    /*=============== ELEMENTA =======================*/
    private var catchWakeword : Boolean = false
    var awaitingMicrophoneStreamReboot : Boolean = true
    private var noteManager : NoteManager? = null
    private var labOperatorMode : Boolean = false
    private var noProtocolMode : Boolean = false
    private var intentOverride : Boolean = false
    //private var errorMessages = setOf<String>("Sorry I didn't get that", "You can't make a step note until you start the protocol.", "I can't recognize this number.", "I can't find a step with this number", "This experiment doesn't have a protocol", "There are no steps before this one.", "There are no steps after this one.", "Sorry I didn't get that")
    private var questionPhrases : Set<String> = setOf(
    "... This step contains a table, do you want to open it in table mode?", 
    "... Este paso contiene una tabla, ¿quieres abrirla en modo tabla?",
    "... Cette étape contient un tableau, voulez-vous l'ouvrir en mode tableau ?",
    "... Dieser Schritt enthält eine Tabelle, möchten Sie sie im Tabellenmodus öffnen?",
     "... Tämä vaihe sisältää taulukon, haluatko avata sen taulukkotilassa?",
    "do you want to sync this table with the ELN and go back to the protocol?",
    "... Deze stap bevat een tabel, wil je die openen in tabelmodus?",
     "... This step contains a timer, do you want to start it now?",
     "... Este paso contiene un temporizador, ¿quieres iniciarlo ahora?",
     "... Cette étape contient un minuteur, voulez-vous le démarrer maintenant ?",
     "... Dieser Schritt enthält einen Timer, möchten Sie ihn jetzt starten?",
     "... Tämä vaihe sisältää ajastimen, haluatko käynnistää sen nyt?",
     "... Deze stap bevat een timer, wil je die nu starten?"
     )
    private var positivePhrases : Set<String> =
        setOf("How can I help?", "What is your note?", "Wat is je notitie?", "What is your step note?", "Wat is je stap notitie?", "¿Cuál es su nota?", "Wie lautet Ihre Notiz?", "Quelle est votre note?", "¿Cuál es su nota de paso?", "Wie lautet Ihre Schrittnotiz", "Quelle est votre note d'étape ?")
    private var makeANotePhrases : Set<String> = setOf("What is your note?", "Wat is je notitie?", "What is your step note?", "Wat is je stap notitie?", "¿Cuál es su nota?", "Wie lautet Ihre Notiz?", "Quelle est votre note?", "¿Cuál es su nota de paso?", "Wie lautet Ihre Schrittnotiz", "Quelle est votre note d'étape ?");
    private var negativePhrases : Set<String> = setOf("Sorry, I didn't get that", "Sorry, dat begrijp ik niet.", "This was not the intent you should speak.", "Starting timer", "Your note has been saved", "Invalid sample number", "Maximum number of timers reached",
    "Número de muestra no válido", " Ungültige Musternummer", "Numéro d'échantillon non valide", "Ongeldig stapnummer", "Ongeldig sample nummer",
    "Désolé, je n'ai pas compris.", "Entschuldigung, das habe ich nicht verstanden.", "Perdón, no lo entendí", 
    "Tu nota ha sido guardada", "Ihre Notiz wurde gespeichert", "Votre note a été enregistrée", "Je notitie is opgeslagen.",
    "Allright, staying here", "Muy bien, me quedo aquí", "D'accord, je reste ici", "In Ordnung, ich bleibe hier", "Selvä, pysyn täällä", "Oké, ik blijf hier",
    "Ok, I won't start the timer", "Ok, no iniciaré el temporizador", "D'accord, je ne vais pas démarrer le minuteur", "Okay, ich werde den Timer nicht starten", "Ok, en käynnistä ajastinta", "Oké, ik zal de timer niet starten",
    "This step does not have a timer", "Este paso no tiene un temporizador", "Cette étape n'a pas de minuteur", "Dieser Schritt hat keinen Timer", "Tässä vaiheessa ei ole ajastinta", "Deze stap heeft geen timer",
    "Allright. When you are ready, wake me up and say start step timer!", "Muy bien. Cuando estés listo, despiértame y di iniciar temporizador de paso!", "D'accord. Quand tu es prêt, réveille-moi et dis démarrer le minuteur de l'étape !", "In Ordnung. Wenn du bereit bist, weck mich auf und sage Schritt-Timer starten!", "Selvä. Kun olet valmis, herätä minut ja sano aloita vaiheen ajastin!", "Oké. Wanneer je klaar bent, maak me wakker en zeg start stap timer!"
    )
    private var nuetralPhrases: Set<String> = setOf("Timer .* has ended", "Timer .* ha terminado", "Timer .* ist abgelaufen", "Timer .* is afgelopen", "Timer .* est terminé","First row .*")
    private var lastSpoken = ""
    private val logTag = javaClass.simpleName
    private var positiveBeep: MediaItem? = null
    private var negativeBeep: MediaItem? = null
    private var isWakewordActive: Boolean = false
    private var wakewordOverride : Boolean = false
    private var speechCancelled : Boolean = false
    private var pendingSpinnerUpdateValue : Boolean? = null
    private var pendingStopButtonUpdateValue : Boolean = false
    var voiceAssistantMode : String = "protocolMode"
    /*==================== METHOD CHANNELS ==============*/
    lateinit var voiceChannel: MethodChannel
    lateinit var uiChannel: MethodChannel
    lateinit var protocolChannel: MethodChannel
    lateinit var tableChannel: MethodChannel


    override fun onDestroy() {
        channelsInitialized = true
        isRunning = false
        instance = null
        logger.i(logTag, "ACCESSABILITY SERVICE ONDESTROY() CALLED")
        stopVoiceAssisant()
        super.onDestroy()

    }

    override fun onBind(p0: Intent?): IBinder {
        logger.i(logTag, "[Voice Service] Service has been bound for the first time.")
        return mBinder 
    }
    private fun toggleSpeechActive(value: Boolean){
        speechActive = value
        runOnUiThread{
            voiceChannel.invokeMethod("toggleSpeechActive", value)
        }
    }
    fun stopVoiceAssisant(): Boolean {
            isRunning = false
            pipelineState = false
            updateSpinnerUI(false)
            updateStopButtonUI(false)
            val released = releaseAzure()
            logger.i(logTag, "[Voice Service] Stopping Foreground Service")
            stopForeground(STOP_FOREGROUND_REMOVE)
            stopSelf()
            return released
    }
    override fun onRebind(intent: Intent?) {
        super.onRebind(intent)
        logger.i(logTag, "[Voice Service] Service has been rebounded.")
    }


    override fun onUnbind(intent: Intent?): Boolean {
        logger.i(logTag, "ONUNBIND CALLED. Returning true so we can recieve onRebind callback next time")
        return true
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
        logCurrentContext()
        logger.i(logTag, "Dumping and rebuilding pipeline")
        if(!wakewordOverride) {
            logger.i(logTag, "Previous recorder is now invalid, recreating microphone")
            microphoneStream?.close()
            microphoneStream = null
            microphoneStream = MicrophoneStream.instance
            microphoneStream?.initMic(audioEngine?.setupMicrophoneInput())
            microphoneStream?.start()
            awaitingMicrophoneStreamReboot = false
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
                val transcript = call.arguments as String
                logger.i(logTag, "[Table Mode] Got TTS called from Flutter with $transcript")
                speakText(transcript)
            } else if(intent == "startWakeword"){
                playBleep = PipelineState.listenForWakeword
                keywordRecognizer!!.recognizeOnceAsync(wakewordModel)
                isWakewordActive = true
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
                logger.i(logTag, "[Protocol Mode] Got TTS called from Flutter with $transcript")
                speakText(transcript)
            }
            else if (call.method == "SSML") {
                val transcript = call.arguments as String
                logger.i(logTag, "Got SSML called from Flutter with $transcript")
                speakSSML(transcript)
            }
            else if(intentOverride){ //Manual override deems lifecycle restart
                overrideIntent()
            }
    }
    var channelsInitialized : Boolean = false
    fun initializeMethodChannels(voiceChannel: MethodChannel, protocolChannel: MethodChannel, tableChannel: MethodChannel, uiChannel: MethodChannel){
        if (channelsInitialized) {
            logger.i(logTag, "Method channels already initialized. Erasing memory first..")
            protocolChannel.setMethodCallHandler(null)
            tableChannel.setMethodCallHandler(null)
            voiceChannel.setMethodCallHandler(null)
        }

        protocolChannel.setMethodCallHandler { call, result -> this.protocolChannelHandler(call, result) }
        tableChannel.setMethodCallHandler { call, result -> this.tableChannelHandler(call, result) }
        voiceChannel.setMethodCallHandler { call, result -> this.voiceChannelHandler(call, result) }

        this.protocolChannel = protocolChannel
        this.tableChannel = tableChannel
        this.voiceChannel = voiceChannel
        this.uiChannel = uiChannel
        channelsInitialized = true
    }

    fun voiceChannelHandler(call: MethodCall, result: MethodChannel.Result) {
        if (call.method == "catchWakeword") {
            catchWakeword = call.arguments as Boolean
            logger.i(logTag, "catch wakeword $catchWakeword")
        } else if (call.method == "stopTTS") {
            if(speechActive){
                speechCancelled = true
                synthesizer?.StopSpeakingAsync()
                toggleSpeechActive(false)
            }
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
            if(IS_INTERNET_AVAILABLE && !speechActive){
                if(isWakewordActive){
                    logger.i(logTag, "FLUTTER INVOKED OVERRIDE WAKEWORD")
                    disposeKeywordRecognizer()

                    wakewordOverride = true
                    keywordActivated()
                } else {
                    logger.e(logTag, "WAKEWORD NOT ACTIVE")
                }
            }
        } else if (call.method == "stopNote") {
            logger.i(logTag, "[Voice Service] Stopping Note..")
            manuallyStopNote()
        } else if (call.method == "stopASR") {
            logger.i(logTag, "[Voice Service] Stop ASR called. (intentOverride = true)")
            intentOverride = true
            intentRecognizer!!.stopContinuousRecognitionAsync().get()
        } else {
            result.notImplemented()
        }
    }
    fun setupAudioChain(){
        this.audioEngine = AudioEngine.instance
        microphoneStream = MicrophoneStream.instance
        microphoneStream?.initMic(audioEngine?.setupMicrophoneInput())
        noteManager = NoteManager.instance
        noteManager?.assignCompletionCallback(this::noteCompletionCallback)
        noteManager!!.onCreate(this.applicationContext, microphoneStream!!)
    }
    override fun onCreate() {
        super.onCreate()
        if(!isRunning){
            isRunning = true
            instance = this
            firebaseAnalytics = Firebase.analytics
            incorrectClosure = false
            dir = applicationContext.getExternalFilesDir(null)
            val pm : PowerManager = getSystemService(Context.POWER_SERVICE) as PowerManager
            this.mWakeLock = pm.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "elementa:wakelock")
            this.mWakeLock?.acquire(10*60*1000L)

            wifiLock = (getSystemService(Context.WIFI_SERVICE) as WifiManager)
                .createWifiLock(WifiManager.WIFI_MODE_FULL_HIGH_PERF, "elementa:wifilock")

            wifiLock?.acquire()
            val first = Uri.parse("asset:///positive-beep.wav")
            val second = Uri.parse("asset:///negative-beep.wav")
            positiveBeep = MediaItem.fromUri(first)
            negativeBeep = MediaItem.fromUri(second)

            logger.i(logTag, "SERVICE CREATED")
        }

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
        disposeSynthesizer()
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

        keywordRecognizer!!.recognized.addEventListener(keywordRecognizedEventListener)
        keywordRecognizer!!.canceled.addEventListener(keywordCancelledEventListener)
    }
    private val keywordRecognizedEventListener = EventHandler { _: Any?, _: KeywordRecognitionEventArgs ->
        this.keywordActivated()
    }
    private val shortSpeechRecognizedEventListener = EventHandler { _: Any?, e: SpeechRecognitionEventArgs ->
        handleShortSpeechRecognized(e)
    }
    private val keywordCancelledEventListener = EventHandler { _: Any?, e: SpeechRecognitionCanceledEventArgs ->
        this.wakewordCancelled(e)
    }
    private val speechCompletedEventListener = EventHandler { _: Any?, e: SpeechSynthesisEventArgs ->
        executor.execute {
            logger.i(logTag, "[Speech Synthesizer] Speech Completed Event.")
            this.synthesisCompletedEventHandler!!.invoke()
        }
        return@EventHandler
    }
    private val speechCancelledEventListener = EventHandler { _: Any?, e: SpeechSynthesisEventArgs ->
            toggleSpeechActive(false)
            logger.e(logTag, "[Speech Synthesizer] Speech Cancelled Event. ")
            logger.e(logTag, e.result.reason.toString())
            logger.e(logTag, e.result.resultId)
            logger.e(logTag, e.result.audioLength.toString())
            logger.e(logTag, e.result.audioDuration.toString())
            speechCancelled = false
            this.playBleep = PipelineState.listenForWakeword
            lastSpoken = ""
            playBleep(false)
            return@EventHandler
    }
    private fun initializeIntentRecognizer(){
        speechRecognitionConfig?.speechRecognitionLanguage = CURRENT_LANGUAGE
        intentRecognizer = SpeechRecognizer(speechRecognitionConfig!!, audioConfiguration)
        intentRecognizer!!.recognized.addEventListener(recognizedEventListener)
        intentRecognizer!!.canceled.addEventListener(canceledEventListener)

        luisAppID = if(labOperatorMode){
            "b2c76734-0400-4dba-a53f-a4268d3c97bb"
        } else {
            LANGUAGE_APPIDS[CURRENT_LANGUAGE]!!
        }
    }

    private val recognizedEventListener = EventHandler { _: Any?, e: SpeechRecognitionEventArgs ->
        intentCallback?.invoke(e)
    }

    private val canceledEventListener = EventHandler { _: Any?, e: SpeechRecognitionCanceledEventArgs ->
        handleIntentCancelled(e)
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
    /* Recieve notifications when system wishes to pause*/
    fun startPipeline(result: MethodChannel.Result, audioCallback: () -> Unit, synthesisCallback: () -> Unit, intentCallback: ((SpeechRecognitionEventArgs) -> Unit)) {

        if(pipelineState) {
            logger.e(logTag, "Flutter tried to start an active pipeline!")
            result.success(false)
            return
        }
        try {
            logger.i(logTag, "Starting Pipeline from Flutter")
            logCurrentContext()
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
            pipelineState = true

        } catch(e: Error){
            result.success(false)
        }
        result.success(true)
    }

    fun stopPipeline(): Boolean {
        logger.i(logTag, "[Voice Service] Stopping Pipeline...")
        toggleSpeechActive(false)
        pipelineState = false
        return stopVoiceAssisant()
    }

    fun triggerPipeline(){
        if(!IS_INTERNET_AVAILABLE){
            //@TODO: Play audio file with "No internet"
            logger.i(logTag, "Tried to Refresh Recognizers with no internet!")
        } else {
            logger.i(logTag, "Pipeline State: $playBleep")
            if(playBleep == PipelineState.listenForIntent){
                wakewordOverride = false
                listeningForIntents = false
                logger.i(logTag,"Listening for Intents..")
                intentRecognizer!!.recognizeOnceAsync()
                updateSpinnerUI(true)
            } else if(playBleep == PipelineState.listenForWakeword) {
                intentRecognizer!!.stopContinuousRecognitionAsync().get()

                logger.i(logTag, "Listening for Wakeword..")
                keywordRecognizer!!.recognizeOnceAsync(wakewordModel)
                isWakewordActive = true
                updateSpinnerUI(false)
                audioEngine!!.releaseAudioFocus()
            }
        }
    }
    /*============== NOTE AUDIO SAVED ===============*/
    fun noteCompletionCallback(newAudioPath: String) {
        currentNote.audioFile = newAudioPath
        playBleep = PipelineState.listenForWakeword
        updateStopButtonUI(false)
        recordingAudio = false
        speakText(YOUR_NOTE_HAS_BEEN_SAVED[CURRENT_TTS_LANGUAGE]!!)
        addNote()
    }
    /* Once the note object has been constructed with audio file path, it can be added to the notes stream (UI or Background Object) */
    private fun addNote() {
            experimentObject.didModifyExperiment = true
            currentNote.timeStamp = LocalDateTime.now().toString()
        if(currentNote.isStepNote) {
            currentNote.id = experimentObject.selectedStep
            currentNote.stepNumber = experimentObject.selectedStep
        } else {
            currentNote.stepNumber = -1
        }
        updateNotesUI()
    }

    /*==================================  WAKEWORD HANDLER   ======================================*/
    private var incorrectClosure : Boolean = false
    private fun releaseAzure() : Boolean {
        try {
            disposeKeywordRecognizer()
            disposeIntentRecognizer()
            disposeSynthesizer()
            microphoneStream?.close()
            microphoneStream = null
        } catch (error: Error) {
            logger.i(
                logTag,
                "Error during release of Azure resources..: " + error.localizedMessage!!
            )
            return false
        } catch (e: Throwable) {
            incorrectClosure = true
            logger.i(logTag, "Error during Azure Resource disposal: ")
            return false
        }
        return true
    }
    private fun keywordActivated() {
            isWakewordActive = false
            playBleep = PipelineState.listenForIntent
            playBleep(true)
    }
        
    private fun wakewordCancelled(event: SpeechRecognitionCanceledEventArgs) {
        logger.i(
            logTag,
            "Wakeword was cancelled. ${event.reason} ${event.errorDetails} ${event.errorCode}"
        )
        isWakewordActive = false
        logger.i(logTag, "[${Thread.currentThread().name}] Cancellation Error code: ${event.errorCode}")
            //Unless we attempted a shutdown or overrided the wakeword, attempt to restart
        when {
            incorrectClosure -> {
                disposeKeywordRecognizer()
            }
            wakewordOverride -> {
                /*User switched screen off after override
                listeningForIntents = true
                verifyMicrophoneStream()*/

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


    private fun createSynthesizer(){
        synthesizer = SpeechSynthesizer(speechSynthesisConfig)
        logger.i(logTag, "Adding Synthesizer Event Listeners..")
        synthesizer!!.SynthesisCompleted.addEventListener(speechCompletedEventListener)
        synthesizer!!.SynthesisCanceled.addEventListener(speechCancelledEventListener)
    }
    fun logCurrentContext() {
       /* val currentThreadName = Thread.currentThread().name
        val currentClassName = this::class.java.simpleName
        logger.i("ContextLog", "Current class: $currentClassName, Current thread: $currentThreadName")*/
    }

    /*============================== TEXT-TO-SPEECH PROTOCOL ===========================*/
        private var speechQueue : ArrayDeque<String> =  ArrayDeque()
        fun speakSSML(s: String) {
            if(speechActive || recordingAudio || !IS_INTERNET_AVAILABLE){
                logger.i(logTag, "[Speak SSML] Adding $s to Speech Queue..")
                speechQueue.add(s)
                return
            }
            audioEngine?.requestAudioFocus()
            val cleanText = cleanUpTextForSSML(s)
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
            currentSpeech = s
            speechSynthesisConfig?.speechSynthesisLanguage = CURRENT_TTS_LANGUAGE
            speechSynthesisConfig?.speechSynthesisVoiceName = SSML_SPEAKER

            createSynthesizer()
            //android.os.Process.setThreadPriority(android.os.Process.THREAD_PRIORITY_AUDIO)
            synthesizer?.SpeakSsmlAsync(ssml)

            toggleSpeechActive(true)

        }


        private fun cleanUpTextForSSML(inputText: String): String {
            // Perform initial replacements for SSML escape characters
            var cleanedText = inputText
                .replace("_", " ")
                .replace("&", "&amp;")
                .replace("'", "&apos;")
                .replace(">", "&gt;")
                .replace("<", "&lt;")
                .replace("\"", "&quot;")
            
            // Define replacements for number + space + unit format
            val replacements = mapOf(
                """(\d+)\sµl""" to """$1 microliters""",
                """(\d+)\sµM""" to """$1 micromolar""",
                """(\d+)\s°C""" to """$1 degrees Celsius""",
                """(\d+)\smg""" to """$1 milligrams""",
                """(\d+)\sml""" to """$1 milliliters""",
                """(\d+)\sµl""" to """$1 microliters""",
                """(\d+)\sμl""" to """$1 microliters """, // Alternative micro symbol
                """(\d+)\sng""" to """$1 nanograms""",
                """(\d+)\sµg""" to """$1 micrograms""",
                """(\d+)\sμg""" to """$1 micrograms""", // Alternative micro symbol
                """(\d+)\sg(?=\s|$)""" to """$1 grams""", // Ensure space or end after grams
                """(\d+)\sM""" to """$1 molar""",
                """(\d+)\snM""" to """$1 nanomolar""",
                """(\d+)\sµM""" to """$1 micromolar""",
                """(\d+)\sμM""" to """$1 micromolar""", // Alternative micro symbol
                """(\d+)\spmol""" to """$1 picomoles""",
                """(\d+)\ss(?=\s|$)""" to """$1 seconds""", // Ensure space or end after seconds
                """(\d+)\smin(?=\s|$)""" to """$1 minutes""", // Ensure space or end after minutes
                """(\d+)\sh(?=\s|$)""" to """$1 hours""" // Ensure space or end after hours
            )
            
            // Apply replacements for units
            for ((pattern, replacement) in replacements) {
                cleanedText = Regex(pattern).replace(cleanedText, replacement)
            }
            
            return cleanedText
        }
        

        private fun speakText(s: String) {
            logger.i(logTag, "[Speak TTS] recordingAudio $recordingAudio")
            logger.i(logTag, "[Speak TTS] speechActive $speechActive ")
            logger.i(logTag, "[Speak TTS] IS_INTERNET_AVAILABLE $IS_INTERNET_AVAILABLE")
            if(speechActive || recordingAudio || !IS_INTERNET_AVAILABLE){
                logger.i(logTag, "[Speak Text] Adding $s to Speech Queue..")
                speechQueue.add(s)
                return
            }
            logger.i(logTag, "[Speak Text] REQUESTING AUDIO FOCUS")

            logCurrentContext()
            audioEngine?.requestAudioFocus()
            currentSpeech = s
            speechSynthesisConfig?.speechSynthesisLanguage = CURRENT_TTS_LANGUAGE
            speechSynthesisConfig?.speechSynthesisVoiceName = TTS_SPEAKER
            createSynthesizer()
            //android.os.Process.setThreadPriority(android.os.Process.THREAD_PRIORITY_AUDIO)
            synthesizer?.SpeakTextAsync(s)
            toggleSpeechActive(true)

    }
    private val executor = Executors.newSingleThreadExecutor()
    private var playBleep : PipelineState = PipelineState.listenForWakeword
    private var currentSpeech = ""
    fun synthesisCompletedEventHandler_ProtocolMode() {
        toggleSpeechActive(false)
        lastSpoken = currentSpeech
        logger.i(logTag, this.playBleep.toString())
       // synthesizer?.close()
      //  audioEngine?.releaseAudioFocus()
    
        if(speechCancelled == true){
            speechCancelled = false
            this.playBleep = PipelineState.listenForWakeword
            lastSpoken = ""
            playBleep(false)
            return
        }
        logger.i(logTag, "COMPARING..");
        when {

            makeANotePhrases.contains(lastSpoken) -> {
                logger.i(logTag, "Last spoke was a Note Query..Calling MakeAnNote()");
                makeANote()
                lastSpoken = ""
                playBleep(true)
                return
            }
            questionPhrases.any{ keyword -> lastSpoken.contains(keyword, ignoreCase = true) } -> {
                var foundQuestionPhrase = questionPhrases.find { keyword -> lastSpoken.contains(keyword, ignoreCase = true) }
                    if (foundQuestionPhrase != null) {
                        if(foundQuestionPhrase == "... This step contains a table, do you want to open it in table mode?" ||
                        foundQuestionPhrase == "... Este paso contiene una tabla, ¿quieres abrirla en modo tabla?" ||
                        foundQuestionPhrase == "... Cette étape contient un tableau, voulez-vous l'ouvrir en mode tableau ?" ||
                        foundQuestionPhrase == "... Dieser Schritt enthält eine Tabelle, möchten Sie sie im Tabellenmodus öffnen?" ||
                        foundQuestionPhrase == "... Tämä vaihe sisältää taulukon, haluatko avata sen taulukkotilassa?" ||
                        foundQuestionPhrase == "... Deze stap bevat een tabel, wil je die openen in tabelmodus?"
                        ){
                            runOnUiThread {
                                protocolChannel.invokeMethod("intentFilter", mapOf("lastIntent" to "openTable", "intentFilter" to "confirmYesNo"))
                            }
                            this.playBleep = PipelineState.listenForIntent
                            lastSpoken = ""
                            playBleep(true)
                            return
                        }
                        if(foundQuestionPhrase == "... This step contains a timer, do you want to start it now?" ||
                        foundQuestionPhrase == "... Este paso contiene un temporizador, ¿quieres iniciarlo ahora?" ||
                        foundQuestionPhrase == "... Cette étape contient un minuteur, voulez-vous le démarrer maintenant ?" ||
                        foundQuestionPhrase == "... Dieser Schritt enthält einen Timer, möchten Sie ihn jetzt starten?" ||
                        foundQuestionPhrase == "... Tämä vaihe sisältää ajastimen, haluatko käynnistää sen nyt?" ||
                        foundQuestionPhrase == "... Deze stap bevat een timer, wil je die nu starten?"){
                            runOnUiThread {
                                protocolChannel.invokeMethod("intentFilter", mapOf("lastIntent" to "startTimer", "intentFilter" to "confirmYesNo"))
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
                awaitingMicrophoneStreamReboot = true
                this.playBleep = PipelineState.listenForWakeword
                lastSpoken = ""
                playBleep(false)
                return
            }
            nuetralPhrases.any { lastSpoken.matches(Regex(it)) } -> {
                logger.i(logTag, "[VOICE SERVICE] Nuetral Phrase Spoken, check speech queue")
                lastSpoken = ""
                if(speechQueue.size > 0){
                    speakText(speechQueue.removeFirst())
                } else {
                    playBleep = PipelineState.listenForWakeword
                    //verifyMicrophoneStream()
                }
                return
            }
            else -> {
                logger.i(logTag, "[Protocol Mode] Voice Command lifecycle ended.")
                if(speechQueue.size > 0){
                    speakText(speechQueue.removeFirst())
                    return
                }
                playBleep = PipelineState.listenForWakeword
                verifyMicrophoneStream()
                return
            }
        }
    return
    }
    val tableModeConfig = TableModeConfig()
    fun synthesisCompletedEventHandler_TableMode() {

        toggleSpeechActive(false)
        lastSpoken = currentSpeech
        logger.i(logTag, lastSpoken)
        logger.i(logTag, this.playBleep.toString())
        //synthesizer?.close()
    //    audioEngine?.releaseAudioFocus()
        logger.i(logTag, "COMPARING..");
        when {
            nuetralPhrases.any { lastSpoken.matches(Regex(it)) } -> {
                logger.i(logTag, "[VOICE SERVICE] Nuetral Phrase Spoken, check speech queue")
                lastSpoken = ""
                if(speechQueue.size > 0){
                    speakText(speechQueue.removeFirst())
                } else {
                    playBleep = PipelineState.listenForWakeword
                    //verifyMicrophoneStream()
                }
                return
            }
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
                logger.i(logTag, "[Table Mode] Voice Command lifecycle ended.")
                if(speechQueue.size > 0){
                    speakText(speechQueue.removeFirst())
                    return
                }
                playBleep = PipelineState.listenForWakeword
                verifyMicrophoneStream()
                return
            }
        }
    return
    }

    private fun manuallyStopNote() {
        noteManager?.requestStopNote()
    }
    /*==================== INTENT RECOGNITION ===============================*/
    private fun handleIntentCancelled(e: SpeechRecognitionCanceledEventArgs){
        logger.i(logTag, "Intent Recognizer was cancelled. ${e.errorCode} ${e.errorDetails}")
        //updateSpinnerUI(false) TODO: Do we need it here?
        logCurrentContext()
        noIntentFound()
    }
    private fun disposeKeywordRecognizer(){
        logger.i(logTag, "[Keyword Recognizer] Disposing..")
        keywordRecognizer!!.stopRecognitionAsync().get()
        keywordRecognizer!!.recognized.removeEventListener(keywordRecognizedEventListener)
        keywordRecognizer!!.canceled.removeEventListener(keywordCancelledEventListener)
        keywordRecognizer?.close()
        keywordRecognizer = null
    }
    private fun disposeSynthesizer(){
        logger.i(logTag, "[Speech Synthesizer] Disposing..")
        synthesizer?.StopSpeakingAsync()?.get()
        synthesizer?.SynthesisCanceled?.removeEventListener(speechCancelledEventListener)
        synthesizer?.SynthesisCompleted?.removeEventListener(speechCompletedEventListener)
        synthesizer?.close()
        synthesizer = null
    }
    private fun disposeIntentRecognizer(){
        logger.e(logTag, "[Intent Recognizer] Disposing..")
        intentRecognizer?.stopContinuousRecognitionAsync()?.get()
        intentRecognizer?.recognized?.removeEventListener(recognizedEventListener)
        intentRecognizer?.canceled?.removeEventListener(canceledEventListener)
        intentRecognizer?.close()
        intentRecognizer = null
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
        var volume = 50; // Volume for default speaker
        val currentOutputDevice = audioEngine?.getCurrentOutputDevice()
        
        logger.i(logTag, "CURRENT OUTPUT $currentOutputDevice")
        if(currentOutputDevice == "Wired" || currentOutputDevice == "Bluetooth"){
            volume = 100;
        }

        val toneGenerator = ToneGenerator(AudioManager.STREAM_MUSIC, volume)

        if(positive){
            toneGenerator.startTone(ToneGenerator.TONE_CDMA_ALERT_CALL_GUARD, 200)
        } else {
            toneGenerator.startTone(ToneGenerator.TONE_CDMA_NETWORK_BUSY_ONE_SHOT, 200)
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
                        logger.e(logTag, "TOGGLE SPINNER TABLE")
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

    /* Start Note Making lifecycle via Intent Trigger */
    private fun makeANote(){
        recordingAudio = true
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
    fun beepFinishedPlaying_TableMode() {
        logger.i(logTag, "BEEP FINISHED WITH $playBleep on Table Mode")

        if(this.playBleep == PipelineState.listenForWakeword) {
            listeningForIntents = false
            logger.i(logTag, "${this.playBleep}")
            if(speechQueue.size > 0){
                logger.i(logTag, "[Table Mode] Speech Queue not empty. Playing Queued Speech..")
                speakText(speechQueue.removeFirst())
                return
            }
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

        if(this.playBleep == PipelineState.listenForWakeword) {
            listeningForIntents = false
            logger.i(logTag, "${this.playBleep}")
            if(speechQueue.size > 0){
                logger.i(logTag, "[Protocol Mode] Speech Queue not empty. Playing Queued Speech..")
                speakText(speechQueue.removeFirst())
                return
            }
            verifyMicrophoneStream()
        } else if(this.playBleep == PipelineState.listenForIntent) {
            listeningForIntents = true
            verifyMicrophoneStream()
        }
        else if(this.playBleep == PipelineState.recordAudio){
            logger.i(logTag, "Starting Audio Record Manager...")
            val randomName = (System.currentTimeMillis() / 1000).toString()
            //@TODO: confirm getApplicationContext usage when app is closed

            noteManager!!.start("${applicationContext.getExternalFilesDir(null)?.absolutePath}${File.separator}recording_${randomName}")
        } else {
            logger.e(logTag, "[PROTOCOL MODE] Invalid Pipeline State inside beepFinishedPlaying $playBleep")
        }

    }

    fun recordShortSpeech() {
        recordingAudio = true
        logger.i(logTag, "[Speech Recognizer] Recording Short Speech..")
        speechRecognizer = SpeechRecognizer(speechRecognitionConfig)
        speechRecognizer!!.recognized.addEventListener(shortSpeechRecognizedEventListener)
        speechRecognizer!!.recognizeOnceAsync()
        playBleep = PipelineState.listenForWakeword
    }
    var emptyVoiceInputCounter = 0

    private fun handleShortSpeechRecognized(speechRecognitionEventArgs: SpeechRecognitionEventArgs){
        val cellInput = speechRecognitionEventArgs.result.text
        recordingAudio = false
        if(cellInput == null || cellInput == ""){
            if(emptyVoiceInputCounter == 0){
                logger.i(logTag, "[Short Speech Recognizer] No speech detected, retrying...")
                emptyVoiceInputCounter++
                playBleep = PipelineState.recordSpeech
                playBleep(true)
                return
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

}