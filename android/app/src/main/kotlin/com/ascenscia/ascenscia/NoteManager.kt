package com.ascenscia.ascenscia



import android.content.*
import android.media.AudioFormat
import android.media.AudioRecord
import android.media.MediaRecorder
import android.os.Environment
import com.konovalov.vad.*
import java.io.*
import java.nio.ByteBuffer
import java.nio.ByteOrder



class NoteManager {
    private val logTag = javaClass.simpleName
    private lateinit var context : Context
    private var recordingThread: AudioRecordToFile? = null

    companion object{
        private const val AudioSource = MediaRecorder.AudioSource.DEFAULT//Student source
        private const val sampleRate = 16000//sampling rate
        private const val Channel = AudioFormat.CHANNEL_IN_MONO//Mono channel
        private const val EncodingType = AudioFormat.ENCODING_PCM_16BIT//data format

        private var PCMPath = Environment.getExternalStorageDirectory().path.toString()+"/raw_initial.pcm"
        var WAVPath = Environment.getExternalStorageDirectory().path.toString()+"/initial.wav"
        //Single example of double check
        val INSTANCE:NoteManager by lazy (mode = LazyThreadSafetyMode.SYNCHRONIZED){
            NoteManager()
        }
    }
    /*============================== LIFE CYCLE MANAGEMENT =============================*/
    fun onCreate(ctx: Context, stream: MicrophoneStream){
        context = ctx;

        bufferSizeInByte = AudioRecord.getMinBufferSize(sampleRate, Channel, EncodingType)
        this.microphoneStream = stream;
        bufferSizeInByte = stream.getBufferSize();
        //Establish connection to the proxy.
       // activateBluetoothSco()
        logger.i(logTag, "[NOTE MANAGER] Created with buffer size $bufferSizeInByte")
        requestStopNote.observeForever { newValue ->
            if(newValue == true && isRecord){
                finishNote(true)
                requestStopNote.value = false
            }
        }
        logger.i(logTag, "[NOTE MANAGER] Stop Note Observer started..")
    }
    fun setMicrophoneStream(stream : MicrophoneStream){
        this.microphoneStream = stream
    }
    private var vad : Vad? = null
    private var bufferSizeInByte:Int = 0//Minimum recording buffer
  // private var audioRecorder:AudioRecord? = null//Recording object
    private var isRecord = false
    private var microphoneStream : MicrophoneStream? = null

    fun start(name: String): Int {
        if (isRecord) return -1

        WAVPath = "$name.wav"
        PCMPath = "$name.pcm"
        val config = VadConfig.newBuilder()
            .setSampleRate(VadConfig.SampleRate.SAMPLE_RATE_16K)
            .setFrameSize(VadConfig.FrameSize.FRAME_SIZE_480)
            .setMode(VAD_AGGRESSION_MAP[VAD_AGGRESSION])
            .setSilenceDurationMillis(500)
            .setVoiceDurationMillis(500)
            .build()
        vad = Vad(config)

        isRecord = true
        recordingThread = AudioRecordToFile()
        recordingThread?.start()
        return 0
    }

    fun stop() {
        //audioRecorder?.stop()
        //audioRecorder?.release()
        logger.i(logTag, "Stopping Audio Record Thread..")
        isRecord = false
        try {
            recordingThread?.interrupt()
            recordingThread = null
        } catch (e: Exception) {
            logger.e(logTag, "Error stopping thread: ${e.message}")
        }
        vad?.stop()
        //audioRecorder = null
    }
    var total: Long = 0
    private fun writeDateTOFile() {
        logger.i(logTag, "Buffer Size: $bufferSizeInByte")
        val audioData = ByteArray(bufferSizeInByte)
        val file = File(WAVPath)
        if (!file.parentFile.exists()) {

            file.parentFile.mkdirs()
        }
        if (file.exists()) {
            file.delete()
        }
        file.createNewFile()
        val out = FileOutputStream(file)
        writeWavFileHeader(out)
        var length = 0
        logger.i(logTag, "Starting Voice Activity Detection..")
        vad!!.start()
        while (isRecord) {
            length = this.microphoneStream!!.read(audioData)//Get audio data
            if (AudioRecord.ERROR_INVALID_OPERATION != length) {
                out.write(audioData, 0, length)//write file
                total += length.toLong()
            }
            val shortArray = ShortArray(audioData.size / 2) { (audioData[it * 2].toUByte().toInt() + (audioData[(it * 2) + 1].toInt() shl 8)).toShort() }
            detectSpeech(shortArray)
            out.flush()
        }
        out.close()
        updateWavHeader(file)
    }
    var counter = 0
    var consecutiveSpeech = 0
    private fun detectSpeech(buffer: ShortArray) {
        vad!!.addContinuousSpeechListener(buffer, object : VadListener {
            override fun onSpeechDetected() {
                //logger.i(logTag, "Speech detected.")
                consecutiveSpeech++
                if(consecutiveSpeech == GAP_LIMIT) {
                    consecutiveSpeech = 0
                    counter = 0
                }
            }

            override fun onNoiseDetected() {
                //logger.i(logTag, "Noise detected...")
                counter++
                if(counter > NOTE_CUTOFF){
                    finishNote(false)
                }

            }
        })
    }
    fun finishNote(override: Boolean){
        logger.i(logTag, "Finishing Note [override: $override]")
        NoteState.recorded.postValue(true)
        counter = 0
        stop()
    }
    //Converting pcm files to WAV files
    private fun copyWaveFile(pcmPath: String, wavPath: String) {

        val fileIn = FileInputStream(pcmPath)
        val fileOut = FileOutputStream(wavPath)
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
    }
    private fun writeWavFileHeader(out: OutputStream) {
        // Convert the multi-byte integers to raw bytes in little endian format as required by the spec
        val bitDepth : Short = 16; val channels : Short = 1
        val littleBytes: ByteArray = ByteBuffer
            .allocate(14)
            .order(ByteOrder.LITTLE_ENDIAN)
            .putShort(1) //channels
            .putInt(sampleRate)
            .putInt(sampleRate * channels * (bitDepth / 8))
            .putShort((channels * (bitDepth / 8)).toShort())
            .putShort(bitDepth) //bit-depth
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
    private fun updateWavHeader(wav: File) {
        val sizes: ByteArray = ByteBuffer
            .allocate(8)
            .order(ByteOrder.LITTLE_ENDIAN)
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
    private inner class AudioRecordToFile : Thread() {
        override fun run() {
            logger.i(logTag, "Audio Record Thread running")
            try {
                if (isInterrupted) return
                writeDateTOFile()
                NoteState.audioPath.postValue(File(WAVPath).absolutePath)
            } catch (e: InterruptedException) {
                logger.i(logTag, "AudioRecordToFile thread interrupted.")
            } finally {
                logger.i(logTag, "AudioRecordToFile thread exiting.")
            }
        }
    }
}