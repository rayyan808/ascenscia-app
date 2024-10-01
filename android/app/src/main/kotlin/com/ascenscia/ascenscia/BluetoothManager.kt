package com.ascenscia.ascenscia

import android.bluetooth.*
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Context.AUDIO_SERVICE
import android.content.Intent
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.util.Log
import java.lang.reflect.Method

class BluetoothManager(ctx: Context) :
    BroadcastReceiver() {
    /*==================== BLUETOOTH COMMUNICATION MANAGER ==============*/
    private var connectingAudioToBT : Boolean = false
    val connect: Method =
        BluetoothHeadset::class.java.getDeclaredMethod(
            "connect",
            BluetoothDevice::class.java
        )

    init {
        configureAdapter(ctx)
    }
    /*======================== ALLOWS BACKWARDS COMPATIBILITY ===========*/
    override fun onReceive(context: Context, intent: Intent) {
        when(intent.action) {
            AudioManager.ACTION_SCO_AUDIO_STATE_UPDATED -> {
                when (intent.getIntExtra(AudioManager.EXTRA_SCO_AUDIO_STATE, -1)) {
                    AudioManager.SCO_AUDIO_STATE_CONNECTED -> {
                        logger.i(logTag, "[Broadcast Receiver] SCO Connected!")
                        setupBluetoothDevice()
                    }
                    AudioManager.SCO_AUDIO_STATE_DISCONNECTED -> {
                        logger.i(logTag, "SCO disconnected, attempting to reconnect.")
                        activateBluetoothSco()
                    }
                }
            }
            BluetoothDevice.ACTION_BOND_STATE_CHANGED -> {
                when(intent.getIntExtra(BluetoothDevice.EXTRA_BOND_STATE, -1)){
                    BluetoothDevice.BOND_BONDED -> {
                        logger.i(logTag, "[BROADCAST RECEIVER] BONDED with device")
                        //invoke startVoiceRecognition
                    }
                    BluetoothDevice.BOND_BONDING -> {
                        logger.i(logTag, "[BROADCAST RECEIVER] BONDING with device..")
                    }
                }
            }
            BluetoothHeadset.ACTION_AUDIO_STATE_CHANGED -> {
                when(intent.getIntExtra(BluetoothHeadset.EXTRA_STATE, -1)){
                    BluetoothHeadset.STATE_AUDIO_CONNECTING -> {
                        logger.i(logTag, "[BROADCAST RECEIVER] Connecting to BT Headset..")
                        connectingAudioToBT = true
                    }
                    BluetoothHeadset.STATE_AUDIO_CONNECTED -> {
                        logger.i(logTag, "[BROADCAST RECEIVER] Connected to BT Headset!")
                        connectingAudioToBT = false
                        activateBluetoothSco()
                    }
                    BluetoothHeadset.STATE_AUDIO_DISCONNECTED -> {
                        logger.i(logTag, "[BROADCAST RECEIVER] Disconnected from BT Headset")
                        if(connectingAudioToBT) attemptAudioConnection()
                    }
                }
            }
            BluetoothAdapter.ACTION_STATE_CHANGED -> {
                when(intent.getIntExtra(BluetoothAdapter.EXTRA_STATE, -1)){
                    BluetoothAdapter.STATE_ON -> {
                        logger.i(logTag, "[BROADCAST RECEIVER] Bluetooth turned on.")
                        bluetoothChannel.invokeMethod("bluetoothEnabled", true)
                    }
                    BluetoothAdapter.STATE_OFF -> {
                        logger.i(logTag, "[BROADCAST RECEIVER] Bluetooth turned off.")
                        bluetoothChannel.invokeMethod("bluetoothEnabled", false)
                    }
                }
            }
            BluetoothAdapter.ACTION_CONNECTION_STATE_CHANGED -> {
                when(intent.getIntExtra(BluetoothAdapter.EXTRA_CONNECTION_STATE, -1)) {
                    BluetoothAdapter.STATE_CONNECTED -> {
                        logger.i(logTag, "[BROADCAST RECEIVER] Bluetooth connected to Device.")
                        bluetoothAdapter?.getProfileProxy(context, profileListener, BluetoothProfile.HEADSET)
                        bluetoothChannel.invokeMethod("setToggleValue", true)
                    }
                    BluetoothAdapter.STATE_DISCONNECTED -> {
                        logger.i(logTag, "[BROADCAST RECEIVER] Bluetooth disconnected from Device.")
                        bluetoothAdapter?.getProfileProxy(context, profileListener, BluetoothProfile.HEADSET)
                        bluetoothChannel.invokeMethod("setToggleValue", false)
                    }
                }
            }
        }
    }
    private val logTag = javaClass.simpleName
    private var audioManager: AudioManager? = null //Microphone manager
    /*============================== BLUETOOTH OBJECT ===================================*/
    var bluetoothHeadset: BluetoothHeadset? = null
    private var bluetoothAdapter: BluetoothAdapter? = BluetoothAdapter.getDefaultAdapter()
    var currentDevice: BluetoothDevice? = null
    /*====================== FUNCTIONS ====================*/
    fun onStop(){
        bluetoothAdapter?.closeProfileProxy(BluetoothProfile.HEADSET, bluetoothHeadset)
    }
    /*========================= EXPOSED FUNCTIONS ==========================*/
    fun configureAdapter(ctx: Context): Boolean{
        startObservers()
        try {
            audioManager = ctx.getSystemService(AUDIO_SERVICE) as AudioManager?
            bluetoothAdapter = BluetoothAdapter.getDefaultAdapter()
            bluetoothAdapter?.getProfileProxy(ctx, profileListener, BluetoothProfile.HEADSET)
        } catch (e : Throwable) {
            logger.i(logTag, "User bluetooth adapter could not be reached.");
        } finally {
            return isHeadsetReady();
        }

    }

    fun isBluetoothHeadsetConnected(): Boolean {
        val mBluetoothAdapter = BluetoothAdapter.getDefaultAdapter()
        return (mBluetoothAdapter != null && mBluetoothAdapter.isEnabled
                && mBluetoothAdapter.getProfileConnectionState(BluetoothHeadset.HEADSET) == BluetoothHeadset.STATE_CONNECTED)
    }
    /* Check if Platform supports SCO connection and establish if that's the case */
    private fun activateBluetoothSco(): String {
        logger.i(logTag, "Activating BT-SCO...")
        val isAvailable = audioManager?.isBluetoothScoAvailableOffCall
        return if(isAvailable == null || !isAvailable){
            "UNSUPPORTED"
        }  else
            return if (!audioManager!!.isBluetoothScoOn) {
                logger.i(logTag, "Device SCO was off, connecting..")
                audioManager!!.mode = AudioManager.MODE_IN_COMMUNICATION
                audioManager!!.startBluetoothSco()
                audioManager!!.isBluetoothScoOn = true
                bluetoothConnected.postValue(true)
                "CONNECTING"
            } else {
                bluetoothConnected.postValue(false)
                "DISCONNECTED"
            }
    }
    /* Exposes the bluetoothAdapter status to outside components */
    fun isAdapterReady() : Boolean {
        return bluetoothAdapter != null
    }
    /* Exposes the bluetoothHeadset status to outside components */
    fun isHeadsetReady() : Boolean {
        return bluetoothHeadset != null
    }
    private fun attemptBonding(){
        val res = currentDevice?.createBond()
        logger.i(logTag, "Bluetooth Bond state: $res")
    }
    private fun attemptAudioConnection(){
        logger.i(logTag, "Attempting Audio Connection with Bluetooth Device..")
        bluetoothHeadset!!.startVoiceRecognition(currentDevice)
        connectingAudioToBT = true;
    }
    private fun setupBluetoothDevice(){
        bluetoothChannel.invokeMethod("bluetoothEnabled", true)
        currentDevice = bluetoothHeadset!!.connectedDevices[0]
        logger.i(logTag, "Bluetooth HFP Headset = [${currentDevice!!.name}] is connected")
        attemptBonding()
        attemptAudioConnection()
        //context.unregisterReceiver(profileListener);
        audioManager!!.mode = AudioManager.MODE_IN_COMMUNICATION
        audioManager!!.startBluetoothSco()
        audioManager!!.isBluetoothScoOn = true
        audioManager!!.isMicrophoneMute = false
        logger.i(logTag, "Assigning audio mode to: ${audioManager?.mode}")
    }
    private fun desetupBluetoothDevice() {
        // Reset to normal audio mode
        audioManager!!.mode = AudioManager.MODE_NORMAL
        audioManager!!.stopBluetoothSco()
        audioManager!!.isBluetoothScoOn = false
        audioManager!!.isMicrophoneMute = false
        audioManager!!.isSpeakerphoneOn = true // Switch to speaker when no BT
        logger.i(logTag, "[BluetoothManager] Audio routing reset to loudspeaker.")
    }

    private val profileListener = object : BluetoothProfile.ServiceListener {
        private var bluetoothState = BluetoothState.DISCONNECTED
        override fun onServiceConnected(profile: Int, proxy: BluetoothProfile) {
            if (profile == BluetoothProfile.HEADSET) {
                bluetoothHeadset = proxy as BluetoothHeadset
                if(bluetoothHeadset != null && bluetoothHeadset!!.connectedDevices.size != 0) { //Get the first headset, since only 1 headset at a time can be connected anyway
                    setupBluetoothDevice()
                    handleBluetoothStateChange(BluetoothState.CONNECTED)
                    bluetoothChannel.invokeMethod("bluetoothEnabled", true)
                } else if(bluetoothHeadset != null) {
                    bluetoothChannel.invokeMethod("bluetoothEnabled", true)
                } else {
                    Log.e(logTag, "ERROR during onServiceConnected: BluetoothHeadset was null.")
                    logger.i(logTag, "Notifying UI to set toggle to off")
                    bluetoothChannel.invokeMethod("setToggleValue", false)
                    //activateBluetoothSco()
                }
            } else {
                logger.i(logTag, "Service connected but it was not BT. Profile [$profile] \n")
                logger.i(logTag, "Device list: \n")
                proxy.connectedDevices.onEach { bt -> logger.i(logTag, bt.name)  }
            }
        }

        override fun onServiceDisconnected(profile: Int) {
            if (profile == BluetoothProfile.HEADSET) {
                desetupBluetoothDevice()
                bluetoothChannel.invokeMethod("bluetoothEnabled", false)
                bluetoothHeadset = null
                logger.i(logTag, "Bluetooth HFP Headset is disconnected")
                onStop()
                //audioManager?.mode = AudioManager.ROUTE_BLUETOOTH_A2DP
                //logger.i(logTag, "Assigning audio mode to: ${audioManager?.mode}")
                handleBluetoothStateChange(BluetoothState.DISCONNECTED)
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


    /* Handles a change in BT State
    * @dev: If Record Audio is RECORDING note buffers during a BT switch, signify end of note*/
    private fun bluetoothStateChanged(state: BluetoothState) {
        if ((BluetoothState.ERROR == state || BluetoothState.DISCONNECTED == state) && NoteState.makingNote.value == true && NoteState.recorded.value == false) {
            requestStopNote.postValue(true)
            Log.e(logTag, "Recording ended abruptly [$state]: Bluetooth State changed during recording.")
        }
    }
    private fun startObservers() {
        /*============================== BLUETOOTH CHANNEL API ================================*/
        try {
            bluetoothChannel.setMethodCallHandler {
                // Note: this method is invoked on the main thread.
                    call, result ->
                if (call.method == "activateBluetooth") {
                    result.success(activateBluetoothSco())
                }else if(call.method == "isAdapterReady") {
                    result.success(isAdapterReady())
                } else if(call.method == "isHeadsetReady"){
                    result.success(isHeadsetReady())
                } else if(call.method == "isBluetoothHeadsetConnected") {
                    result.success(isBluetoothHeadsetConnected())
                }
                else {
                    logger.i(logTag, "Method not implemented")
                    result.notImplemented()
                }
            }
        } catch (e: UninitializedPropertyAccessException){
            Log.e(logTag, "Bluetooth not initialized..")
        }
    }

}