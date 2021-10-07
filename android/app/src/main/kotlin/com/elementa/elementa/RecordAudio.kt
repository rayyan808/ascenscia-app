package com.elementa.elementa

import android.media.AudioFormat
import android.media.AudioRecord
import android.media.MediaRecorder
import android.util.Log
import java.io.*
import java.nio.ByteBuffer
import java.nio.ByteOrder

class RecordAudio  {
    var os: FileOutputStream? = null
    private val logTag = javaClass.simpleName
    var bufferSize = 0
    var frequency = 44100 //8000;
    val USER_THRESHOLD : Double = -6.0;
    var channelConfiguration = AudioFormat.CHANNEL_IN_MONO
    var audioEncoding = AudioFormat.ENCODING_PCM_16BIT
    var started = false


    public fun recordToWav(wavFile: File) {

        try {
            try {
                Log.i(logTag, "Opening Buffer Stream..")
                os = FileOutputStream(wavFile)
                Log.i(logTag, "Writing WAV Byte Headers..")
                // Write out the wav file header
                writeWavHeader(os, AudioFormat.CHANNEL_IN_MONO, 44100, AudioFormat.ENCODING_PCM_16BIT)
            } catch (e: FileNotFoundException) {
                e.printStackTrace()
            }
            bufferSize = AudioRecord.getMinBufferSize(frequency, channelConfiguration, audioEncoding)
            val audioRecord = AudioRecord(MediaRecorder.AudioSource.MIC, frequency, channelConfiguration, audioEncoding, bufferSize)
            val buffer = ByteArray(bufferSize)

            var lastLevel : Double = 0.0;
            audioRecord.startRecording();
            Log.i(logTag,"Recording your Note..");
            started = true;
            while (started) {
                val bufferReadResult = audioRecord.read(buffer, 0, bufferSize)
                if (AudioRecord.ERROR_INVALID_OPERATION != bufferReadResult) {
                    //check signal
                    //put a threshold
                        ///* *///
                    var sumLevel = 0.0
                    for (i in 0 until bufferReadResult) {
                        sumLevel += buffer[i]
                    }
                    lastLevel = Math.abs(sumLevel / bufferReadResult)
                    if (lastLevel > USER_THRESHOLD) {
                        try {
                            Log.i(logTag, "Current Level: $lastLevel");
                            os!!.write(buffer)
                        } catch (e: IOException) {
                            e.printStackTrace()
                        }
                    } else {
                        Log.i(logTag,"Silence detected @ $lastLevel..");
                        started= false;
                    }
                }
            }
            audioRecord.stop()
            try {
                Log.i(logTag,"Closing Buffer Streams..");
                os!!.close()
            } catch (e: IOException) {
                e.printStackTrace()
            }
            try {
                Log.i(logTag,"Updating WAV Chunk headers..")
                updateWavHeader(wavFile);
            } catch (ex: Throwable){
                Log.i(logTag, "Error during WAV Chunk Update")
            }
        } catch (t: Throwable) {
            t.printStackTrace()
            Log.e("AudioRecord", "Recording Failed")
        } finally {
            Log.i(logTag,"Notifying Audio-Path change to Observer..")
            noteState.audioPath.postValue(wavFile.absolutePath)
            Log.i(logTag,"Notifying Note State change to Observer..")
            noteState.makingNote
        }
    }

    private fun writeWavHeader(out: OutputStream?, channels: Short, sampleRate: Int, bitDepth: Short) {
        // Convert the multi-byte integers to raw bytes in little endian format as required by the spec
        val littleBytes: ByteArray = ByteBuffer
            .allocate(14)
            .order(ByteOrder.LITTLE_ENDIAN)
            .putShort(channels)
            .putInt(sampleRate)
            .putInt(sampleRate * channels * (bitDepth / 8))
            .putShort((channels * (bitDepth / 8)).toShort())
            .putShort(bitDepth)
            .array()

        // Not necessarily the best, but it's very easy to visualize this way
        out!!.write(byteArrayOf( // RIFF header
            'R'.code.toByte(), 'I'.code.toByte(), 'F'.code.toByte(), 'F'.code.toByte(),  // ChunkID
            0, 0, 0, 0,  // ChunkSize (must be updated later)
            'W'.toByte(), 'A'.toByte(), 'V'.toByte(), 'E'.code.toByte(),  // Format
            // fmt subchunk
            'f'.toByte(), 'm'.code.toByte(), 't'.code.toByte(), ' '.code.toByte(),  // Subchunk1ID
            16, 0, 0, 0,  // Subchunk1Size
            1, 0,  // AudioFormat
            littleBytes[0], littleBytes[1],  // NumChannels
            littleBytes[2], littleBytes[3], littleBytes[4], littleBytes[5],  // SampleRate
            littleBytes[6], littleBytes[7], littleBytes[8], littleBytes[9],  // ByteRate
            littleBytes[10], littleBytes[11],  // BlockAlign
            littleBytes[12], littleBytes[13],  // BitsPerSample
            // data subchunk
            'd'.code.toByte(), 'a'.code.toByte(), 't'.code.toByte(), 'a'.code.toByte(),  // Subchunk2ID
            0, 0, 0, 0))
    }
    private fun writeWavHeader(out: OutputStream?, channelMask: Int, sampleRate: Int, encoding: Int) {
        val channels: Short
        channels = when (channelMask) {
            AudioFormat.CHANNEL_IN_MONO -> 1
            AudioFormat.CHANNEL_IN_STEREO -> 2
            else -> throw IllegalArgumentException("Unacceptable channel mask")
        }
        val bitDepth: Short
        bitDepth = when (encoding) {
            AudioFormat.ENCODING_PCM_8BIT -> 8
            AudioFormat.ENCODING_PCM_16BIT -> 16
            AudioFormat.ENCODING_PCM_FLOAT -> 32
            else -> throw IllegalArgumentException("Unacceptable encoding")
        }
        if(out != null) {
            writeWavHeader(out, channels, sampleRate, bitDepth)
            //@TODO: add else throw
        }
    }
    private fun updateWavHeader(wav: File) {
        val sizes: ByteArray = ByteBuffer
            .allocate(8)
            .order(ByteOrder.LITTLE_ENDIAN) // There are probably a bunch of different/better ways to calculate
            // these two given your circumstances. Cast should be safe since if the WAV is
            // > 4 GB we've already made a terrible mistake.
            .putInt((wav.length() - 8).toInt()) // ChunkSize
            .putInt((wav.length() - 44).toInt()) // Subchunk2Size
            .array()
        var accessWave: RandomAccessFile? = null
        try {
            accessWave = RandomAccessFile(wav, "rw")
            // ChunkSize
            accessWave.seek(4)
            accessWave.write(sizes, 0, 4)

            // Subchunk2Size
            accessWave.seek(40)
            accessWave.write(sizes, 4, 4)
        } catch (ex: IOException) {
            // Rethrow but we still close accessWave in our finally
            throw ex
        } finally {
            if (accessWave != null) {
                try {
                    accessWave.close()
                } catch (ex: IOException) {
                    //
                }
            }
        }
    }
}


