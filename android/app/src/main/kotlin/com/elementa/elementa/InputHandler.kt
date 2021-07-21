package com.elementa.elementa


import android.media.AudioFormat;
import android.media.AudioRecord;
import android.media.MediaRecorder
import android.media.MediaRecorder.AudioSource;
import io.spokestack.spokestack.SpeechConfig;
import io.spokestack.spokestack.SpeechContext;
import io.spokestack.spokestack.SpeechInput;

import java.nio.ByteBuffer;

class PreASRMicrophoneInput(config: SpeechConfig) : SpeechInput {
    private var recorder: AudioRecord? = null
    private val sampleRate: Int
    private val bufferSize: Int
    private var recording = false

    /**
     * @return the current `AudioRecord` instance. Used for testing.
     */
    fun getRecorder(): AudioRecord? {
        return recorder
    }

    /**
     * Releases the resources associated with the microphone.
     */
    override fun close() {
        if (recorder != null) {
            recorder!!.release()
            recorder = null
        }
    }

    /**
     * Reads a frame from the microphone if the pipeline is inactive. When the
     * pipeline is activated, the microphone resource is released, and the
     * speech context is flagged as being externally managed. The ASR component
     * is expected to deactivate the pipeline to signal that Spokestack can
     * recapture the microphone.
     *
     * @param context the current speech context
     * @param frame   the frame buffer to fill
     */
    override fun read(context: SpeechContext, frame: ByteBuffer) {
        if (context.isActive) {
            /* If we were recording, stop recording so the active component can have access*/
            stopRecording(context)
        } else {
            if (!recording) {
                startRecording(context)
            }
            //Store the recording into the recorder buffer
            val ghostVariable: Int? = recorder?.read(frame, frame.capacity());
        }
    }
    /* Send the recorded buffer back to Flutter */
    private fun stopRecording(context: SpeechContext) {
        if (recorder != null) {
            context.buffer
            recorder!!.release()
            recorder = null
        }
        recording = false
    }

    private fun startRecording(context: SpeechContext) {
        recorder = AudioRecord(
                MediaRecorder.AudioSource.VOICE_RECOGNITION,
                sampleRate,
                AudioFormat.CHANNEL_IN_MONO,
                AudioFormat.ENCODING_PCM_16BIT,
                bufferSize
        )
        recorder!!.startRecording()
        recording = true
    }

    /**
     * initializes a new microphone instance and opens the audio recorder.
     *
     * @param config speech pipeline configuration
     */
    init {
        sampleRate = config.getInteger("sample-rate")
        bufferSize = AudioRecord.getMinBufferSize(
                sampleRate,
                AudioFormat.CHANNEL_IN_MONO,
                AudioFormat.ENCODING_PCM_16BIT
        )
    }
}