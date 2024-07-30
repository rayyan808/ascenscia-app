package com.ascenscia.ascenscia

import android.media.MediaRecorder
import android.os.Handler
import android.os.Looper
import androidx.lifecycle.MutableLiveData
import com.konovalov.vad.VadConfig
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject
import java.lang.reflect.Method

const val DEBUG_MODE = true
val logger : Log = Log()
fun runOnUiThread(runnable: Runnable) {
    Handler(Looper.getMainLooper()).post(runnable)
}
/*================== FLUTTER API CHANNELS =====================*/
lateinit var activityChannel: MethodChannel
lateinit var uiChannel: MethodChannel
lateinit var protocolChannel: MethodChannel
lateinit var tableChannel: MethodChannel
lateinit var bluetoothChannel : MethodChannel
lateinit var exoPlayerChannel: MethodChannel
lateinit var platformChannel: MethodChannel
lateinit var mainChannel: MethodChannel
const val ACTIVITY_CHANNEL = "ascenscia.api/voice"
const val UI_CHANNEL = "ascenscia.api/UI"
const val PROTOCOL_CHANNEL = "ascenscia.api/protocol"
const val TABLE_CHANNEL = "ascenscia.api/table"
const val EXOPLAYER_CHANNEL = "ascenscia.api/exoplayer"
const val BLUETOOTH_CHANNEL = "ascenscia.api/bluetooth"
const val PLATFORM_CHANNEL = "ascenscia.api/platform"
const val MAIN_CHANNEL = "ascenscia.api/mainactivity"
/*============================================================*/
var experimentJSON : JSONObject? = null
var attachedToUI : Boolean = true
var requestStopNote : MutableLiveData<Boolean> = MutableLiveData<Boolean>()

enum class PipelineState {
    listenForWakeword, listenForIntent, recordSpeech, recordAudio
}
data class ExperimentObject (
    var didModifyExperiment: Boolean = false,
    var protocolStepCount: Int = 0,
    var protocolCount: Int = 0,
    var protocolSteps: Array<String> = arrayOf(),
    var sampleCount: Int = 0,
    var samples: Array<SampleObject> = arrayOf(),
    var selectedStep: Int = 0,
    var experimentStarted: Boolean = false,
    var pendingNotes : Array<NoteObject> = arrayOf(),
    var pendingNoteCount : Int = 0,
    var timelineEvents : Map<String, String> = hashMapOf()
) {
    override fun equals(other: Any?): Boolean {
        if (this === other) return true
        if (javaClass != other?.javaClass) return false

        other as ExperimentObject

        if (didModifyExperiment != other.didModifyExperiment) return false
        if (protocolStepCount != other.protocolStepCount) return false
        if (!protocolSteps.contentEquals(other.protocolSteps)) return false
        if (sampleCount != other.sampleCount) return false
        if (!samples.contentEquals(other.samples)) return false
        if (selectedStep != other.selectedStep) return false
        if (experimentStarted != other.experimentStarted) return false
        if (!pendingNotes.contentEquals(other.pendingNotes)) return false
        if (pendingNoteCount != other.pendingNoteCount) return false

        return true
    }

    override fun hashCode(): Int {
        var result = didModifyExperiment.hashCode()
        result = 31 * result + protocolStepCount
        result = 31 * result + protocolSteps.contentHashCode()
        result = 31 * result + sampleCount
        result = 31 * result + samples.contentHashCode()
        result = 31 * result + selectedStep
        result = 31 * result + experimentStarted.hashCode()
        result = 31 * result + pendingNotes.contentHashCode()
        result = 31 * result + pendingNoteCount
        return result
    }
}

data class NoteObject(
    var description : String = "",
    var isStepNote : Boolean = false,
    var stepNumber: Int = -1,
    var id : Int = -1,
    var audioFile: String = "initial",
    var confidence: Double = 0.8,
    var timeStamp: String = "?"
)
object NoteState {
    var recorded: MutableLiveData<Boolean> = MutableLiveData<Boolean>()
    //Boolean Triggers for communicating changes from MainActivity to external
    var makingNote : MutableLiveData<Boolean> = MutableLiveData<Boolean>()
    var startRecording = false
    //LiveData for communicating changes from external to MainActivity
    var audioPath : MutableLiveData<String?> = MutableLiveData<String?>()
}
data class SampleObject(
    var name  : String = "Name Empty",
    var location : String = "Location Empty",
    var locationDrawer : String = "Drawer Empty",
    var locationBox : String = "Box Empty",
    var locationPosition : Int = -1
)

var microphoneReady : MutableLiveData<Boolean> = MutableLiveData<Boolean>()
internal enum class BluetoothState {
    CONNECTED, DISCONNECTED, ERROR
}
var BLUETOOTH_MIC_PROFILE_MAP : Map<String, Int> = mapOf("Default" to MediaRecorder.AudioSource.DEFAULT, "Normal" to MediaRecorder.AudioSource.MIC, "Communication" to MediaRecorder.AudioSource.VOICE_COMMUNICATION, "Voice Recognition" to MediaRecorder.AudioSource.VOICE_RECOGNITION, "Voice Call" to MediaRecorder.AudioSource.VOICE_CALL, "Unprocessed" to MediaRecorder.AudioSource.UNPROCESSED)
var BLUETOOTH_MIC_PROFILE : Int = BLUETOOTH_MIC_PROFILE_MAP["Communication"]!!
var LANGUAGE_APPIDS : Map<String, String> = mapOf("en-US" to "e76c5d71-abeb-4968-ac13-f92471a2a127", "es-ES" to "6af0186a-41e4-4163-b14f-339058871941", "fr-FR" to "7b1fc786-75c9-499d-a196-177cab0500f1", "de-DE" to "946146cf-dfa3-4434-ac31-249b649c9a7e", "fi-FI" to "75e9d54d-a596-4fe1-aaf7-d0e239dde9fd")
var LANGUAGE_SPEAKER : Map<String, String> = mapOf("en-US" to "en-US-JennyNeural", "es-ES" to "es-ES-ElviraNeural", "de-DE" to "de-DE-ElkeNeural", "fr-FR" to "fr-FR-DeniseNeural")

var IS_INTERNET_AVAILABLE : Boolean = true

// Different responses for different langs
var SORRY_I_DIDNT_GET_THAT : Map<String, String> = mapOf("en-US" to "Sorry, I didn't get that", "es-ES" to "Perdón, no lo entendí", "de-DE" to "Entschuldigung, das habe ich nicht verstanden.", "fr-FR" to "Désolé, je n'ai pas compris.")
var WHAT_IS_YOUR_NOTE : Map<String, String> = mapOf("en-US" to "What is your note?", "es-ES" to "¿Cuál es su nota?", "de-DE" to "Wie lautet Ihre Notiz?", "fr-FR" to "Quelle est votre note?")
var WHAT_IS_YOUR_STEP_NOTE : Map<String, String> = mapOf("en-US" to "What is your step note?", "es-ES" to "¿Cuál es su nota de paso?", "de-DE" to "Wie lautet Ihre Schrittnotiz", "fr-FR" to "Quelle est votre note d'étape ?")
var YOUR_NOTE_HAS_BEEN_SAVED : Map<String, String> = mapOf("en-US" to "Your note has been saved", "es-ES" to "Tu nota ha sido guardada", "de-DE" to "Ihre Notiz wurde gespeichert", "fr-FR" to "Votre note a été enregistrée")
var MAXIMUM_TIMERS_REACHED: Map<String, String> = mapOf("en-US" to "Maximum number of timers reached", "es-ES" to "Número máximo de temporizadores alcanzado", "de-DE" to "Maximale Anzahl von Timern erreicht", "fr-FR" to "Nombre maximum de temporisations atteint")
var THERE_IS_NO_TIMER_RUNNING : Map<String, String> = mapOf("en-US" to "There is no timer running", "es-ES" to "No hay temporizador en marcha", "de-DE" to "Es ist kein Timer aktiv", "fr-FR" to "Il n'y a pas de minuterie en marche")
var THERE_ARE : Map<String, String> = mapOf("en-US" to "There are ", "es-ES" to "Quedan ", "de-DE" to "Es sind noch ", "fr-FR" to "Il reste ")
var MINUTES_AND : Map<String, String> = mapOf("en-US" to "minutes & ", "es-ES" to "minutos & ", "de-DE" to "Minuten & ", "fr-FR" to "minutes & ")
var SECONDS_LEFT : Map<String, String> = mapOf("en-US" to "Seconds left", "es-ES" to "segundos", "de-DE" to "Sekunden übrig", "fr-FR" to "secondes")
var SORRY_I_DIDNT_GET_THE_NUMBER_OF_MINUTES : Map<String, String> = mapOf("en-US" to "Sorry I didn't get the number of minutes", "es-ES" to "Lo siento, no entendí el número de minutos", "de-DE" to "Entschuldigung, ich habe die Anzahl der Minuten nicht verstanden.", "fr-FR" to "Désolé, je n'ai pas compris le nombre de minutes.")
var STARTING_TIMER_FOR : Map<String, String> = mapOf("en-US" to "Starting timer for ", "es-ES" to "Inicio del temporizador durante ", "de-DE" to "Starten des Timers für ", "fr-FR" to "Démarrage de la minuterie pour ")
var MINUTES : Map<String, String> = mapOf("en-US" to "minutes", "es-ES" to "minutos", "de-DE" to "Minuten", "fr-FR" to "minutes")
var SORRY_I_DIDNT_GET_STEP_NUMBER : Map<String, String> = mapOf("en-US" to "Sorry I didn't get the step number", "es-ES" to "Lo siento, no entendí el número de paso", "de-DE" to "Entschuldigung, ich habe die Schrittnummer nicht verstanden.", "fr-FR" to "Désolé, je n'ai pas compris le numéro de l'étape.")

var TIMER_ONE_HAS_ENDED : Map<String, String> = mapOf("en-US" to "Timer 1 has ended", "es-ES" to "Temporizador 1 ha terminado", "de-DE" to "Timer 1 ist abgelaufen", "fr-FR" to "Minuterie 1 est terminée")
var TIMER_TWO_HAS_ENDED : Map<String, String> = mapOf("en-US" to "Timer 2 has ended", "es-ES" to "Temporizador 2 ha terminado", "de-DE" to "Timer 2 ist abgelaufen", "fr-FR" to "Minuterie 2 est terminée")
var TIMER_THREE_HAS_ENDED : Map<String, String> = mapOf("en-US" to "Timer 3 has ended", "es-ES" to "Temporizador 3 ha terminado", "de-DE" to "Timer 3 ist abgelaufen", "fr-FR" to "Minuterie 3 est terminée")
var TIMER_ONE_CANCELLED: Map<String, String> = mapOf("en-US" to "Timer 1 cancelled", "es-ES" to "Temporizador 1 cancelado", "de-DE" to "Timer 1 abgebrochen", "fr-FR" to "Minuterie 1 annulée")
var TIMER_TWO_CANCELLED: Map<String, String> = mapOf("en-US" to "Timer 2 cancelled","es-ES" to "Temporizador 2 cancelado","de-DE" to "Timer 2 abgebrochen","fr-FR" to "Minuterie 2 annulée")
var TIMER_THREE_CANCELLED: Map<String, String> = mapOf( "en-US" to "Timer 3 cancelled","es-ES" to "Temporizador 3 cancelado","de-DE" to "Timer 3 abgebrochen", "fr-FR" to "Minuterie 3 annulée")
var INVALID_STEP_NUMBER : Map<String, String> = mapOf("en-US" to "Invalid step number", "es-ES" to "Número de paso no válido", "de-DE" to " Ungültige Schrittnummer", "fr-FR" to "Numéro d'étape non valide")
var INVALID_TIMER_NUMBER : Map<String, String> = mapOf("en-US" to "Invalid timer number", "es-ES" to "Número de temporizador no válido", "de-DE" to " Ungültige timer nummer", "fr-FR" to "Numéro de minuterie non valide")
var INVALID_SAMPLE_NUMBER : Map<String, String> = mapOf("en-US" to "Invalid sample number", "es-ES" to "Número de muestra no válido", "de-DE" to " Ungültige Musternummer", "fr-FR" to "Numéro d'échantillon non valide")
var YOU_DID_NOT_START_THE_PROTOCOL : Map<String, String> = mapOf("en-US" to "You did not start the protocol yet.", "es-ES" to "Aún no ha iniciado el protocolo.", "de-DE" to "Sie haben das Protokoll noch nicht gestartet.", "fr-FR" to "Vous n'avez pas encore démarré le protocole.")
var YOU_CANT_MAKE_A_STEPNOTE : Map<String, String> = mapOf("en-US" to "You can't make a step note until you start the protocol.", "es-ES" to "No puedes hacer una nota de paso hasta que inicies el protocolo.", "de-DE" to " Sie können erst dann eine Schrittnotiz machen, wenn Sie das Protokoll starten.", "fr-FR" to "Vous ne pouvez pas prendre de note d'étape tant que vous n'avez pas démarré le protocole.")
var THIS_EXPERIMENT_DOESNT_HAVE_A_PROTOCOL : Map<String, String> = mapOf("en-US" to "This experiment doesn't have a protocol.", "es-ES" to "Este experimento no tiene protocolo.", "de-DE" to "Für dieses Experiment gibt es kein Protokoll.", "fr-FR" to "Cette expérience n'a pas de protocole.")
var THERE_ARE_NO_STEPS_BEFORE : Map<String, String> = mapOf("en-US" to "There are no steps before this one.", "es-ES" to "No hay pasos antes de éste.", "de-DE" to "Vor diesem Schritt gibt es keine weiteren.", "fr-FR" to "Il n'y a pas d'étape avant celle-ci.")
var THERE_ARE_NO_STEPS_AFTER : Map<String, String> = mapOf("en-US" to "There are no steps after this one.", "es-ES" to "No hay pasos después de de éste.", "de-DE" to "Nach diesem Schritt gibt es keine weiteren.", "fr-FR" to "Il n'y a pas d'autres étapes après celle-ci.")
var YOUR_SAMPLE_WITH_NAME: Map<String, String> = mapOf("en-US" to "Your sample with name: ", "es-ES" to "Su muestra con nombre: ", "de-DE" to " Ihre Muster mit dem Namen: ", "fr-FR" to "Votre échantillon portant le nom: ")
var IS_LOCATED_AT: Map<String, String> = mapOf("en-US" to " is located at ", "es-ES" to " se encuentra en ", "de-DE" to " befindet sich unter ", "fr-FR" to " se trouve à ")
var STOPPING_YOUR_TIMER: Map<String, String> = mapOf("en-US" to "Stopped your timer", "es-ES" to "Apagar el temporizador", "de-DE" to "Ich stoppe deinen Timer.", "fr-FR" to "Arrêt du minuteur")
var AND : Map<String, String> = mapOf("en-US" to "and ", "es-ES" to "y ", "de-DE" to "und ", "fr-FR" to "et ")
var SECONDS : Map<String, String> = mapOf("en-US" to "seconds", "es-ES" to "segundos", "de-DE" to "Sekunden", "fr-FR" to "secondes")

var CURRENT_TTS_LANGUAGE = "en-US"
var CURRENT_PROTOCOL_TTS_LANGUAGE = "en-US"
var CURRENT_LANGUAGE = "en-US"
var CURRENT_VOICE_SPEED = "+0"
var CURRENT_WAKEWORD = "ascenscia.table"
var STOP_TTS_MODEL = "stop_tts_wakeword.table"
var STOP_NOTE_MODEL = "stop_note_wakeword.table"
var NOTE_CUTOFF : Int = 40
var GAP_LIMIT : Int = 3
var VAD_AGGRESSION : String = "veryAggressive"
var VAD_AGGRESSION_MAP : Map<String, VadConfig.Mode> = mapOf("quality" to VadConfig.Mode.NORMAL, "aggressive" to VadConfig.Mode.AGGRESSIVE,"veryAggressive" to VadConfig.Mode.VERY_AGGRESSIVE,"lowBitRate" to VadConfig.Mode.LOW_BITRATE)


class TableModeConfig {
    var CURRENT_TTS_LANGUAGE : String = "en-US"
    var CURRENT_VOICE_SPEED : String = "+0"
    var LANGUAGE_SPEAKER: Map<String, String> = mapOf("en-US" to "en-US-JennyNeural")
    var sorry_i_didnt_get_that = "Sorry, I didn't get that"
    var positivePhrases = listOf("How can I help?", "What is the value?")
    var negativePhrases = listOf("Sorry, I didn't get that", "Table Complete", "Auto Mode Paused", "Leaving table")
    var input_cell_phrase = "♕"
    var what_is_the_value = "What is the value?"
}

var INTENTS_PROTOCOLMODE : List<String> = listOf("Test","makeANote", "makeAStepNote", "startProtocol", "next", "previous", "jump", "repeat", "setTimer", "setTimerSeconds", "help", "secretSalsa", "sampleSearch", "timerUpdate", "stopTimer", "switchProtocol", "None")
var INTENTS_LABOPERATORMODE : List<String> = listOf("uberspringen", "weiter", "bestatigen", "start", "pause", "makeAStepNote", "sendNote")
var INTENTS_NOPROTOCOLMODE : List<String> = listOf("makeANote", "setTimer", "setTimerSeconds", "help", "sampleSearch", "timerUpdate", "stopTimer", "None")
