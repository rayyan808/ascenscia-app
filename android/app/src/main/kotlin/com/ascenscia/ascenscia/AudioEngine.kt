package com.ascenscia.ascenscia

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Context.AUDIO_SERVICE
import android.content.Intent
import android.content.res.AssetFileDescriptor
import android.media.AudioAttributes
import android.media.AudioDeviceInfo
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.media.AudioManager.OnAudioFocusChangeListener
import android.media.MediaPlayer
import android.net.Uri
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import kotlin.concurrent.fixedRateTimer
import android.content.res.AssetManager
import android.media.AudioDeviceCallback
import java.io.InputStream

class AudioEngine : BroadcastReceiver() {
    private var logTag = "Audio Engine"
    /*==================== PLAYBACK FUNCTIONS ===================*/
    private var mediaPlayer: MediaPlayer? = null;
    private var bluetoothManager : BluetoothManager? = null
    private var applicationContext: Context? = null
    private var audioChannel: MethodChannel? = null
    private var context: Context? = null
    private var audioAttributes : AudioAttributes = AudioAttributes.Builder()

        .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
        .setUsage(AudioAttributes.USAGE_ASSISTANCE_ACCESSIBILITY)
        .build()
    companion object {
        val instance: AudioEngine by lazy(mode = LazyThreadSafetyMode.SYNCHRONIZED) {
            AudioEngine()
        }
    }
    fun setup(_applicationContext: Context, _bluetoothManager: BluetoothManager, _audioChannel: MethodChannel){
        this.applicationContext = _applicationContext
        this.bluetoothManager = _bluetoothManager
        this.mediaPlayer = MediaPlayer()
        this.context = _applicationContext
        _audioChannel.setMethodCallHandler { call, result ->
            when (call.method) {
                "loadAudio" -> {
                    logger.i(logTag, "LOADING AUDIO..")
                    val uri = Uri.parse(call.arguments as String)
                    result.success(loadAudio(uri))
                }
                "loadAssetAudio" -> {
                    val fileName = call.arguments as String
                    logger.i(logTag, "LOADING ASSET AUDIO ${fileName}")
                    try {
                        val wavFilePath = copyAssetToInternalStorage(fileName)
                        loadAudio(wavFilePath)
                    } catch (e: Throwable){
                        result.error("Audio Read Error", call.arguments as String,"loadFlutterAudio failed")
                    }
                }
                "playAudio" -> { //Possible States => STOPPED, PLAYING, PAUSED
                    playAudio()
                }
                "pauseAudio" -> {
                    pauseAudio()
                }
                "stopAudio" -> {
                    stopAudio()
                }
            }
        }
        this.audioChannel = _audioChannel
        mediaPlayer?.setOnCompletionListener {
            logger.i(logTag, "[Audio Engine] Audio completion.")
            releaseAudioFocus()
            this.audioChannel!!.invokeMethod("audioFinished", null)

        }
        mediaPlayer?.setOnPreparedListener {
            logger.i(logTag, "[Audio Engine[ Audio prepared.")
        }
        registerAudioDeviceCallback(_applicationContext)
    }
    private var audioFocusListener =
        OnAudioFocusChangeListener { focusChange: Int ->
            when (focusChange) {
                AudioManager.AUDIOFOCUS_LOSS_TRANSIENT_CAN_DUCK -> {
                    logger.i(logTag, "[Audio Engine] We are being ducked!")
                }
                AudioManager.AUDIOFOCUS_GAIN -> {
                    logger.i(logTag, "[Audio Engine] Gained Audio Focus")
                    routeAudio()
                }
                AudioManager.AUDIOFOCUS_LOSS -> {
                    releaseAudioFocus()
                    logger.i(logTag, "[Audio Engine] Lost Audio Focus!")
                }

            }
        }
    private var audioFocusRequest : AudioFocusRequest =
        AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN_TRANSIENT_MAY_DUCK)
            .setAudioAttributes(audioAttributes)
            .setAcceptsDelayedFocusGain(false)
            .setOnAudioFocusChangeListener(audioFocusListener)
            .setWillPauseWhenDucked(false)
            .build()

    private fun requestLoudspeaker(){
        if(!bluetoothConnected) {
            val audioManager = applicationContext?.getSystemService(AUDIO_SERVICE) as AudioManager?
            audioManager?.mode = AudioManager.MODE_NORMAL
            audioManager?.isSpeakerphoneOn = true
        }
    }

    private fun copyAssetToInternalStorage(assetName: String): Uri {
        val assetManager: AssetManager = context!!.assets
        val outFile = File(context?.filesDir, assetName)
    
        if (!outFile.exists()) {
            val inputStream: InputStream = assetManager.open(assetName)
            val outputStream = FileOutputStream(outFile)
    
            val buffer = ByteArray(1024)
            var length: Int
    
            while (inputStream.read(buffer).also { length = it } > 0) {
                outputStream.write(buffer, 0, length)
            }
    
            outputStream.flush()
            outputStream.close()
            inputStream.close()
        }
    
        return Uri.fromFile(outFile)
    }

    fun requestAudioFocus(){
        val audioManager = applicationContext?.getSystemService(AUDIO_SERVICE) as AudioManager?
        audioManager?.requestAudioFocus(audioFocusRequest)
        routeAudio()
    }

    private fun routeAudio() {
        val audioManager = applicationContext?.getSystemService(AUDIO_SERVICE) as AudioManager?

        val inputDevices = audioManager?.getDevices(AudioManager.GET_DEVICES_INPUTS)
        if (inputDevices != null) {
            if (inputDevices.isNotEmpty()) {
                val activeDevice = inputDevices[0]
                if (activeDevice != null) {
                    logAndSendAudioDeviceInfo()
                }
            } else {
                logger.i(logTag, "No INPUT audio devices detected.")
            }
        } else {
            logger.i(logTag, "INPUT device list was null.")
        }
        val outputDevices = audioManager?.getDevices(AudioManager.GET_DEVICES_OUTPUTS)
        if (outputDevices != null) {
            if (outputDevices.isNotEmpty()) {
                val activeDevice = outputDevices[0]
                if (activeDevice != null) {
                    logAndSendAudioDeviceInfo()
                }
            } else {
                logger.i(logTag, "No OUTPUT audio devices detected.")
            }
        } else {
            logger.i(logTag, "OUTPUT device list was null.")
        }
        if (bluetoothConnected) {
            logger.i(logTag, "[Audio Engine] Routing Playback Audio to BT..")
            bluetoothManager?.activateBluetoothSco()
        } else {
            logger.i(logTag, "[Audio Engine] Routing Playback Audio to LoudSpeaker..")
           requestLoudspeaker()
        }
    }

    fun releaseAudioFocus(){
        logger.i(logTag, "[Audio Engine] Releasing Audio Focus")
        val audioManager = applicationContext?.getSystemService(AUDIO_SERVICE) as AudioManager?
        audioManager?.abandonAudioFocusRequest(audioFocusRequest)
    }

    fun release(){
        mediaPlayer?.release()
        mediaPlayer = null
        audioChannel?.setMethodCallHandler(null)
    }
    private fun playAudio(){
        routeAudio()
        fixedRateTimer("Note Timestamp", daemon = false, initialDelay = 0.toLong(), period = 200) {
            if(mediaPlayer?.isPlaying == true) {
                sendTimeStamp()
            } else {
                this.cancel()
            }
        }
        logger.i(logTag, "[Audio Engine] Playing Audio..")
        mediaPlayer?.start()
    }
    /* IDLE ==> INITIALIZED ==> PREPARED */
    private fun loadAudio(uri: Uri): Int? {
        requestAudioFocus()
        mediaPlayer?.reset() //STATE ==> IDLE
        mediaPlayer?.setDataSource(uri.path) //IDLE ==> INITIALIZED
        mediaPlayer?.prepare() //INITIALIZED ==> PREPARED
        logger.i(logTag, "[Audio Engine] Loading Audio..")
        return mediaPlayer?.duration
    }
    private fun loadAudio(descriptor: AssetFileDescriptor): Int? {
        descriptor.close()
        requestAudioFocus()
        mediaPlayer?.reset()
        mediaPlayer!!.setDataSource(
            descriptor.fileDescriptor,
            descriptor.startOffset,
            descriptor.length
        )
        mediaPlayer?.prepare()
        logger.i(logTag, "[Audio Engine] Loading Audio..")
        return mediaPlayer?.duration
    }
    private fun stopAudio(){
        logger.i(logTag, "[Audio Engine] Stopping Audio.")
        mediaPlayer?.seekTo(0)
        mediaPlayer?.pause()
        releaseAudioFocus()
    }
    private fun pauseAudio(){
        logger.i(logTag, "[Audio Engine] Pausing Audio.")
        mediaPlayer?.pause() //STATE ==> PAUSED
        releaseAudioFocus()
    }
    private fun sendTimeStamp() {
        val pos = mediaPlayer?.currentPosition //duration in milliseconds
        if(pos != null) {
            runOnUiThread {
                audioChannel?.invokeMethod("noteTimestamp", pos)
            }
        }
    }
    private fun registerAudioDeviceCallback(context: Context) {
        val audioManager = context.getSystemService(AUDIO_SERVICE) as AudioManager

        val audioDeviceCallback = object : AudioDeviceCallback() {
            override fun onAudioDevicesAdded(addedDevices: Array<out AudioDeviceInfo>) {
                logAndSendAudioDeviceInfo()
            }

            override fun onAudioDevicesRemoved(removedDevices: Array<out AudioDeviceInfo>) {
                logAndSendAudioDeviceInfo()
            }
        }

        audioManager.registerAudioDeviceCallback(audioDeviceCallback, null)
    }
    private fun logAndSendAudioDeviceInfo() {
        val audioManager = this.context?.getSystemService(AUDIO_SERVICE) as AudioManager


        val outputDevices = audioManager.getDevices(AudioManager.GET_DEVICES_OUTPUTS)
        outputDevices.forEach { device ->
            val deviceType = when (device.type) {
                AudioDeviceInfo.TYPE_BUILTIN_SPEAKER -> "Built-in Speaker"
                AudioDeviceInfo.TYPE_WIRED_HEADPHONES -> "Wired Headphones"
                AudioDeviceInfo.TYPE_BLUETOOTH_A2DP -> "Bluetooth A2DP"
                else -> "Other"
            }

            logger.i(logTag, "[Audio Engine] Sink: $deviceType")
            runOnUiThread { audioChannel?.invokeMethod("currentSink", deviceType) }
        }


        val inputDevices = audioManager.getDevices(AudioManager.GET_DEVICES_INPUTS)
        inputDevices.forEach { device ->
            val deviceType = when (device.type) {
                AudioDeviceInfo.TYPE_BUILTIN_MIC -> "Built-in Microphone"
                AudioDeviceInfo.TYPE_WIRED_HEADSET -> "Wired Headset Microphone"
                AudioDeviceInfo.TYPE_BLUETOOTH_SCO -> "Bluetooth SCO Microphone"
                else -> "Other"
            }

            logger.i(logTag, "[Audio Engine] Source: $deviceType")
            runOnUiThread { audioChannel?.invokeMethod("currentSource", deviceType) }
        }

    }

    private fun getDeviceTypeString(deviceType: Int): String {
        return when (deviceType) {
            AudioDeviceInfo.TYPE_BUILTIN_MIC -> "Built-in Microphone"
            AudioDeviceInfo.TYPE_BLUETOOTH_SCO -> "Bluetooth SCO Microphone"
            AudioDeviceInfo.TYPE_USB_DEVICE -> "USB Device"
            AudioDeviceInfo.TYPE_WIRED_HEADSET -> "Wired Headset Microphone"
            AudioDeviceInfo.TYPE_USB_HEADSET -> "USB Headset"
            else -> "Unknown Device Type ($deviceType)" // Log the unknown type
        }
    }

    fun setupMicrophoneInput() : AudioDeviceInfo?{
        val audioManager = applicationContext?.getSystemService(AUDIO_SERVICE) as AudioManager?

        val inputDevices = audioManager?.getDevices(AudioManager.GET_DEVICES_INPUTS)
        val btInputDevice = inputDevices?.firstOrNull { it.type == AudioDeviceInfo.TYPE_BLUETOOTH_SCO }
        val usbHeadsetInput = inputDevices?.firstOrNull { it.type == AudioDeviceInfo.TYPE_USB_HEADSET }
        val wiredHeadsetInput = inputDevices?.firstOrNull { it.type == AudioDeviceInfo.TYPE_WIRED_HEADSET }

        if (inputDevices != null) {
            if (inputDevices.isNotEmpty()) {
                val activeDevice = btInputDevice ?: inputDevices[0]

                if (btInputDevice != null && bluetoothConnected) {
                    logger.i(logTag, "Bluetooth input device detected: ${btInputDevice.productName}")
                    return btInputDevice
                } else if (usbHeadsetInput != null){
                    logger.i(logTag, "Using USB Headset Microphone for input.")
                    return usbHeadsetInput
                }else if (wiredHeadsetInput != null){
                    logger.i(logTag, "Using Wired Headset Microphone for input.")
                    return wiredHeadsetInput
                }else {
                    logger.i(logTag, "Using default input device: ${activeDevice.productName}")
                    return activeDevice
                }
            } else {
                logger.i(logTag, "No input audio devices detected.")
                return null
            }
        } else {
            logger.i(logTag, "Input device list was null.")
            return null
        }
    }

    fun getUriForFlutterAsset(assetPath: String): Uri? {
        return try {
            // Open the asset using AssetManager
            val assetManager = context!!.assets
            val inputStream = assetManager.open(assetPath)

            // Create a file in the cache directory
            val file = File(context!!.cacheDir, assetPath.substringAfterLast("/"))
            val outputStream = FileOutputStream(file)

            // Copy the asset contents to the file
            inputStream.use { input ->
                outputStream.use { output ->
                    input.copyTo(output)
                }
            }

            // Return the URI for the file
            Uri.fromFile(file)
        } catch (e: Exception) {
            e.printStackTrace()
            null
        }
    }

    override fun onReceive(context: Context?, intent: Intent?) {
        if (intent?.action == AudioManager.ACTION_AUDIO_BECOMING_NOISY) {
            logAndSendAudioDeviceInfo()
        }
    }

}