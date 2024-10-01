package com.ascenscia.ascenscia

import android.media.*
import android.media.AudioRecord.*
import android.media.MediaRecorder.AudioSource

import androidx.lifecycle.Observer
import com.microsoft.cognitiveservices.speech.audio.PullAudioInputStreamCallback
import java.lang.Error
import java.util.concurrent.atomic.AtomicBoolean


class MicrophoneStream : PullAudioInputStreamCallback() {

    private val sampleRate = 16000
    private val logTag = javaClass.simpleName
    private var recorder: AudioRecord? = null
    private val isRecording = AtomicBoolean(false)
    private var isBluetoothConnected = false

    /*============ COMPANION OBJECT FOR SINGULARITY =============*/
    companion object {
        val instance: MicrophoneStream by lazy(mode = LazyThreadSafetyMode.SYNCHRONIZED) {
            MicrophoneStream()
        }
    }

    /*============ CLASS FUNCTIONS ================*/

    // Synchronized read operation to ensure only one thread accesses the recorder at a time
    @Synchronized
    override fun read(bytes: ByteArray): Int {
        if(recorder == null) return ERROR_INVALID_OPERATION
        try {
            val ret = recorder!!.read(bytes, 0, bytes.size).toLong()
            // logger.i(logTag, "READ return val ${ret.toInt()} ")
            val r = ret.toInt()
            if (r == ERROR_BAD_VALUE || r == ERROR_DEAD_OBJECT || r == ERROR_INVALID_OPERATION) {
                logger.i(logTag, "READ RETURNED BAD VALUE ERROR $r")
                //microphoneReady.postValue(false)
            }
            return r
        } catch (e: Error){
            logger.e(logTag, "[MICROPHONE STREAM][ERROR] $e")
            return ERROR_INVALID_OPERATION
        }
    }

    init {
       bluetoothConnected.observeForever { bluetoothState ->
           isBluetoothConnected = bluetoothState
       }
    }

    override fun close() {
        logger.i(logTag, "MICROPHONE STREAM CLOSE() CALLED")
        if (recorder == null) return

        try {
            isRecording.set(false) // Set recording to false atomically
            recorder?.stop()
            recorder?.release()
            recorder = null
        } catch (e: IllegalStateException) {
            throw RuntimeException("Illegal State while closing Microphone Stream ==> ${e.localizedMessage} ${e.stackTraceToString()}")
        } catch (e: Throwable) {
            logger.i(logTag, "Error while closing Microphone Stream: ${e.localizedMessage}")
        }
    }



    fun start() {
        if (recorder != null && recorder?.state != AudioRecord.STATE_UNINITIALIZED && !isRecording.get()) {
            logger.i(logTag, "[MICROPHONE STREAM] Recording audio..")
            recorder?.startRecording()
            isRecording.set(true) // Set recording to true atomically
        } else {
            logger.i(logTag, "[MICROPHONE STREAM] Attempted to start initialized recorder")
        }
    }

    // Synchronized initialization of the microphone recorder
    @Synchronized
    fun initMic() {
        logger.i(logTag, "MICROPHONE STREAM CLASS CREATED $instance")
        val af: AudioFormat
        val bufferSize: Int
        val audioSource: Int
        if (isBluetoothConnected) {
            // Bluetooth SCO settings (lower sample rate and buffer size)
            val bluetoothSampleRate = 8000  // Can be 16000 depending on your device
            bufferSize = AudioRecord.getMinBufferSize(bluetoothSampleRate, AudioFormat.CHANNEL_IN_MONO, AudioFormat.ENCODING_PCM_16BIT)

            af = AudioFormat.Builder()
                .setSampleRate(bluetoothSampleRate)
                .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                .setChannelMask(AudioFormat.CHANNEL_IN_MONO)
                .build()

            logger.i(logTag, "Using Bluetooth settings: Sample Rate = $bluetoothSampleRate, Buffer Size = $bufferSize")
            audioSource = AudioSource.VOICE_COMMUNICATION

        } else {
            bufferSize = getBufferSize()

            af = AudioFormat.Builder()
                .setSampleRate(sampleRate)
                .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                .setChannelMask(AudioFormat.CHANNEL_IN_MONO)
                .build()
            audioSource = AudioSource.MIC
            logger.i(logTag, "Using regular microphone settings: Sample Rate = $sampleRate, Buffer Size = $bufferSize")

        }
        try {
            if (recorder != null) {
                recorder = null
            }
            logger.i(logTag, "Creating the AudioRecord")

            recorder = AudioRecord.Builder()
                .setAudioSource(audioSource)
                .setAudioFormat(af)
                .setBufferSizeInBytes(bufferSize)
                .build()



        } catch (unsupportedError: UnsupportedOperationException) {
            logger.e(logTag, "Unsupported Operation: ERROR: ${unsupportedError.message}")
        }
    }


    @Synchronized
    fun getBufferSize(): Int {
        return AudioRecord.getMinBufferSize(sampleRate, AudioFormat.CHANNEL_IN_MONO, AudioFormat.ENCODING_PCM_16BIT)
    }
}
