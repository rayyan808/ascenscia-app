package com.elementa.elementaapp

import android.media.AudioRecord
import android.media.MediaRecorder
import androidx.lifecycle.MutableLiveData
import com.konovalov.vad.VadConfig
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject
import java.time.LocalDate
import java.util.*

const val DEBUG_MODE = true
val logger : Log = Log()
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
const val MAIN_CHANNEL = "elementa.api/mainactivity";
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
    var pendingNoteCount : Int = 0
)
data class NoteObject(
    var description : String = "",
    var isStepNote : Boolean = false,
    var stepNumber: Int = -1,
    var id : Int = -1,
    var audioFile: String = "initial",
    var confidence: Double = 0.8,
    var timeStamp: String? = null
)
object noteState {
    var recorded: MutableLiveData<Boolean> = MutableLiveData<Boolean>()
    //Boolean Triggers for communicating changes from MainActivity to external
    var makingNote : MutableLiveData<Boolean> = MutableLiveData<Boolean>()
    var startRecording = false;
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
var clientNotification: MutableLiveData<String?> = MutableLiveData<String?>()
object bluetoothStateObject {
    var bluetoothStatus: MutableLiveData<String?> = MutableLiveData<String?>()
}
var microphoneReady : MutableLiveData<Boolean> = MutableLiveData<Boolean>()
internal enum class BluetoothState {
    CONNECTED, UNSUPPORTED, DISCONNECTED, CONNECTING, ERROR
}
var BLUETOOTH_MIC_PROFILE_MAP : Map<String, Int> = mapOf("Default" to MediaRecorder.AudioSource.DEFAULT, "Normal" to MediaRecorder.AudioSource.MIC, "Communication" to MediaRecorder.AudioSource.VOICE_COMMUNICATION, "Voice Recognition" to MediaRecorder.AudioSource.VOICE_RECOGNITION, "Voice Call" to MediaRecorder.AudioSource.VOICE_CALL, "Unprocessed" to MediaRecorder.AudioSource.UNPROCESSED)
var BLUETOOTH_MIC_PROFILE : Int = BLUETOOTH_MIC_PROFILE_MAP["Normal"]!!

var NOTE_CUTOFF : Int = 40
var GAP_LIMIT : Int = 3
var VAD_AGGRESSION : String = "veryAggressive"
var VAD_AGGRESSION_MAP : Map<String, VadConfig.Mode> = mapOf("quality" to VadConfig.Mode.NORMAL, "aggressive" to VadConfig.Mode.AGGRESSIVE,"veryAggressive" to VadConfig.Mode.VERY_AGGRESSIVE,"lowBitRate" to VadConfig.Mode.LOW_BITRATE)