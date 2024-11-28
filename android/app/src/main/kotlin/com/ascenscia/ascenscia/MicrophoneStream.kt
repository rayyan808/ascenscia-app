package com.ascenscia.ascenscia

import android.annotation.SuppressLint
import android.media.*
import android.media.AudioRecord.*
import android.media.MediaRecorder.AudioSource
import com.microsoft.cognitiveservices.speech.audio.PullAudioInputStreamCallback
import java.lang.Error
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
        if(recorder == null) return ERROR_INVALID_OPERATION
        try {
            val ret = recorder!!.read(bytes, 0, bytes.size).toLong()
            // logger.i(logTag, "READ return val ${ret.toInt()} ")
            val r = ret.toInt()
            if (r == ERROR_BAD_VALUE || r == ERROR_DEAD_OBJECT || r == ERROR_INVALID_OPERATION) {
                logger.i(logTag, "READ RETURNED BAD VALUE ERROR $r")
            }
            return r
        } catch (e: Error){
            logger.e(logTag, "[MICROPHONE STREAM][ERROR] $e")
            return ERROR_INVALID_OPERATION
        }
    }



    override fun close() {
        logger.i(logTag, "MICROPHONE STREAM CLOSE() CALLED")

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
            logger.i(logTag, "isRecording: ${isRecording.get()}")
            logger.i(logTag, "recorder: ${recorder.toString()}")
            logger.i(logTag, "recorder: ${recorder?.state.toString()}")
        }
    }

    // Synchronized initialization of the microphone recorder
    @SuppressLint("MissingPermission")
    @Synchronized
    fun initMic(audioDevice: AudioDeviceInfo?) {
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
            val recorderBuilder = Builder().setAudioFormat(af)
            if(bluetoothConnected){
                logger.i(logTag, "[Microphone Stream] Setting up Bluetooth Settings..")
                recorderBuilder.setAudioSource(AudioSource.VOICE_COMMUNICATION)
            } else {
                logger.i(logTag, "[Microphone Stream] Setting up Normal MIC Settings..")
                recorderBuilder
                    .setAudioSource(AudioSource.MIC)
                    .setBufferSizeInBytes(getBufferSize())
            }
            recorder = recorderBuilder.build()
            if(audioDevice != null){
                logger.i(logTag, "[Microphone Stream] Setting Preferred Device")
                recorder?.setPreferredDevice(audioDevice)
            }

        } catch (unsupportedError: UnsupportedOperationException) {
            logger.e(logTag, "Unsupported Operation: ERROR: ${unsupportedError.message}")
        }
    }


    @Synchronized
    fun getBufferSize(): Int {
        return getMinBufferSize(sampleRate, AudioFormat.CHANNEL_IN_MONO, AudioFormat.ENCODING_PCM_16BIT)
    }
}
