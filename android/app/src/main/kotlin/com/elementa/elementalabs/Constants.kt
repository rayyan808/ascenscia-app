package com.elementa.elementalabs

import androidx.lifecycle.MutableLiveData

object noteState {
    //Boolean Triggers for communicating changes from MainActivity to external
    var makingNote : MutableLiveData<Boolean> = MutableLiveData<Boolean>();
    var startRecording = false;
    //LiveData for communicating changes from external to MainActivity
    var audioPath : MutableLiveData<String?> = MutableLiveData<String?>();
}

object lifecycleState {
    var wakewordLifecycleEnded : MutableLiveData<Boolean> = MutableLiveData<Boolean>();
}
object bluetoothStateObject {
    var bluetoothStatus: MutableLiveData<String?> = MutableLiveData<String?>();
}
var exoPlayer_PlaybackState : MutableLiveData<Int> = MutableLiveData<Int>();
internal enum class BluetoothState {
    CONNECTED, UNSUPPORTED, DISCONNECTED, CONNECTING, ERROR
}