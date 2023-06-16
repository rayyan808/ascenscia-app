package com.elementa.elementaapp

import android.media.MediaRecorder
import android.os.Handler
import android.os.Looper
import androidx.lifecycle.MutableLiveData
import com.konovalov.vad.VadConfig
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject

const val DEBUG_MODE = true
val logger : Log = Log()
fun runOnUiThread(runnable: Runnable) {
    Handler(Looper.getMainLooper()).post(runnable)
}
/*================== FLUTTER API CHANNELS =====================*/
lateinit var activityChannel: MethodChannel
lateinit var bluetoothChannel : MethodChannel
lateinit var exoPlayerChannel: MethodChannel
lateinit var platformChannel: MethodChannel
lateinit var mainChannel: MethodChannel
const val ACTIVITY_CHANNEL = "elementa.api/spokestack"
const val EXOPLAYER_CHANNEL = "elementa.api/exoplayer"
const val BLUETOOTH_CHANNEL = "elementa.api/bluetooth"
const val PLATFORM_CHANNEL = "elementa.api/platform"
const val MAIN_CHANNEL = "elementa.api/mainactivity"
/*============================================================*/
var experimentJSON : JSONObject? = null
var attachedToUI : Boolean = true
var requestStopNote : MutableLiveData<Boolean> = MutableLiveData<Boolean>()
data class ExperimentObject (
    var didModifyExperiment: Boolean = false,
    var protocolCount: Int = 0,
    var protocols: Array<String> = arrayOf(),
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
        if (protocolCount != other.protocolCount) return false
        if (!protocols.contentEquals(other.protocols)) return false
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
        result = 31 * result + protocolCount
        result = 31 * result + protocols.contentHashCode()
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
var LANGUAGE_APPIDS : Map<String, String> = mapOf("en-US" to "e76c5d71-abeb-4968-ac13-f92471a2a127", "es-ES" to "6af0186a-41e4-4163-b14f-339058871941", "fr-FR" to "7b1fc786-75c9-499d-a196-177cab0500f1", "de-DE" to "946146cf-dfa3-4434-ac31-249b649c9a7e")
var LANGUAGE_SPEAKER : Map<String, String> = mapOf("en-US" to "en-US-JennyNeural", "es-ES" to "es-ES-ElviraNeural", "de-DE" to "de-DE-ElkeNeural", "fr-FR" to "fr-FR-DeniseNeural")


// Different responses for different langs
var SORRY_I_DIDNT_GET_THAT : Map<String, String> = mapOf("en-US" to "Sorry, I didn't get that", "es-ES" to "Perdón, no lo entendí", "de-DE" to "Entschuldigung, das habe ich nicht verstanden.", "fr-FR" to "Désolé, je n'ai pas compris.")
var WHAT_IS_YOUR_NOTE : Map<String, String> = mapOf("en-US" to "What is your note?", "es-ES" to "¿Cuál es su nota?", "de-DE" to "Wie lautet Ihre Notiz?", "fr-FR" to "Quelle est votre note ?")
var WHAT_IS_YOUR_STEP_NOTE : Map<String, String> = mapOf("en-US" to "What is your step note?", "es-ES" to "¿Cuál es su nota de paso?", "de-DE" to "Wie lautet Ihre Schrittnotiz", "fr-FR" to "Quelle est votre note d'étape ?")
var YOUR_NOTE_HAS_BEEN_SAVED : Map<String, String> = mapOf("en-US" to "Your note has been saved", "es-ES" to "Tu nota ha sido guardada", "de-DE" to "Ihre Notiz wurde gespeichert", "fr-FR" to "Votre note a été enregistrée")



var CURRENT_TTS_LANGUAGE = "en-US"
var CURRENT_LANGUAGE = "en-US"
var CURRENT_WAKEWORD = "keyword.table"
var NOTE_CUTOFF : Int = 40
var GAP_LIMIT : Int = 3
var VAD_AGGRESSION : String = "veryAggressive"
var VAD_AGGRESSION_MAP : Map<String, VadConfig.Mode> = mapOf("quality" to VadConfig.Mode.NORMAL, "aggressive" to VadConfig.Mode.AGGRESSIVE,"veryAggressive" to VadConfig.Mode.VERY_AGGRESSIVE,"lowBitRate" to VadConfig.Mode.LOW_BITRATE)



var INTENTS_LABOPERATORMODE : List<String> = listOf("confirm", "continue", "done", "tare", "print", "eln")
var INTENTS_PROTOCOLMODE : List<String> = listOf("Test","makeANote", "makeAStepNote", "startProtocol", "next", "previous", "jump", "repeat", "setTimer", "help", "secretSalsa", "sampleSearch", "timerUpdate", "stopTimer", "None")
var INTENTS_NOPROTOCOLMODE : List<String> = listOf("makeANote", "setTimer", "help", "sampleSearch", "timerUpdate", "stopTimer", "None")
