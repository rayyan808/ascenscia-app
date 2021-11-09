package com.elementa.elementa

import androidx.lifecycle.MutableLiveData

object noteState {
    //Boolean Triggers for communicating changes from MainActivity to external
    var makingNote : MutableLiveData<Boolean> = MutableLiveData<Boolean>();
    var startRecording = false;
    //LiveData for communicating changes from external to MainActivity
    var audioPath : MutableLiveData<String?> = MutableLiveData<String?>();
}
/*
object bluetoothState {
    var bluetoothConnected: MutableLiveData<Bluetooth>
}*/
var exoPlayer_PlaybackState : MutableLiveData<Int> = MutableLiveData<Int>();
internal enum class BluetoothState {
    AVAILABLE, UNAVAILABLE
}