package com.elementa.elementa


import android.media.AudioFormat
import android.media.AudioRecord
import android.media.MediaRecorder
import android.os.Environment
import android.util.Log
import com.konovalov.vad.*;
import java.io.*
import java.nio.ByteBuffer
import java.nio.ByteOrder

/**
 *@author :
 *@date : 2020/1/17
 *@description :Audio only class
 */
class RecordAudio(){
    //1. Set recording related parameters, audio acquisition source, sampling rate, channel and data format
    //2. Calculate the minimum recording buffer size
    //3. Create audioRecord object
    //4. Start recording
    //5. Create files to save PCM files
    //6. Close recording and release related resources after recording
    //7. Convert pcm file to WAV file

    companion object{
        private const val TAG:String = "RecordAudio"
        private const val AudioSource = MediaRecorder.AudioSource.MIC//Student source
        private const val sampleRate = 16000//sampling rate
        private const val Channel = AudioFormat.CHANNEL_IN_MONO//Mono channel
        private const val EncodingType = AudioFormat.ENCODING_PCM_16BIT//data format

        private var PCMPath = Environment.getExternalStorageDirectory().path.toString()+"/raw_initial.pcm"
        public var WAVPath = Environment.getExternalStorageDirectory().path.toString()+"/initial.wav"
        //Single example of double check
        val instance:RecordAudio by lazy (mode = LazyThreadSafetyMode.SYNCHRONIZED){
            RecordAudio()
        }
    }
    private var vad : Vad? = null;
    private var bufferSizeInByte:Int = 0//Minimum recording buffer
    private var audioRecorder:AudioRecord? = null//Recording object
    private var isRecord = false
    private fun initRecorder() {//Initializing the audioRecord object

        bufferSizeInByte = AudioRecord.getMinBufferSize(sampleRate, Channel, EncodingType)

        audioRecorder = AudioRecord(AudioSource, sampleRate, Channel,
            EncodingType, bufferSizeInByte)
    }

    fun start(name : String):Int {
        WAVPath = "$name.wav"
        PCMPath = "$name.pcm"
        val config = VadConfig.newBuilder()
            .setSampleRate(VadConfig.SampleRate.SAMPLE_RATE_16K)
            .setFrameSize(VadConfig.FrameSize.FRAME_SIZE_480)
            .setMode(VadConfig.Mode.VERY_AGGRESSIVE)
            .setSilenceDurationMillis(500)
            .setVoiceDurationMillis(500)
            .build()
        vad = Vad(config)
        if (isRecord) {
            return -1
        } else{

            audioRecorder?: initRecorder()
            audioRecorder?.startRecording()
            isRecord = true

            AudioRecordToFile().start()
            return 0
        }
    }

    fun stop() {

        audioRecorder?.stop()
        audioRecorder?.release()
        vad!!.stop();
        isRecord = false
        audioRecorder = null
    }

    private fun writeDateTOFile() {
        Log.i(this.javaClass.canonicalName, "Buffer Size: $bufferSizeInByte")
        var audioData = ByteArray(bufferSizeInByte)
        val file = File(PCMPath)
        if (!file.parentFile.exists()) {

            file.parentFile.mkdirs()
        }
        if (file.exists()) {
            file.delete()
        }
        file.createNewFile()
        val out = FileOutputStream(file)
        var length = 0
        Log.i(this.javaClass.canonicalName, "Starting Voice Activity Detection..")
        vad!!.start();
        while (isRecord && audioRecorder!=null) {
            length = audioRecorder!!.read(audioData, 0, bufferSizeInByte)//Get audio data
            if (AudioRecord.ERROR_INVALID_OPERATION != length) {
                out.write(audioData, 0, length)//write file
            }
            val shortArray = ShortArray(audioData.size / 2) { (audioData[it * 2].toUByte().toInt() + (audioData[(it * 2) + 1].toInt() shl 8)).toShort() }
            detectSpeech(shortArray);
            out.flush()
        }
        out.close()
        //vad!!.stop();
    }
    var counter = 0;
    private fun detectSpeech(buffer: ShortArray) {
        vad!!.addContinuousSpeechListener(buffer, object : VadListener {
            override fun onSpeechDetected() {
                Log.i(this.javaClass.canonicalName, "Speech detected.")
            }

            override fun onNoiseDetected() {
                Log.i(this.javaClass.canonicalName, "Noise detected...")
                counter++;
                if(counter > 100){
                    Log.i(this.javaClass.canonicalName, "Noise x100 reached. Ending..");
                    counter = 0;
                    stop();

                }

            }
        })
    }
    //Converting pcm files to WAV files
    private fun copyWaveFile(pcmPath: String, wavPath: String) {

        var fileIn = FileInputStream(pcmPath)
        var fileOut = FileOutputStream(wavPath)
        val data = ByteArray(bufferSizeInByte)
        val totalAudioLen = fileIn.channel.size()
        val totalDataLen = totalAudioLen + 36
        writeWavFileHeader(fileOut)
        var count = fileIn.read(data, 0, bufferSizeInByte)
        while (count != -1) {
            fileOut.write(data, 0, count)
            fileOut.flush()
            count = fileIn.read(data, 0, bufferSizeInByte)
        }
        fileIn.close()
        fileOut.close()
        noteState.audioPath.postValue(File(WAVPath).absolutePath)
    }
    fun writeWavFileHeader(out: OutputStream) {
        // Convert the multi-byte integers to raw bytes in little endian format as required by the spec
        val bitDepth = 16; val channels = 1;
        val littleBytes: ByteArray = ByteBuffer
            .allocate(14)
            .order(ByteOrder.LITTLE_ENDIAN)
            .putShort(1) //channels
            .putInt(sampleRate)
            .putInt(sampleRate * channels * (bitDepth / 8))
            .putShort((channels * (bitDepth / 8)).toShort())
            .putShort(16) //bit-depth
            .array()

        // Not necessarily the best, but it's very easy to visualize this way
        out.write(byteArrayOf( // RIFF header
            'R'.toByte(), 'I'.toByte(), 'F'.toByte(), 'F'.toByte(),  // ChunkID
            0, 0, 0, 0,  // ChunkSize (must be updated later)
            'W'.toByte(), 'A'.toByte(), 'V'.toByte(), 'E'.toByte(),  // Format
            // fmt subchunk
            'f'.toByte(), 'm'.toByte(), 't'.toByte(), ' '.toByte(),  // Subchunk1ID
            16, 0, 0, 0,  // Subchunk1Size
            1, 0,  // AudioFormat
            littleBytes[0], littleBytes[1],  // NumChannels
            littleBytes[2], littleBytes[3], littleBytes[4], littleBytes[5],  // SampleRate
            littleBytes[6], littleBytes[7], littleBytes[8], littleBytes[9],  // ByteRate
            littleBytes[10], littleBytes[11],  // BlockAlign
            littleBytes[12], littleBytes[13],  // BitsPerSample
            // data subchunk
            'd'.toByte(), 'a'.toByte(), 't'.toByte(), 'a'.toByte(),  // Subchunk2ID
            0, 0, 0, 0))
    }
    private inner class AudioRecordToFile : Thread() {

        override fun run() {
            super.run()

            writeDateTOFile()
            copyWaveFile(PCMPath, WAVPath)
        }
    }
}