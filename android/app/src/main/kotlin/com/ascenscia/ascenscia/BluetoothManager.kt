package com.ascenscia.ascenscia

import android.annotation.SuppressLint
import android.bluetooth.*
import android.bluetooth.BluetoothManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.media.AudioDeviceInfo
import android.media.AudioManager
import android.util.Log

class BluetoothManager(ctx: Context) : BroadcastReceiver() {
    private val logTag = javaClass.simpleName

    private var connectingAudioToBT: Boolean = false
    private var bluetoothManager: BluetoothManager? = null
    private var bluetoothHeadset: BluetoothHeadset? = null
    private var currentDevice: BluetoothDevice? = null
    private var bluetoothAdapter: BluetoothAdapter? = null
    private var applicationContext: Context? = null

    init {
        configureAdapter(ctx)
        startObservers()
        this.applicationContext = ctx
    }
    fun dispose(){
        unregisterBluetoothReceiver()
    }
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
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
                        if (connectingAudioToBT) {
                            attemptAudioConnection()
                        } else if(bluetoothConnected) {
                            resetBluetoothDevice()
                        } else {
                            unregisterBluetoothReceiver()
                            registerBluetoothReceiver()
                        }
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
                    return
                }

                val bondedDevices = bluetoothAdapter!!.bondedDevices
                bondedDevices.forEach { device ->
                    if (bluetoothHeadset?.getConnectionState(device) == BluetoothHeadset.STATE_CONNECTED) {
                        currentDevice = device
                        logger.i(logTag, "Reconnected bonded Bluetooth headset: ${currentDevice?.name}")
                        setupBluetoothDevice()
                        return
                    }
                }

                logger.i(logTag, "No connected Bluetooth headset found after validation.")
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
    private fun registerBluetoothReceiver() {
        val intentFilter = IntentFilter().apply {
            addAction(BluetoothHeadset.ACTION_AUDIO_STATE_CHANGED)
            addAction(BluetoothAdapter.ACTION_CONNECTION_STATE_CHANGED)
            addAction(BluetoothHeadset.ACTION_CONNECTION_STATE_CHANGED)
        }
        applicationContext?.registerReceiver(this, intentFilter)
        logger.i(logTag, "Bluetooth BroadcastReceiver registered.")
    }

    private fun unregisterBluetoothReceiver() {
        try {
            applicationContext?.unregisterReceiver(this)
            logger.i(logTag, "Bluetooth BroadcastReceiver unregistered.")
        } catch (e: IllegalArgumentException) {
            logger.e(logTag, "Receiver was not registered: ${e.message}")
        }
    }
}
