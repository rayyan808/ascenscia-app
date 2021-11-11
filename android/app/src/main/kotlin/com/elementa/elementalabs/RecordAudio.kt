package com.elementa.elementalabs


import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothHeadset
import android.bluetooth.BluetoothProfile
import android.companion.AssociationRequest
import android.companion.BluetoothDeviceFilter
import android.companion.CompanionDeviceManager
import android.content.*
import android.media.AudioFormat
import android.media.AudioRecord
import android.media.MediaRecorder
import android.content.Context.AUDIO_SERVICE
import android.media.AudioManager
import android.os.Environment
import android.util.Log
import androidx.core.app.ActivityCompat.startIntentSenderForResult
import com.konovalov.vad.*
import java.io.*
import java.nio.ByteBuffer
import java.nio.ByteOrder



class RecordAudio {
    private val logTag = javaClass.simpleName
    private lateinit var context : Context
    companion object{
        private const val AudioSource = MediaRecorder.AudioSource.DEFAULT//Student source
        private const val sampleRate = 48000//sampling rate
        private const val Channel = AudioFormat.CHANNEL_IN_MONO//Mono channel
        private const val EncodingType = AudioFormat.ENCODING_PCM_16BIT//data format

        private var PCMPath = Environment.getExternalStorageDirectory().path.toString()+"/raw_initial.pcm"
        var WAVPath = Environment.getExternalStorageDirectory().path.toString()+"/initial.wav"
        //Single example of double check
        val instance:RecordAudio by lazy (mode = LazyThreadSafetyMode.SYNCHRONIZED){
            RecordAudio()
        }
    }
    /*============================== LIFE CYCLE MANAGEMENT =============================*/
    fun onCreate(ctx: Context){
        context = ctx;
        audioManager = ctx.getSystemService(AUDIO_SERVICE) as AudioManager?
        //Establish connection to the proxy.
        bluetoothAdapter?.getProfileProxy(ctx, profileListener, BluetoothProfile.HEADSET)
    }
    fun onResume(ctx: Context) {
        //ctx.registerReceiver(bluetoothStateReceiver, IntentFilter(
                //AudioManager.ACTION_SCO_AUDIO_STATE_UPDATED))
    }
    fun onPause(ctx: Context) {
        //ctx.unregisterReceiver(bluetoothStateReceiver)
    }
    fun onStop(){
        bluetoothAdapter?.closeProfileProxy(BluetoothProfile.HEADSET, bluetoothHeadset)
    }
    /*============================== BLUETOOTH OBJECT ===================================*/
    var bluetoothHeadset: BluetoothHeadset? = null

    // Get the default adapter
    private val bluetoothAdapter: BluetoothAdapter? = BluetoothAdapter.getDefaultAdapter()
    var currentDevice: BluetoothDevice? = null
    private val profileListener = object : BluetoothProfile.ServiceListener {
        private var bluetoothState = BluetoothState.DISCONNECTED
        override fun onServiceConnected(profile: Int, proxy: BluetoothProfile) {
            if (profile == BluetoothProfile.HEADSET) {
                bluetoothHeadset = proxy as BluetoothHeadset
                if(bluetoothHeadset != null && bluetoothHeadset!!.connectedDevices.size != 0) { //Get the first headset, since only 1 headset at a time can be connected anyway
                        Log.i(logTag, "BT Device list: \n")
                        bluetoothHeadset!!.connectedDevices.onEach { bt -> Log.i(logTag, bt.name)  }
                        currentDevice = bluetoothHeadset!!.connectedDevices[0]
                        Log.i(logTag, "CONNECTED TO: Bluetooth HFP Headset = [${currentDevice!!.name}] | Audio State = [${bluetoothHeadset!!.isAudioConnected(currentDevice)}] is connected")
                        var bond = currentDevice!!.createBond()
                        Log.i(logTag, "Creating bond state: $bond")
                                bluetoothHeadset!!.startVoiceRecognition(currentDevice)

                        Log.i(logTag, "Bond state: ${currentDevice!!.bondState}");
                    //context.unregisterReceiver(profileListener);
                        // audioManager?.mode = AudioManager.MODE_IN_COMMUNICATION
                        //Log.i(logTag, "Assigning audio mode to: ${audioManager?.mode}")
                        handleBluetoothStateChange(BluetoothState.CONNECTED)
                } else {
                    Log.e(logTag, "ERROR during onServiceConnected: BluetoothHeadset was null.")
                }
            } else {
                Log.i(logTag, "Service connected but it was not BT. Profile [$profile] \n")
                Log.i(logTag, "Device list: \n")
                proxy.connectedDevices.onEach { bt -> Log.i(logTag, bt.name)  }
            }
        }

        override fun onServiceDisconnected(profile: Int) {
            if (profile == BluetoothProfile.HEADSET) {
                bluetoothHeadset = null
                Log.i(logTag, "Bluetooth HFP Headset is disconnected")
                //audioManager?.mode = AudioManager.ROUTE_BLUETOOTH_A2DP
                //Log.i(logTag, "Assigning audio mode to: ${audioManager?.mode}")
                handleBluetoothStateChange(BluetoothState.DISCONNECTED)
            }
        }
        private fun handleBluetoothStateChange(state: BluetoothState) {
            Log.i(logTag, "posting value: $state")
            bluetoothStateObject.bluetoothStatus.postValue(state.toString())
            if (bluetoothState == state) {
                return
            }
            bluetoothState = state
            bluetoothStateChanged(state)
        }
    }

    /*private val bluetoothStateReceiver: BroadcastReceiver = object : BroadcastReceiver() {
        private var bluetoothState = BluetoothState.DISCONNECTED
        override fun onReceive(context: Context, intent: Intent) {
            when (intent.getIntExtra(AudioManager.EXTRA_SCO_AUDIO_STATE, -1)) {
                AudioManager.SCO_AUDIO_STATE_CONNECTED -> {
                    Log.i(logTag, "Bluetooth HFP Headset is connected")
                    context.unregisterReceiver(this);
                    audioManager?.mode = AudioManager.MODE_IN_COMMUNICATION
                    Log.i(logTag, "Assigning audio mode to: ${audioManager?.mode}")
                    handleBluetoothStateChange(BluetoothState.CONNECTED)
                }
                AudioManager.SCO_AUDIO_STATE_CONNECTING -> {
                    Log.i(logTag, "Bluetooth HFP Headset is connecting")
                    handleBluetoothStateChange(BluetoothState.CONNECTING)
                }
                AudioManager.SCO_AUDIO_STATE_DISCONNECTED -> {
                    Log.i(logTag, "Bluetooth HFP Headset is disconnected")
                    audioManager?.mode = AudioManager.ROUTE_BLUETOOTH_A2DP
                    Log.i(logTag, "Assigning audio mode to: ${audioManager?.mode}")
                    handleBluetoothStateChange(BluetoothState.DISCONNECTED)
                }
                AudioManager.SCO_AUDIO_STATE_ERROR -> {
                    Log.i(logTag, "Bluetooth HFP Headset is in error state")
                    handleBluetoothStateChange(BluetoothState.ERROR)
                }
            }
        }

        private fun handleBluetoothStateChange(state: BluetoothState) {
            Log.i(logTag, "posting value: $state")
            bluetoothStateObject.bluetoothStatus.postValue(state.toString())
            if (bluetoothState == state) {
                return
            }
            bluetoothState = state
            bluetoothStateChanged(state)
        }
    }*/
    /*=========================================== BLUETOOTH MANAGEMENT ===========================================*/

    /* Check if Platform supports SCO connection and establish if that's the case */
    fun activateBluetoothSco(): String {
        Log.i(logTag, "Activating BT-SCO...")
        val isAvailable = audioManager?.isBluetoothScoAvailableOffCall
        return if(isAvailable == null || !isAvailable){
             "UNSUPPORTED"
        }  else
        return if (audioManager!!.isBluetoothScoOn) {
            Log.i(logTag, "Device is already connected.")
            audioManager!!.startBluetoothSco()
            "CONNECTING"
        } else {
            "DISCONNECTED"
        }
    }

    private fun bluetoothStateChanged(state: BluetoothState) {
        Log.i(logTag, "Bluetooth state changed to:$state")
        if ((BluetoothState.ERROR == state || BluetoothState.DISCONNECTED == state) && isRecord) {
            stop()
            throw Error("Recording ended abruptly [$state]: Bluetooth State changed during recording.")
        }
    }
    private var vad : Vad? = null
    private var bufferSizeInByte:Int = 0//Minimum recording buffer
    private var audioRecorder:AudioRecord? = null//Recording object
    private var audioManager: AudioManager? = null //Microphone manager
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
        return if(isRecord) {
            -1
        } else{

            audioRecorder?: initRecorder()
            audioRecorder?.startRecording()
            isRecord = true

            AudioRecordToFile().start()
            0
        }
    }

    fun stop() {

        audioRecorder?.stop()
        audioRecorder?.release()
        vad!!.stop()
        isRecord = false
        audioRecorder = null
    }
    var total: Long = 0
    private fun writeDateTOFile() {
        Log.i(this.javaClass.canonicalName, "Buffer Size: $bufferSizeInByte")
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
        Log.i(this.javaClass.canonicalName, "Starting Voice Activity Detection..")
        vad!!.start()
        while (isRecord && audioRecorder!=null) {
            length = audioRecorder!!.read(audioData, 0, bufferSizeInByte)//Get audio data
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
        //vad!!.stop()
    }
    var counter = 0
    private fun detectSpeech(buffer: ShortArray) {
        vad!!.addContinuousSpeechListener(buffer, object : VadListener {
            override fun onSpeechDetected() {
                Log.i(this.javaClass.canonicalName, "Speech detected.")
            }

            override fun onNoiseDetected() {
                Log.i(this.javaClass.canonicalName, "Noise detected...")
                counter++
                if(counter > 40){
                    Log.i(this.javaClass.canonicalName, "Noise x40 reached. Ending..")
                    // @TODO Add speak text that indicates that the note is processing.
                    counter = 0
                    stop()
                }

            }
        })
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
            super.run()

            writeDateTOFile()
            noteState.audioPath.postValue(File(WAVPath).absolutePath)
        }
    }
}