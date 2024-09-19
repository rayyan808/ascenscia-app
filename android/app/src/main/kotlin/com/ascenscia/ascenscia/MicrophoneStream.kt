package com.ascenscia.ascenscia

import android.media.*
import com.microsoft.cognitiveservices.speech.audio.PullAudioInputStreamCallback
import java.util.concurrent.atomic.AtomicBoolean

class MicrophoneStream : PullAudioInputStreamCallback() {

    private val sampleRate = 16000
    private val logTag = javaClass.simpleName
    private var recorder: AudioRecord? = null
    private val isRecording = AtomicBoolean(false)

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
        if (recorder == null) return AudioRecord.ERROR_INVALID_OPERATION
        val ret = recorder!!.read(bytes, 0, bytes.size).toLong()
        val result = ret.toInt()

        if (result == AudioRecord.ERROR_BAD_VALUE || result == AudioRecord.ERROR_DEAD_OBJECT || result == AudioRecord.ERROR_INVALID_OPERATION) {
            logger.i(logTag, "READ RETURNED BAD VALUE ERROR $result")
        }

        return result
    }



    override fun close() {
        logger.i(logTag, "MICROPHONE STREAM CLOSE() CALLED")
        microphoneReady.postValue(false)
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
            microphoneReady.postValue(true)
            isRecording.set(true) // Set recording to true atomically
        } else {
            logger.i(logTag, "[MICROPHONE STREAM] Attempted to start uninitialized recorder")
        }
    }

    // Synchronized initialization of the microphone recorder
    @Synchronized
    fun initMic() {
        logger.i(logTag, "MICROPHONE STREAM CLASS CREATED $instance")
        try {
            if (recorder != null) {
                recorder = null
            }

            val af = AudioFormat.Builder()
                .setSampleRate(sampleRate)
                .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                .setChannelMask(AudioFormat.CHANNEL_IN_MONO)
                .build()

            logger.i(logTag, "Creating the AudioRecord")

            recorder = AudioRecord.Builder()
                .setAudioSource(BLUETOOTH_MIC_PROFILE)
                .setAudioFormat(af)
                .setBufferSizeInBytes(getBufferSize())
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
