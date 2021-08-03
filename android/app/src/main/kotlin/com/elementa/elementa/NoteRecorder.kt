package com.elementa.elementa
import android.media.AudioFormat
import android.media.AudioRecord
import android.media.MediaRecorder
import android.os.Environment
import android.text.format.Time
import android.util.Log
import java.io.BufferedOutputStream
import java.io.DataInputStream
import java.io.DataOutputStream
import java.io.File
import java.io.FileInputStream
import java.io.FileOutputStream
import java.io.IOException
import java.nio.ByteBuffer
import java.nio.ByteOrder

class RecordWavMaster {
    private var mRecorder: AudioRecord? = null
    private var targetAudioPath: File? = null
    private var inputBuffer: ShortArray
    private var audioFilePath: String? = null
    private var mIsRecording = false
    private val RECORD_WAV_PATH: String = Environment.getExternalStorageDirectory() + File.separator.toString() + "ELEMENTA"

    /* Start AudioRecording */
    fun recordWavStart() {
        mIsRecording = true
        mRecorder.startRecording()
        targetAudioPath = getFile("raw")
        startBufferedWrite(targetAudioPath)
    }

    /* Stop AudioRecording */
    fun recordWavStop(): String? {
        try {
            mIsRecording = false
            mRecorder.stop()
            val waveFile: File = getFile("wav")
            rawToWave(targetAudioPath, waveFile)
            Log.e("path_audioFilePath", audioFilePath)
            return audioFilePath
        } catch (e: Exception) {
            Log.e("Error saving file : ", e.getMessage())
        }
        return null
    }

    /* Release device MIC */
    fun releaseRecord() {
        //mRecorder.release()
        //@TODO: Something
    }

    /* Initializing AudioRecording MIC */
    private fun initRecorder() {
        SAMPLE_RATE = validSampleRates
        val bufferSize: Int = AudioRecord.getMinBufferSize(SAMPLE_RATE, AudioFormat.CHANNEL_IN_MONO,
                AudioFormat.ENCODING_PCM_16BIT)
        inputBuffer = ShortArray(bufferSize)
        File(RECORD_WAV_PATH).mkdir()
    }

    /* Writing RAW file */
    private fun startBufferedWrite(file: File?) {
        Thread(object : Runnable() {
            @Override
            fun run() {
                var output: DataOutputStream? = null
                try {
                    output = DataOutputStream(BufferedOutputStream(FileOutputStream(file)))
                    while (mIsRecording) {
                        var sum = 0.0
                        val readSize: Int = mRecorder.read(inputBuffer, 0, inputBuffer.size)
                        for (i in 0 until readSize) {
                            output.writeShort(inputBuffer[i])
                            sum += (inputBuffer[i] * inputBuffer[i]).toDouble()
                        }
                        if (readSize > 0) {
                            val amplitude = sum / readSize
                        }
                    }
                } catch (e: IOException) {
                    Log.e("Error writing file : ", e.getMessage())
                } finally {
                    if (output != null) {
                        try {
                            output.flush()
                        } catch (e: IOException) {
                            Log.e("Error writing file : ", e.getMessage())
                        } finally {
                            try {
                                output.close()
                            } catch (e: IOException) {
                                Log.e("Error writing file : ", e.getMessage())
                            }
                        }
                    }
                }
            }
        }).start()
    }

    /* Converting RAW format To WAV Format*/
    @Throws(IOException::class)
    private fun rawToWave(rawFile: File?, waveFile: File) {
        val rawData = ByteArray(rawFile.length() as Int)
        var input: DataInputStream? = null
        try {
            input = DataInputStream(FileInputStream(rawFile))
            input.read(rawData)
        } finally {
            if (input != null) {
                input.close()
            }
        }
        var output: DataOutputStream? = null
        try {
            output = DataOutputStream(FileOutputStream(waveFile))
            // WAVE header
            writeString(output, "RIFF") // chunk id
            writeInt(output, 36 + rawData.size) // chunk size
            writeString(output, "WAVE") // format
            writeString(output, "fmt ") // subchunk 1 id
            writeInt(output, 16) // subchunk 1 size
            writeShort(output, 1.toShort()) // audio format (1 = PCM)
            writeShort(output, 1.toShort()) // number of channels
            writeInt(output, SAMPLE_RATE) // sample rate
            writeInt(output, SAMPLE_RATE * 2) // byte rate
            writeShort(output, 2.toShort()) // block align
            writeShort(output, 16.toShort()) // bits per sample
            writeString(output, "data") // subchunk 2 id
            writeInt(output, rawData.size) // subchunk 2 size
            // Audio data (conversion big endian -> little endian)
            val shorts = ShortArray(rawData.size / 2)
            ByteBuffer.wrap(rawData).order(ByteOrder.LITTLE_ENDIAN).asShortBuffer().get(shorts)
            val bytes: ByteBuffer = ByteBuffer.allocate(shorts.size * 2)
            for (s in shorts) {
                bytes.putShort(s)
            }
            output.write(bytes.array())
        } finally {
            if (output != null) {
                output.close()
                rawFile.delete()
            }
        }
    }

    /* Get file name */
    private fun getFile(suffix: String): File {
        val time = Time()
        time.setToNow()
        audioFilePath = time.format("%Y%m%d%H%M%S")
        return File(RECORD_WAV_PATH, time.format("%Y%m%d%H%M%S").toString() + "." + suffix)
    }

    @Throws(IOException::class)
    private fun writeInt(output: DataOutputStream?, value: Int) {
        output.write(value shr 0)
        output.write(value shr 8)
        output.write(value shr 16)
        output.write(value shr 24)
    }

    @Throws(IOException::class)
    private fun writeShort(output: DataOutputStream?, value: Short) {
        output.write(value shr 0)
        output.write(value shr 8)
    }

    @Throws(IOException::class)
    private fun writeString(output: DataOutputStream?, value: String) {
        for (i in 0 until value.length()) {
            output.write(value.charAt(i))
        }
    }

    fun getFileName(time_suffix: String): String {
        return "$RECORD_WAV_PATH$time_suffix.wav"
    }

    val recordingState: Boolean
        get() = if (mRecorder.getRecordingState() === AudioRecord.RECORDSTATE_STOPPED) {
            false
        } else true

    companion object {
        private val samplingRates = intArrayOf(16000, 11025, 11000, 8000, 6000)
        var SAMPLE_RATE = 16000

        /* Get Supported Sample Rate */
        val validSampleRates: Int
            get() {
                for (rate in samplingRates) {
                    val bufferSize: Int = AudioRecord.getMinBufferSize(rate, AudioFormat.CHANNEL_CONFIGURATION_DEFAULT, AudioFormat.ENCODING_PCM_16BIT)
                    if (bufferSize > 0) {
                        return rate
                    }
                }
                return SAMPLE_RATE
            }
    }

    /* Initializing AudioRecording MIC */
    init {
        initRecorder()
    }
}