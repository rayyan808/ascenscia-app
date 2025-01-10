package com.ascenscia.ascenscia

import android.annotation.SuppressLint
import android.media.MediaRecorder.AudioSource
import com.microsoft.cognitiveservices.speech.audio.PullAudioInputStreamCallback
import java.util.concurrent.atomic.AtomicBoolean
import android.media.AudioDeviceInfo
import android.media.AudioFormat
import android.media.AudioRecord
import android.media.AudioRecord.Builder
import android.media.AudioRecord.STATE_INITIALIZED
import java.util.concurrent.locks.ReentrantLock
import kotlin.concurrent.withLock

class MicrophoneStream : PullAudioInputStreamCallback() {

    private val sampleRate = 16000
    private val logTag = javaClass.simpleName
    private var recorder: AudioRecord? = null
    private val isRecording = AtomicBoolean(false)
    private val lock = ReentrantLock()

    companion object {
        val instance: MicrophoneStream by lazy(LazyThreadSafetyMode.SYNCHRONIZED) {
            MicrophoneStream()
        }
    }

    override fun read(bytes: ByteArray): Int {
        if (recorder == null) return AudioRecord.ERROR_INVALID_OPERATION

        lock.withLock {
            try {
                if (recorder?.recordingState != AudioRecord.RECORDSTATE_RECORDING) {
                    logger.i(logTag, "Recorder not in recording state")
                    return AudioRecord.ERROR_INVALID_OPERATION
                }

                val bytesRead = recorder!!.read(bytes, 0, bytes.size)
                if (bytesRead < 0) {
                    logger.i(logTag, "Error while reading from recorder: $bytesRead")
                }
                return bytesRead
            } catch (e: Exception) {
                logger.e(logTag, "[MICROPHONE STREAM][ERROR] $e")
                return AudioRecord.ERROR_INVALID_OPERATION
            }
        }
    }

    override fun close() {
        logger.i(logTag, "MICROPHONE STREAM CLOSE() CALLED")

        try {
            isRecording.set(false)
            lock.withLock {
                recorder?.stop()
                recorder?.release()
             //   recorder = null
            }
        } catch (e: IllegalStateException) {
            throw RuntimeException("Illegal State while closing Microphone Stream ==> ${e.localizedMessage} ${e.stackTraceToString()}")
        } catch (e: Throwable) {
            logger.i(logTag, "Error while closing Microphone Stream: ${e.localizedMessage}")
        }
    }

    fun start() {
        if (recorder != null && recorder?.state == AudioRecord.STATE_INITIALIZED && !isRecording.get()) {
            logger.i(logTag, "[MICROPHONE STREAM] Starting audio recording...")
            recorder?.startRecording()
            isRecording.set(true)
        } else {
            logger.i(logTag, "[MICROPHONE STREAM] Unable to start recording.")
            logger.i(logTag, "isRecording: ${isRecording.get()}")
            logger.i(logTag, "recorder state: ${recorder?.state}")

        }
    }

    @SuppressLint("MissingPermission")
    @Synchronized
    fun initMic(audioDevice: AudioDeviceInfo?) {
        logger.i(logTag, "MICROPHONE STREAM CLASS INITIALIZED")
        try {
            lock.withLock {
                if (recorder != null) {
                    if(recorder!!.state == STATE_INITIALIZED){
                        recorder!!.stop()
                        recorder!!.release()
                    }
                    recorder = null
                }

                val af = AudioFormat.Builder()
                    .setSampleRate(sampleRate)
                    .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                    .setChannelMask(AudioFormat.CHANNEL_IN_MONO)
                    .build()

                val recorderBuilder = Builder().setAudioFormat(af)

                if (bluetoothConnected) {
                    logger.i(logTag, "[Microphone Stream] Using Bluetooth settings")
                    recorderBuilder.setAudioSource(AudioSource.VOICE_COMMUNICATION)
                } else {
                    logger.i(logTag, "[Microphone Stream] Using default mic settings")
                    recorderBuilder
                        .setAudioSource(AudioSource.MIC)
                        .setBufferSizeInBytes(getBufferSize())
                }

                recorder = recorderBuilder.build()
                if (audioDevice != null) {
                    logger.i(logTag, "[Microphone Stream] Setting preferred device")
                    recorder?.setPreferredDevice(audioDevice)
                }
            }
        } catch (unsupportedError: UnsupportedOperationException) {
            logger.e(logTag, "Unsupported Operation: ${unsupportedError.message}")
        }
    }

    fun getBufferSize(): Int {
        val minBufferSize = AudioRecord.getMinBufferSize(
            sampleRate,
            AudioFormat.CHANNEL_IN_MONO,
            AudioFormat.ENCODING_PCM_16BIT
        )
        return if (minBufferSize != AudioRecord.ERROR_BAD_VALUE) minBufferSize * 2 else 4096
    }
}
