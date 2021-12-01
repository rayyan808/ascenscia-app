package com.elementa.elementalabs

import androidx.lifecycle.MutableLiveData
import io.flutter.plugin.common.MethodChannel

/*================== FLUTTER API CHANNELS =====================*/
lateinit var activityChannel: MethodChannel
lateinit var bluetoothChannel : MethodChannel
lateinit var exoPlayerChannel: MethodChannel
const val ACTIVITY_CHANNEL = "elementa.api/spokestack"
const val EXOPLAYER_CHANNEL = "elementa.api/exoplayer"
const val BLUETOOTH_CHANNEL = "elementa.api/bluetooth"
/*============================================================*/
object experimentObject {
    var protocolCount = 0
    var protocols = arrayOf<String>()
    var selectedIndex = 0
    var experimentStarted = false
    var noteList = emptyMap<String,Map<String,Int>>() //<AudioFile, <Transcript, Confidence>
}
object noteState {
    //Boolean Triggers for communicating changes from MainActivity to external
    var makingNote : MutableLiveData<Boolean> = MutableLiveData<Boolean>()
    var startRecording = false;
    //LiveData for communicating changes from external to MainActivity
    var audioPath : MutableLiveData<String?> = MutableLiveData<String?>()
}
var clientNotification: MutableLiveData<String?> = MutableLiveData<String?>()
object bluetoothStateObject {
    var bluetoothStatus: MutableLiveData<String?> = MutableLiveData<String?>()
}
var microphoneReady : MutableLiveData<Boolean> = MutableLiveData<Boolean>()
var exoPlayer_PlaybackState : MutableLiveData<Int> = MutableLiveData<Int>()
internal enum class BluetoothState {
    CONNECTED, UNSUPPORTED, DISCONNECTED, CONNECTING, ERROR
}