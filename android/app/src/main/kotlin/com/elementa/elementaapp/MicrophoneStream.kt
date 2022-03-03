package com.elementa.elementaapp

import android.media.*
import android.media.AudioRecord.*
import android.os.Build
import androidx.annotation.RequiresApi
import com.microsoft.cognitiveservices.speech.audio.AudioStreamFormat
import com.microsoft.cognitiveservices.speech.audio.PullAudioInputStreamCallback


//
// Copyright (c) Microsoft. All rights reserved.
// Licensed under the MIT license. See LICENSE.md file in the project root for full license information.
//


/**
 * MicrophoneStream exposes the Android Microphone as an PullAudioInputStreamCallback
 * to be consumed by the Speech SDK.
 * It configures the microphone with 16 kHz sample rate, 16 bit samples, mono (single-channel).
 */
class MicrophoneStream : PullAudioInputStreamCallback() {
    private val SAMPLE_RATE = 16000
    var format: AudioStreamFormat = AudioStreamFormat.getWaveFormatPCM(
        SAMPLE_RATE.toLong(),
        16.toShort(), 1.toShort()
    )
    /*============ COMPANION OBJECT FOR SINGULARITY =============*/
    companion object {

        val instance:MicrophoneStream by lazy (mode = LazyThreadSafetyMode.SYNCHRONIZED){
            MicrophoneStream()
       }
    }
    /*================ DEVICE MONITORING ==========================*/
    inner class RecordingCallback : AudioManager.AudioRecordingCallback() {
        override fun onRecordingConfigChanged(configs: List<AudioRecordingConfiguration>){
            configs.map { config -> {
                logger.i(logTag, "[AudioRecord(callback)] Audio device: ${config.audioDevice.productName}")
                logger.i(logTag, "[AudioRecord(callback)] Service silenced: ${config.isClientSilenced}")
            } }
        }
    }
    inner class RoutingCallback : AudioRouting.OnRoutingChangedListener {
        override fun onRoutingChanged(router: AudioRouting?) {
            logger.i(logTag, "[AudioRouting(callback)] Routing: ${router?.routedDevice}")
        }
    }
    /*============ CLASS FUNCTIONS ================*/
    private val logTag = javaClass.simpleName
    private var recorder: AudioRecord? = null
    override fun read(bytes: ByteArray): Int {
        if(recorder == null) return AudioRecord.ERROR_INVALID_OPERATION
        val ret = recorder!!.read(bytes, 0, bytes.size).toLong()
       // logger.i(logTag, "READ return val ${ret.toInt()} ")
        val r = ret.toInt()
        if(r == ERROR_BAD_VALUE || r == ERROR_DEAD_OBJECT || r == ERROR_INVALID_OPERATION){
            logger.i(logTag, "READ RETURNED BAD VALUE ERROR $r")
            //microphoneReady.postValue(false)
        }
        return r
    }
    override fun close() {
        logger.i(logTag, "MICROPHONE STREAM CLOSE() CALLED")
        microphoneReady.postValue(false)
        if(recorder == null) return
        try {
           // recorder?.unregisterAudioRecordingCallback(RecordingCallback());
            recorder?.stop()
            recorder?.release()
            recorder = null
        }catch (e: IllegalStateException){
            throw RuntimeException("Illegal State while closing Microphone Stream ==> ${e.localizedMessage} ${e.stackTraceToString()}")
        } catch (e: Throwable){
            logger.i(logTag, "Generic Error thrown during Microphone Stream closed ${e.localizedMessage}")
        }
    }
    fun determineReboot() {
        if(!isRecorderValid()){
            close()
            start()
        }
    }
    fun start(){
        if(recorder != null && recorder?.state != STATE_UNINITIALIZED){
            logger.i(logTag, "[MICROPHONE STREAM] Recording audio..")
            recorder?.startRecording()
            microphoneReady.postValue(true)
        } else {
            logger.i(logTag, "[MICROPHONE STREAM] Attempted to start uninitialized recorder")
            //initMic()
        }
    }
    fun isRecorderValid() : Boolean{
        if(recorder == null || recorder?.state == STATE_UNINITIALIZED){
            return false
        }
        logger.i(logTag, "[Microphone Stream] isRecorderValid buffer checjk:  ${recorder?.bufferSizeInFrames}")
        return true
    }
  //  @RequiresApi(Build.VERSION_CODES.R)
    fun initMic() {
      logger.i(logTag, "MICROPHONE STREAM CLASS CREATED ${instance
      }")
        //Speech SDK support 16 kHz sample rate, 16 bit samples, mono (single-channel) only.
      try {
          if(recorder != null){ recorder = null }
          val af = AudioFormat.Builder()
              .setSampleRate(SAMPLE_RATE)
              .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
              .setChannelMask(AudioFormat.CHANNEL_IN_MONO)
              .build()
          logger.i(logTag, "Creating the AudioRecord")

          recorder = Builder()
              .setAudioSource(BLUETOOTH_MIC_PROFILE)
              .setAudioFormat(af)
              //.setPrivacySensitive(true)
              .build()
      } catch (unsupportedError: UnsupportedOperationException){
          logger.e(logTag, "Unsupported Operation: \n ERROR: ${unsupportedError.message}")
      }
      recorder?.registerAudioRecordingCallback({
          var recordingState = "RECORDING AUDIO";
          if(recorder?.recordingState == 1) { recordingState = "STOPPED"; }
          logger.i(logTag, "RECORD STATE $recordingState")
          when (recorder?.recordingState) {
              RECORDSTATE_RECORDING -> logger.i(logTag, "RECORDER ${recorder?.activeRecordingConfiguration?.audioDevice} STATE ==> STARTED")
              RECORDSTATE_STOPPED -> logger.i(logTag, "RECORDER  ${recorder?.activeRecordingConfiguration?.audioDevice}   STATE ==> STOPPED ")
          }
          val routedDevice : AudioDeviceInfo? = recorder?.routedDevice;
          logger.i(logTag, "[MICROPHONE STREAM(callback)] ${routedDevice?.productName}")
          if(routedDevice == null){
              logger.i(logTag, "[MICROPHONE STREAM] Routed Device is null, AudioRecord is off. TODO: Re-Trigger lifecycle..")
              //@todo: rE-TRIGGER LIFECYCYLE
          } else {
              logger.i(logTag, "CURRENT ROUTED DEVICE: ${routedDevice.productName}");
          }
          if(recorder?.activeRecordingConfiguration?.isClientSilenced == true) {
              logger.i(logTag, "[${recorder.toString()}] AUDIO DEVICE SILENCED")
          }}, RecordingCallback())

  }

    fun getBufferSize(): Int{
        return AudioRecord.getMinBufferSize(SAMPLE_RATE, AudioFormat.CHANNEL_IN_MONO, AudioFormat.ENCODING_PCM_16BIT)
    }
}