package com.ascenscia.ascenscia

import android.media.MediaRecorder
import android.os.Handler
import android.os.Looper
import androidx.lifecycle.MutableLiveData
import androidx.lifecycle.Observer
import com.konovalov.vad.VadConfig
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject

const val DEBUG_MODE = true
val logger : Log = Log()
fun runOnUiThread(runnable: Runnable) {
    Handler(Looper.getMainLooper()).post(runnable)
}
/*================== FLUTTER API CHANNELS =====================*/
enum class ButtonState(val value: String) {
    Wakeword("wakeword"),
    Intent("intent"),
    Speech("speech"),
    Note("note")
}

const val VOICE_CHANNEL = "ascenscia.api/voice"
const val UI_CHANNEL = "ascenscia.api/UI"
const val PROTOCOL_CHANNEL = "ascenscia.api/protocol"
const val TABLE_CHANNEL = "ascenscia.api/table"
const val AUDIO_CHANNEL = "ascenscia.api/audio"
const val BLUETOOTH_CHANNEL = "ascenscia.api/bluetooth"
const val PLATFORM_CHANNEL = "ascenscia.api/platform"


lateinit var bluetoothChannel : MethodChannel
/*============================================================*/
var experimentJSON : JSONObject? = null
var attachedToUI : Boolean = true
var bluetoothConnected : Boolean = false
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



data class SampleObject(
    var name  : String = "Name Empty",
    var location : String = "Location Empty",
    var locationDrawer : String = "Drawer Empty",
    var locationBox : String = "Box Empty",
    var locationPosition : Int = -1
)

var BLUETOOTH_MIC_PROFILE_MAP : Map<String, Int> = mapOf("Default" to MediaRecorder.AudioSource.DEFAULT, "Normal" to MediaRecorder.AudioSource.MIC, "Communication" to MediaRecorder.AudioSource.VOICE_COMMUNICATION, "Voice Recognition" to MediaRecorder.AudioSource.VOICE_RECOGNITION, "Voice Call" to MediaRecorder.AudioSource.VOICE_CALL, "Unprocessed" to MediaRecorder.AudioSource.UNPROCESSED)
var BLUETOOTH_MIC_PROFILE : Int = BLUETOOTH_MIC_PROFILE_MAP["Communication"]!!
var LANGUAGE_APPIDS : Map<String, String> = mapOf("en-US" to "e76c5d71-abeb-4968-ac13-f92471a2a127", "es-ES" to "6af0186a-41e4-4163-b14f-339058871941", "fr-FR" to "7b1fc786-75c9-499d-a196-177cab0500f1", "de-DE" to "946146cf-dfa3-4434-ac31-249b649c9a7e", "fi-FI" to "75e9d54d-a596-4fe1-aaf7-d0e239dde9fd", "nl-NL" to "e6b77c60-195a-4f0c-a9b9-353560f7c97b")
var TTS_SPEAKER : String = "en-US-JennyNeural"
var SSML_SPEAKER : String = "en-US-JennyNeural"
var IS_INTERNET_AVAILABLE : Boolean = true

// Different responses for different langs
var SORRY_I_DIDNT_GET_THAT : Map<String, String> = mapOf("en-US" to "Sorry, I didn't get that", "es-ES" to "Perdón, no lo entendí", "de-DE" to "Entschuldigung, das habe ich nicht verstanden.", "fr-FR" to "Désolé, je n'ai pas compris.", "nl-NL" to "Sorry, dat begrijp ik niet.")
var YOUR_NOTE_HAS_BEEN_SAVED : Map<String, String> = mapOf("en-US" to "Your note has been saved", "es-ES" to "Tu nota ha sido guardada", "de-DE" to "Ihre Notiz wurde gespeichert", "fr-FR" to "Votre note a été enregistrée", "nl-NL" to "Je notitie is opgeslagen.")

var CURRENT_TTS_LANGUAGE = "en-US"
var CURRENT_SSML_LANGUAGE = "en-US"
var CURRENT_LANGUAGE = "en-US"
var CURRENT_VOICE_SPEED = "+0"
var CURRENT_WAKEWORD = "ascenscia.table"
var NOTE_CUTOFF : Int = 40
var GAP_LIMIT : Int = 3
var VAD_AGGRESSION : String = "veryAggressive"
var VAD_AGGRESSION_MAP : Map<String, VadConfig.Mode> = mapOf("quality" to VadConfig.Mode.NORMAL, "aggressive" to VadConfig.Mode.AGGRESSIVE,"veryAggressive" to VadConfig.Mode.VERY_AGGRESSIVE,"lowBitRate" to VadConfig.Mode.LOW_BITRATE)


class TableModeConfig {
    var negativePhrases = listOf("Sorry, I didn't get that", "Table Complete", "Auto Mode Paused", "Leaving table")
    var input_cell_phrase = "♕"
    var what_is_the_value = "What is the value?"
}