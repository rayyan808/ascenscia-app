package com.elementa.elementalabs

import android.media.MediaRecorder


interface AudioRecorder {
    val contentType: String?
    val state: State?

    fun consumeRecordingAndTruncate(): ByteArray?
    fun consumeRecording(): ByteArray?
    fun start()
    val rmsdb: Float

    fun release()
    val isPausing: Boolean

    enum class State {
        // recorder is ready, but not yet recording
        READY,  // recorder recording
        RECORDING,  // error occurred, reconstruction needed
        ERROR,  // recorder stopped
        STOPPED
    }

    companion object {
        const val DEFAULT_AUDIO_SOURCE = MediaRecorder.AudioSource.VOICE_RECOGNITION
        const val DEFAULT_SAMPLE_RATE = 16000
        const val RESOLUTION_IN_BYTES: Short = 2

        // Number of channels (MONO = 1, STEREO = 2)
        const val CHANNELS: Short = 1
    }
}