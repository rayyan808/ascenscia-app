package com.elementa.elementaapp

import android.media.*
import android.media.AudioRecord.*
import android.os.Build
import android.util.Log
import androidx.annotation.RequiresApi
import com.microsoft.cognitiveservices.speech.audio.AudioStreamFormat
import com.microsoft.cognitiveservices.speech.audio.PullAudioInputStreamCallback
import javax.inject.Singleton


//
// Copyright (c) Microsoft. All rights reserved.
// Licensed under the MIT license. See LICENSE.md file in the project root for full license information.
//


/**
 * MicrophoneStream exposes the Android Microphone as an PullAudioInputStreamCallback
 * to be consumed by the Speech SDK.
 * It configures the microphone with 16 kHz sample rate, 16 bit samples, mono (single-channel).
 */
class MicrophoneStream : PullAudioInputStreamCallback {
    var format: AudioStreamFormat
    /*============ COMPANION OBJECT FOR SIGNULARITY =============*/
    companion object {
        private const val SAMPLE_RATE = 16000
        val instance:MicrophoneStream by lazy (mode = LazyThreadSafetyMode.SYNCHRONIZED){
            MicrophoneStream()
        }
    }
    /*================ ANDROID 11+ DEVICE MONITORING ==========================*/
    inner class RecordingCallback : AudioManager.AudioRecordingCallback() {

        @RequiresApi(Build.VERSION_CODES.Q)
        override fun onRecordingConfigChanged(configs: List<AudioRecordingConfiguration>){
            configs.map { config -> {
                logger.i(logTag, "[AudioRecord(callback)] Audio device: ${config.audioDevice.productName}")
                logger.i(logTag, "[AudioRecord(callback)] Service silenced: ${config.isClientSilenced}")
            } }
        }
    }
    /*============ CLASS FUNCTIONS ================*/
    private val logTag = javaClass.simpleName
    private var recorder: AudioRecord? = null
    override fun read(bytes: ByteArray): Int {
        val ret = recorder!!.read(bytes, 0, bytes.size).toLong()
       // logger.i(logTag, "READ return val ${ret.toInt()} ")
        val r = ret.toInt()
        if(r == ERROR_BAD_VALUE || r == ERROR_DEAD_OBJECT || r == ERROR_INVALID_OPERATION){
            logger.i(logTag, "READ RETURNED BAD VALUE ERROR $r")
            //microphoneReady.postValue(false)
        }
        return ret.toInt()
    }
    override fun close() {
        logger.i(logTag, "MICROPHONE STREAM CLOSE() CALLED")
        microphoneReady.postValue(false)
        recorder?.release()
        recorder = null
    }
  //  @RequiresApi(Build.VERSION_CODES.R)
    fun initMic() {
        //Speech SDK support 16 kHz sample rate, 16 bit samples, mono (single-channel) only.
      try {
          val af = AudioFormat.Builder()
              .setSampleRate(SAMPLE_RATE)
              .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
              .setChannelMask(AudioFormat.CHANNEL_IN_MONO)
              .build()
          logger.i(logTag, "Creating the AudioRecord")

          recorder = AudioRecord.Builder()
              .setAudioSource(MediaRecorder.AudioSource.VOICE_COMMUNICATION)
              .setAudioFormat(af)
              //.setPrivacySensitive(true)
              .build()
      } catch (unsupportedError: UnsupportedOperationException){
          logger.e(logTag, "User device does not support an AudioRecorder Builder() \n ERROR: ${unsupportedError.message}")
      }

      if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
          recorder?.registerAudioRecordingCallback({
              logger.i(logTag, "RECORD STATE ${recorder?.recordingState}")
              when (recorder?.recordingState) {
                  RECORDSTATE_RECORDING -> logger.i(logTag, "RECORDER STATE ==> STARTED")
                  RECORDSTATE_STOPPED -> logger.i(logTag, "RECORDER STATE ==> STOPPED ")
              }
              if(recorder?.activeRecordingConfiguration?.isClientSilenced == true) {
                  logger.i(logTag, "AUDIO DEVICE SILENCED")
              }}, RecordingCallback())
      } else {
          logger.i(logTag, "[MICROPHONE STREAM] User has an unsupported OS for recording callbacks.")
      }
      logger.i(logTag, "[MICROPHONE STREAM] Recording audio..")
            recorder?.startRecording()
            microphoneReady.postValue(true)
       // }
    }

    fun getBufferSize(): Int{
        return AudioRecord.getMinBufferSize(SAMPLE_RATE, AudioFormat.CHANNEL_IN_MONO, AudioFormat.ENCODING_PCM_16BIT)
    }
    constructor() {
        format = AudioStreamFormat.getWaveFormatPCM(
            SAMPLE_RATE.toLong(),
            16.toShort(), 1.toShort()
        )
    }
}