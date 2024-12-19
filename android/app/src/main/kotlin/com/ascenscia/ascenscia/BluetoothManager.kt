package com.ascenscia.ascenscia

import android.annotation.SuppressLint
import android.bluetooth.*
import android.bluetooth.BluetoothManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.media.AudioDeviceInfo
import android.media.AudioManager
import android.util.Log
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.MethodChannel

class BluetoothManager(ctx: Context, uiChannel: MethodChannel) : BroadcastReceiver() {
    private val logTag = javaClass.simpleName

    private var connectingAudioToBT: Boolean = false
    private var bluetoothManager: BluetoothManager? = null
    private var bluetoothHeadset: BluetoothHeadset? = null
    private var currentDevice: BluetoothDevice? = null
    private var bluetoothAdapter: BluetoothAdapter? = null
    private var applicationContext: Context? = null
    var uiChannel: MethodChannel? = null


    init {
        configureAdapter(ctx)
        startObservers()
        this.applicationContext = ctx
        this.uiChannel = uiChannel
    }

    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            BluetoothDevice.ACTION_ACL_CONNECTED -> {
                val device: BluetoothDevice? = intent.getParcelableExtra(BluetoothDevice.EXTRA_DEVICE)
                device?.let {
                    Log.d("BluetoothReceiver", "Device Connected: ${it.name} - ${it.address}")
                     // Let the user know its waiting.
                    runOnUiThread {
                            uiChannel!!.invokeMethod("connectingToBTAttempt", true)
                    }
                    Handler(Looper.getMainLooper()).postDelayed({
                        attemptAudioConnection() // Ensure device is ready before handling audio
                        activateBluetoothSco()
                        runOnUiThread {
                            uiChannel!!.invokeMethod("connectingToBTAttempt", false)
                        }
                    }, 5000) // Delay by 5 second
                }
            }
            BluetoothHeadset.ACTION_AUDIO_STATE_CHANGED -> {
                when (intent.getIntExtra(BluetoothHeadset.EXTRA_STATE, -1)) {
                    BluetoothHeadset.STATE_AUDIO_CONNECTING -> {
                        logger.i(logTag, "[Broadcast Receiver] Connecting to BT Headset...")
                        connectingAudioToBT = true
                    }
                    BluetoothHeadset.STATE_AUDIO_CONNECTED -> {
                        logger.i(logTag, "[Broadcast Receiver] Connected to BT Headset!")
                        bluetoothConnected = true
                        connectingAudioToBT = false
                        activateBluetoothSco()
                    }
                    BluetoothHeadset.STATE_AUDIO_DISCONNECTED -> {
                        logger.i(logTag, "[Broadcast Receiver] Disconnected from BT Headset")
                        if (connectingAudioToBT) attemptAudioConnection()
                        if(bluetoothConnected) resetBluetoothDevice()
                    }
                }
            }
        }
    }

    fun configureAdapter(ctx: Context): Boolean {
        try {
            bluetoothManager = ctx.getSystemService(Context.BLUETOOTH_SERVICE) as BluetoothManager
            bluetoothAdapter = bluetoothManager?.adapter
            bluetoothAdapter?.getProfileProxy(ctx, profileListener, BluetoothProfile.HEADSET)
            return true
        } catch (e: Throwable) {
            logger.i(logTag, "Bluetooth adapter could not be reached.")
            return false
        }
    }

    fun isBluetoothScoActive(): Boolean {
        val audioManager = applicationContext?.getSystemService(Context.AUDIO_SERVICE) as AudioManager
        val communicationDevice = audioManager.communicationDevice
        return communicationDevice?.type == AudioDeviceInfo.TYPE_BLUETOOTH_SCO
    }

    fun activateBluetoothSco(): String {
        logger.i(logTag, "Activating Bluetooth SCO...")
        val audioManager = applicationContext?.getSystemService(Context.AUDIO_SERVICE) as AudioManager
        val devices = audioManager.availableCommunicationDevices

        val btDevice = devices.firstOrNull { it.type == AudioDeviceInfo.TYPE_BLUETOOTH_SCO }
        logger.i(logTag, "Bluetooth SCO... ${btDevice}");
        return if (btDevice != null) {
            audioManager.setCommunicationDevice(btDevice)
            audioManager.mode = AudioManager.MODE_IN_COMMUNICATION
            bluetoothConnected = true
            "Bluetooth SCO connected to device: ${btDevice.productName}"
        } else {
            bluetoothConnected = false
            "No Bluetooth SCO device found"
        }
    }

    private fun resetBluetoothDevice() {
        logger.i(logTag, "[BluetoothManager] Resetting audio routing.")
        val audioManager = applicationContext?.getSystemService(Context.AUDIO_SERVICE) as AudioManager
        bluetoothConnected = false
        connectingAudioToBT = false
        currentDevice = null  // Clear current device reference
        audioManager.clearCommunicationDevice()
        val defaultDevice = audioManager.availableCommunicationDevices
            .firstOrNull { it.type == AudioDeviceInfo.TYPE_BUILTIN_SPEAKER }
        if (defaultDevice != null) {
            audioManager.setCommunicationDevice(defaultDevice)
            logger.i(logTag, "[BluetoothManager] Audio routed to built-in speaker: ${defaultDevice.productName}")
        } else {
            logger.e(logTag, "[BluetoothManager] Failed to find built-in speaker device.")
        }
        audioManager.mode = AudioManager.MODE_NORMAL
    
        logger.i(logTag, "[BluetoothManager] Audio routing reset to loudspeaker and phone microphone.")
    }

    @SuppressLint("MissingPermission")
    private fun attemptAudioConnection() {
        logger.i(logTag, "Attempting audio connection with Bluetooth device...")
        bluetoothHeadset?.startVoiceRecognition(currentDevice)
        connectingAudioToBT = true
    }

    @SuppressLint("MissingPermission")
    private val profileListener = object : BluetoothProfile.ServiceListener {
        override fun onServiceConnected(profile: Int, proxy: BluetoothProfile) {
            if (profile == BluetoothProfile.HEADSET) {
                bluetoothHeadset = proxy as BluetoothHeadset

                val connectedDevices = bluetoothHeadset?.connectedDevices

                if (!connectedDevices.isNullOrEmpty()) {
                    currentDevice = connectedDevices[0]
                    logger.i(logTag, "Bluetooth headset connected: ${currentDevice?.name}")
                    setupBluetoothDevice()
                } else {
                    val bondedDevices = bluetoothAdapter?.bondedDevices?.filter {
                        bluetoothHeadset?.getConnectionState(it) == BluetoothHeadset.STATE_CONNECTED
                    }

                    if (!bondedDevices.isNullOrEmpty()) {
                        currentDevice = bondedDevices[0]
                        logger.i(logTag, "Reconnecting to bonded Bluetooth headset: ${currentDevice?.name}")
                        setupBluetoothDevice()
                    } else {
                        logger.i(logTag, "No connected Bluetooth headset found.")
                    }
                }
            }
        }

        override fun onServiceDisconnected(profile: Int) {
            if (profile == BluetoothProfile.HEADSET && bluetoothConnected) {
                resetBluetoothDevice()
                bluetoothHeadset = null
                logger.i(logTag, "Bluetooth headset disconnected")
            }
        }
    }

    private fun setupBluetoothDevice() {
        logger.i(logTag, "Setting up Bluetooth device for communication.")
        activateBluetoothSco()
    }

    private fun startObservers() {
        /*============================== BLUETOOTH CHANNEL API ================================*/
        try {
            bluetoothChannel.setMethodCallHandler {
                    call, result ->
                if (call.method == "activateBluetooth") {
                    result.success(activateBluetoothSco())
                } else {
                    logger.i(logTag, "Method not implemented")
                    result.notImplemented()
                }
            }
        } catch (e: UninitializedPropertyAccessException){
            Log.e(logTag, "Bluetooth not initialized..")
        }
    }
}
