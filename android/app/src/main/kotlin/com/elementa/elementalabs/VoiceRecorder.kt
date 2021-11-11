package com.elementa.elementalabs

import android.media.AudioFormat
import android.media.AudioRecord
import android.media.MediaRecorder
import android.os.Process
import android.util.Log
import com.konovalov.vad.Vad
import com.konovalov.vad.VadConfig
import com.konovalov.vad.VadListener
import java.io.BufferedOutputStream
import java.io.File
import java.io.FileInputStream
import java.io.FileOutputStream
import java.lang.Exception
import java.lang.IllegalArgumentException


class VoiceRecorder(private val callback: Listener, config: VadConfig?) {
    private val vad: Vad?
    private var audioRecord: AudioRecord? = null
    private var thread: Thread? = null
    private var isListening = false
    private var currentFile : File? = null
    private var wavPath = "initial.wav";
    private var targetWavFile : File? = null
    private val logTag = this.javaClass.canonicalName;
    var outputStream : BufferedOutputStream? = null
    fun updateConfig(config: VadConfig?) {
        vad!!.config = config
    }

    fun start( path: String) {
        Log.i(logTag, "Recording to..: ${targetWavFile!!.absolutePath}")
        currentFile = File("$path.pcm");
        targetWavFile = File("$path.wav");
        stop()
        audioRecord = createAudioRecord()
        if (audioRecord != null) {
            isListening = true
            audioRecord!!.startRecording()
            thread = Thread(ProcessVoice())
            thread!!.start()
            vad!!.start()
        } else {
            Log.w(TAG, "Failed start Voice Recorder!")
        }
    }

    fun stop() {
        Log.i(logTag, "Stopping Audio Record..")
        isListening = false
        outputStream?.close();
        if (thread != null) {
            thread!!.interrupt()
            thread = null
        }
        if (audioRecord != null) {
            try {
                audioRecord!!.release()
            } catch (e: Exception) {
                Log.e(TAG, "Error stop AudioRecord ", e)
            }
            audioRecord = null
        }
        vad?.stop()
        WavHandler().copyWaveFile(currentFile!!.absolutePath, targetWavFile!!.absolutePath)
    }
    public var minBufSize = 0;
    private fun createAudioRecord(): AudioRecord? {
        try {
             minBufSize = AudioRecord.getMinBufferSize(
                vad!!.config.sampleRate.value,
                PCM_CHANNEL,
                PCM_ENCODING_BIT
            )
            if (minBufSize == AudioRecord.ERROR_BAD_VALUE) {
                return null
            }
            val audioRecord = AudioRecord(
                MediaRecorder.AudioSource.MIC,
                vad.config.sampleRate.value,
                PCM_CHANNEL,
                PCM_ENCODING_BIT,
                minBufSize
            )
            if (audioRecord.state == AudioRecord.STATE_INITIALIZED) {
                return audioRecord
            } else {
                audioRecord.release()
            }
        } catch (e: IllegalArgumentException) {
            Log.e(TAG, "Error can't create AudioRecord ", e)
        }
        return null
    }

    private val numberOfChannels: Int
        private get() {
            when (PCM_CHANNEL) {
                AudioFormat.CHANNEL_IN_MONO -> return 1
                AudioFormat.CHANNEL_IN_STEREO -> return 2
            }
            return 1
        }

    private inner class ProcessVoice : Runnable {
        override fun run() {
            Process.setThreadPriority(Process.THREAD_PRIORITY_AUDIO)
             outputStream = BufferedOutputStream(FileOutputStream(currentFile))
            while (!Thread.interrupted() && isListening && audioRecord != null) {
                val buffer = ShortArray(vad!!.config.frameSize.value * numberOfChannels * 2)
                val buffer2 : ByteArray? = null;
                audioRecord!!.read(buffer, 0, buffer.size)
                audioRecord!!.read(buffer2!!, 0, vad!!.config.frameSize.value * numberOfChannels * 2)
                detectSpeech(buffer)
                outputStream!!.write(buffer2)
            }
        }

        private fun detectSpeech(buffer: ShortArray) {
            vad!!.addContinuousSpeechListener(buffer, object : VadListener {
                override fun onSpeechDetected() {
                    callback.onSpeechDetected()
                }

                override fun onNoiseDetected() {
                    callback.onNoiseDetected()
                }
            })
        }
    }

    interface Listener {
        fun onSpeechDetected()
        fun onNoiseDetected()
    }

    companion object {
        private const val PCM_CHANNEL = AudioFormat.CHANNEL_IN_MONO
        private const val PCM_ENCODING_BIT = AudioFormat.ENCODING_PCM_16BIT
        private val TAG = VoiceRecorder::class.java.simpleName
    }

    init {
        vad = Vad(config)
    }
    inner class WavHandler {
        fun copyWaveFile(pcmPath: String, wavPath: String) {

            var fileIn = FileInputStream(pcmPath)
            var fileOut = FileOutputStream(wavPath)
            val data = ByteArray(minBufSize)
            val totalAudioLen = fileIn.channel.size()
            val totalDataLen = totalAudioLen + 36
            writeWaveFileHeader(fileOut, totalAudioLen, totalDataLen)
            var count = fileIn.read(data, 0, minBufSize)
            while (count != -1) {
                fileOut.write(data, 0, count)
                fileOut.flush()
                count = fileIn.read(data, 0, minBufSize)
            }
            fileIn.close()
            fileOut.close()
        }

        //Add file header in WAV format
        private fun writeWaveFileHeader(out:FileOutputStream , totalAudioLen:Long,
                                        totalDataLen:Long){

            val channels = 1
            val byteRate = 16 * 16000 * channels / 8
            val header = ByteArray(44)
            header[0] = 'R'.code.toByte()
            header[1] = 'I'.code.toByte()
            header[2] = 'F'.code.toByte()
            header[3] = 'F'.code.toByte()
            header[4] = (totalDataLen and 0xff).toByte()
            header[5] = (totalDataLen shr 8 and 0xff).toByte()
            header[6] = (totalDataLen shr 16 and 0xff).toByte()
            header[7] = (totalDataLen shr 24 and 0xff).toByte()
            header[8] = 'W'.code.toByte()
            header[9] = 'A'.code.toByte()
            header[10] = 'V'.code.toByte()
            header[11] = 'E'.code.toByte()
            header[12] = 'f'.code.toByte() // 'fmt ' chunk
            header[13] = 'm'.code.toByte()
            header[14] = 't'.code.toByte()
            header[15] = ' '.code.toByte()
            header[16] = 16 // 4 bytes: size of 'fmt ' chunk
            header[17] = 0
            header[18] = 0
            header[19] = 0
            header[20] = 1 // format = 1
            header[21] = 0
            header[22] = channels.toByte()
            header[23] = 0
            header[24] = (16000 and 0xff).toByte()
            header[25] = (16000 shr 8 and 0xff).toByte()
            header[26] = (16000 shr 16 and 0xff).toByte()
            header[27] = (16000 shr 24 and 0xff).toByte()
            header[28] = (byteRate and 0xff).toByte()
            header[29] = (byteRate shr 8 and 0xff).toByte()
            header[30] = (byteRate shr 16 and 0xff).toByte()
            header[31] = (byteRate shr 24 and 0xff).toByte()
            header[32] = (2 * 16 / 8).toByte() // block align
            header[33] = 0
            header[34] = 16 // bits per sample
            header[35] = 0
            header[36] = 'd'.code.toByte()
            header[37] = 'a'.code.toByte()
            header[38] = 't'.code.toByte()
            header[39] = 'a'.code.toByte()
            header[40] = (totalAudioLen and 0xff).toByte()
            header[41] = (totalAudioLen shr 8 and 0xff).toByte()
            header[42] = (totalAudioLen shr 16 and 0xff).toByte()
            header[43] = (totalAudioLen shr 24 and 0xff).toByte()
            out.write(header, 0, 44)
        }

    }
}