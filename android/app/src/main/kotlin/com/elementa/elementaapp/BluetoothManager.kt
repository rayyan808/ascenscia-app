package com.elementa.elementaapp

import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothHeadset
import android.bluetooth.BluetoothProfile
import android.content.BroadcastReceiver
import android.content.ContentProvider
import android.content.Context.AUDIO_SERVICE
import android.media.AudioManager
import android.content.Context
import android.content.Intent
import android.util.Log
import androidx.lifecycle.Observer
class BluetoothManager : BroadcastReceiver() {
    /*==================== BLUETOOTH COMMUNICATION MANAGER ==============*/
    /*======================== ALLOWS BACKWARDS COMPATIBILITY ===========*/
    override fun onReceive(context: Context, intent: Intent) {
        val intentAction = intent.action ?: return
        // only interested in BT connection state regardless of other STATE_CHANGED
        when(intent.action) {
            BluetoothAdapter.ACTION_DISCOVERY_STARTED -> {
                Log.i(logTag, "Device discovery started, show loading indicator");
            }
            BluetoothAdapter.ACTION_DISCOVERY_FINISHED -> {
                Log.i(logTag, "unregister receiver and hide loading indicator");
            }
            BluetoothDevice.ACTION_FOUND -> {
                Log.i(logTag, "Discovery has found a device. Get the BluetoothDevice");
                // object and its info from the Intent.
                val device: BluetoothDevice? =
                    intent.getParcelableExtra(BluetoothDevice.EXTRA_DEVICE)
                Log.i(logTag, "Device found: ${device?.name}")
                // Add device to a set or list
                // Note: You may get one device multiple times in this broadcast event
                // make sure you don't show the same device multiple times in the UI
            }
            BluetoothAdapter.ACTION_CONNECTION_STATE_CHANGED -> {
                when(intent.getIntExtra(BluetoothAdapter.EXTRA_CONNECTION_STATE, -1)) {
                    BluetoothAdapter.STATE_CONNECTED -> {
                        //Notify Bluetooth Suite of connection
                        Log.i(logTag, "[BROADCAST RECEIVER] Bluetooth CONNECTED.")
                    }
                    BluetoothAdapter.STATE_DISCONNECTED -> {
                        //Notify Flutter UI to flip Toggle to
                        Log.i(logTag, "[BROADCAST RECEIVER] Bluetooth DISCONNECTED.")
                    }
                    BluetoothAdapter.STATE_OFF -> {
                        //Notify Flutter UI to disable BT Toggle
                        Log.i(logTag, "[BROADCAST RECEIVER] Bluetooth TURNED OFF.");
                    }
                    BluetoothAdapter.STATE_ON -> {
                        //Notify Flutter UI to enable BT Toggle
                        Log.i(logTag, "[BROADCAST RECEIVER] Bluetooth TURNED ON.");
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
            Log.i(logTag, "User bluetooth adapter could not be reached.");
        } finally {
            return isAdapterReady();
        }

    }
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
    /* Exposes the bluetoothAdapter status to outside components */
    fun isAdapterReady() : Boolean {
        return bluetoothAdapter != null
    }
    /* Exposes the bluetoothHeadset status to outside components */
    fun isHeadsetReady() : Boolean {
        return bluetoothHeadset != null
    }

    private val profileListener = object : BluetoothProfile.ServiceListener {
        private var bluetoothState = BluetoothState.DISCONNECTED
        override fun onServiceConnected(profile: Int, proxy: BluetoothProfile) {
            if (profile == BluetoothProfile.HEADSET) {
                bluetoothChannel.invokeMethod("bluetoothEnabled", true)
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
                    audioManager?.mode = AudioManager.MODE_IN_COMMUNICATION

                    Log.i(logTag, "Assigning audio mode to: ${audioManager?.mode}")
                    handleBluetoothStateChange(BluetoothState.CONNECTED)
                } else {
                    Log.e(logTag, "ERROR during onServiceConnected: BluetoothHeadset was null.")
                    Log.i(logTag, "Notifying UI to set toggle to off")
                    bluetoothChannel.invokeMethod("setToggleValue", false)
                    //activateBluetoothSco()
                }
            } else {
                Log.i(logTag, "Service connected but it was not BT. Profile [$profile] \n")
                Log.i(logTag, "Device list: \n")
                proxy.connectedDevices.onEach { bt -> Log.i(logTag, bt.name)  }
            }
        }

        override fun onServiceDisconnected(profile: Int) {
            if (profile == BluetoothProfile.HEADSET) {
                bluetoothChannel.invokeMethod("bluetoothEnabled", false)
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
    /*=========================================== BLUETOOTH MANAGEMENT ===========================================*/


    /* Handles a change in BT State
    * @dev: If Record Audio is RECORDING note buffers during a BT switch, signify end of note*/
    private fun bluetoothStateChanged(state: BluetoothState) {
        Log.i(logTag, "Bluetooth state changed to:$state")
        if ((BluetoothState.ERROR == state || BluetoothState.DISCONNECTED == state) && noteState.makingNote.value == true && noteState.recorded.value == false) {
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
                } else {
                    Log.i(logTag, "Method not implemented")
                    result.notImplemented()
                }
            }
        } catch (e: UninitializedPropertyAccessException){
            Log.e(logTag, "Bluetooth not initialized..")
        }
        val bluetoothObserver = Observer<String?> { new ->
            run {
                Log.i(logTag, "BluetoothState Change: $new")
                bluetoothChannel.invokeMethod("status", new)
            }
        }
        bluetoothStateObject.bluetoothStatus.observeForever(bluetoothObserver)
    }
}