package com.elementa.elementaapp

import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothHeadset
import android.bluetooth.BluetoothProfile
import android.content.Context.AUDIO_SERVICE
import android.media.AudioManager
import android.content.Context
import android.util.Log
class BluetoothManager {
    private val logTag = javaClass.simpleName
    private var audioManager: AudioManager? = null //Microphone manager
    /*============ COMPANION OBJECT FOR SINGULARITY =============*/
    companion object {
        private const val CONFIGS_GO_HERE = "someUserSettings"
        val instance:BluetoothManager by lazy (mode = LazyThreadSafetyMode.SYNCHRONIZED){
            BluetoothManager()
        }
    }
    fun onCreate(ctx: Context){
        try {
            audioManager = ctx.getSystemService(AUDIO_SERVICE) as AudioManager?
            bluetoothAdapter = BluetoothAdapter.getDefaultAdapter()
            bluetoothAdapter.getProfileProxy(ctx, profileListener, BluetoothProfile.HEADSET)
        } catch (e : Throwable) {
            Log.i(logTag, "User bluetooth adapter could not be reached.");
        }
    }
    fun onStop(){
        bluetoothAdapter.closeProfileProxy(BluetoothProfile.HEADSET, bluetoothHeadset)
    }

    /*============================== BLUETOOTH OBJECT ===================================*/
    var bluetoothHeadset: BluetoothHeadset? = null

    // Get the default adapter
    private var bluetoothAdapter: BluetoothAdapter = BluetoothAdapter.getDefaultAdapter() //@TODO: throwable on device not found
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
                    audioManager?.mode = AudioManager.MODE_IN_COMMUNICATION

                    Log.i(logTag, "Assigning audio mode to: ${audioManager?.mode}")
                    handleBluetoothStateChange(BluetoothState.CONNECTED)
                } else {
                    Log.e(logTag, "ERROR during onServiceConnected: BluetoothHeadset was null.")
                    Log.i(logTag, "Attempting to Connect via SCO..")
                    activateBluetoothSco()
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
    /* Handles a change in BT State
    * @dev: If Record Audio is RECORDING note buffers during a BT switch, signify end of note*/
    private fun bluetoothStateChanged(state: BluetoothState) {
        Log.i(logTag, "Bluetooth state changed to:$state")
        if ((BluetoothState.ERROR == state || BluetoothState.DISCONNECTED == state) && noteState.makingNote.value == true && noteState.recorded.value == false) {
            requestStopNote.postValue(true)
            Log.e(logTag, "Recording ended abruptly [$state]: Bluetooth State changed during recording.")
        }
    }
}