package com.elementa.elementa


import android.media.AudioFormat
import android.media.AudioRecord
import android.media.MediaRecorder
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.media.AudioManager;
import android.os.Environment
import android.util.Log
import com.konovalov.vad.*;
import java.io.*
import java.nio.ByteBuffer
import java.nio.ByteOrder

/**
 *@author :
 *@date :
 *@description :
 */
class RecordAudio(){
    //1. Set recording related parameters, audio acquisition source, sampling rate, channel and data format
    //2. Calculate the minimum recording buffer size
    //3. Create audioRecord object
    //4. Start recording
    //5. Create files to save PCM files
    //6. Close recording and release related resources after recording
    //7. Convert pcm file to WAV file
    private val logTag = javaClass.simpleName
    companion object{
        private const val TAG:String = "RecordAudio"
        private const val AudioSource = MediaRecorder.AudioSource.DEFAULT//Student source
        private const val sampleRate = 48000//sampling rate
        private const val Channel = AudioFormat.CHANNEL_IN_MONO//Mono channel
        private const val EncodingType = AudioFormat.ENCODING_PCM_16BIT//data format

        private var PCMPath = Environment.getExternalStorageDirectory().path.toString()+"/raw_initial.pcm"
        public var WAVPath = Environment.getExternalStorageDirectory().path.toString()+"/initial.wav"
        //Single example of double check
        val instance:RecordAudio by lazy (mode = LazyThreadSafetyMode.SYNCHRONIZED){
            RecordAudio()
        }
    }
    /*============================== BLUETOOTH OBJECT ===================================*/
    private val bluetoothStateReceiver: BroadcastReceiver = object : BroadcastReceiver() {
        private var bluetoothState = BluetoothState.UNAVAILABLE
        override fun onReceive(context: Context, intent: Intent) {
            val state = intent.getIntExtra(AudioManager.EXTRA_SCO_AUDIO_STATE, -1)
            when (state) {
                AudioManager.SCO_AUDIO_STATE_CONNECTED -> {
                    Log.i(logTag, "Bluetooth HFP Headset is connected")
                    handleBluetoothStateChange(BluetoothState.AVAILABLE)
                }
                AudioManager.SCO_AUDIO_STATE_CONNECTING -> {
                    Log.i(logTag, "Bluetooth HFP Headset is connecting")
                    handleBluetoothStateChange(BluetoothState.UNAVAILABLE)
                }
                AudioManager.SCO_AUDIO_STATE_DISCONNECTED -> {
                    Log.i(logTag, "Bluetooth HFP Headset is disconnected")
                    handleBluetoothStateChange(BluetoothState.UNAVAILABLE)
                }
                AudioManager.SCO_AUDIO_STATE_ERROR -> {
                    Log.i(logTag, "Bluetooth HFP Headset is in error state")
                    handleBluetoothStateChange(BluetoothState.UNAVAILABLE)
                }
            }
        }

        private fun handleBluetoothStateChange(state: BluetoothState) {
            if (bluetoothState == state) {
                return
            }
            bluetoothState = state
            bluetoothStateChanged(state)
        }
    }
    /*=========================================== BLUETOOTH MANAGEMENT ===========================================*/
    public fun onResume(ctx: Context) {
        ctx.registerReceiver(bluetoothStateReceiver, IntentFilter(
                AudioManager.ACTION_SCO_AUDIO_STATE_UPDATED))
    }
    public fun onPause(ctx: Context) {
        ctx.unregisterReceiver(bluetoothStateReceiver)
    }
    public fun activateBluetoothSco(): Boolean {
        if (!audioManager!!.isBluetoothScoAvailableOffCall) {
            Log.e(logTag, "SCO not available, recording isn't possible via BT")
            return false
        }
        if (!audioManager!!.isBluetoothScoOn) {
            Log.i(logTag, "SCO not available, recording isn't possible via BT")
            audioManager!!.startBluetoothSco()
            return true
        }
        return false
    }

    private fun bluetoothStateChanged(state: BluetoothState) {
        Log.i(logTag, "Bluetooth state changed to:$state")
        if (BluetoothState.UNAVAILABLE == state && isRecord) {
            throw Error("Recording ended abruptly: Bluetooth State changed during recording.")
            stop()
        }
    }
    private var vad : Vad? = null;
    private var bufferSizeInByte:Int = 0//Minimum recording buffer
    private var audioRecorder:AudioRecord? = null//Recording object
    private val audioManager: AudioManager? = null //Microphone manager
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
            .setSampleRate(VadConfig.SampleRate.SAMPLE_RATE_48K)
            .setFrameSize(VadConfig.FrameSize.FRAME_SIZE_480)
            .setMode(VadConfig.Mode.VERY_AGGRESSIVE)
            .setSilenceDurationMillis(500)
            .setVoiceDurationMillis(500)
            .build()
        vad = Vad(config)
        if(isRecord) {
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
    var total: Long = 0
    private fun writeDateTOFile() {
        Log.i(this.javaClass.canonicalName, "Buffer Size: $bufferSizeInByte")
        var audioData = ByteArray(bufferSizeInByte)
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
        Log.i(this.javaClass.canonicalName, "Starting Voice Activity Detection..")
        vad!!.start();
        while (isRecord && audioRecorder!=null) {
            length = audioRecorder!!.read(audioData, 0, bufferSizeInByte)//Get audio data
            if (AudioRecord.ERROR_INVALID_OPERATION != length) {
                out.write(audioData, 0, length)//write file
                total += length.toLong()
            }
            val shortArray = ShortArray(audioData.size / 2) { (audioData[it * 2].toUByte().toInt() + (audioData[(it * 2) + 1].toInt() shl 8)).toShort() }
            detectSpeech(shortArray);
            out.flush()
        }
        out.close()
        updateWavHeader(file)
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
                if(counter > 40){
                    Log.i(this.javaClass.canonicalName, "Noise x40 reached. Ending..");
                    // @TODO Add speak text that indicates that the note is processing.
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
    }
    fun writeWavFileHeader(out: OutputStream) {
        // Convert the multi-byte integers to raw bytes in little endian format as required by the spec
        val bitDepth : Short = 16; val channels : Short = 1;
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
    fun updateWavHeader(wav: File) {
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
    private inner class AudioRecordToFile : Thread() {

        override fun run() {
            super.run()

            writeDateTOFile()
            noteState.audioPath.postValue(File(WAVPath).absolutePath)
        }
    }
}