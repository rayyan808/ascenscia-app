package com.elementa.elementaapp


import android.Manifest
import android.content.ComponentName
import android.content.Intent
import android.content.ServiceConnection
import android.os.Bundle
import android.os.IBinder
import android.os.PersistableBundle
import android.util.Log
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import pub.devrel.easypermissions.EasyPermissions

class MainActivity: FlutterActivity() {


    /*============== SERVICE MANAGEMENT ======*/
    var voiceService : VoiceService? = null
    var voiceServiceBound : Boolean = false

    private val logTag = javaClass.simpleName
    private val connectionManager : ConnectionManager = ConnectionManager(this.context);
    private val permissionManager : PermissionManager = PermissionManager(this.context, this);
    private var bluetoothManager : BluetoothManager = BluetoothManager()
    /*====================== MAIN ACTIVITY =========================*/



    /* Passes string value directly to the Flutter notfiyClient function */
    fun notifyClient(message: String) {
        Log.i(logTag, "[MAIN ACTIVITY] NotifyClient($message)")
        this@MainActivity.runOnUiThread(java.lang.Runnable {
            activityChannel.invokeMethod("notifyClient", message)
        })
    }


    private fun bindService() {
        Log.i(logTag, "BINDING SERVICE..")
        Intent(this, VoiceService::class.java).also { intent ->
            bindService(intent, serviceConnection, 0) //0 = BIND_AUTO_CREATE
        }
    }

    /**
     * Used to unbind and stop our service class
     */
    private fun unbindService() {
        Log.i(logTag, "UNBINDING SERVICE")
        Intent(this, VoiceService::class.java).also { intent ->
            unbindService(serviceConnection)
        }
    }
    private val serviceConnection = object : ServiceConnection {
        override fun onServiceConnected(className: ComponentName, iBinder: IBinder) {
            Log.i(logTag, "ServiceConnection: connected to service.")
            // We've bound to VoiceService, cast the IBinder and get MyBinder instance
            val binder = iBinder as VoiceService.MyBinder
            voiceService = binder.service
            voiceServiceBound = true
            //getRandomNumberFromService() // return a random number from the service
        }

        override fun onServiceDisconnected(arg0: ComponentName) {
            Log.i(logTag, "ServiceConnection: disconnected from service.")
            voiceServiceBound = false
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        EasyPermissions.onRequestPermissionsResult(requestCode,permissions,grantResults);
    }
    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        /*================= INITIALIZATION ===============*/
        activityChannel =
            MethodChannel(flutterEngine.dartExecutor.binaryMessenger, ACTIVITY_CHANNEL)
        platformChannel =
            MethodChannel(flutterEngine.dartExecutor.binaryMessenger, PLATFORM_CHANNEL)
        bluetoothChannel =
            MethodChannel(flutterEngine.dartExecutor.binaryMessenger, BLUETOOTH_CHANNEL)
        exoPlayerChannel =
            MethodChannel(flutterEngine.dartExecutor.binaryMessenger, EXOPLAYER_CHANNEL)
        mainChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, MAIN_CHANNEL)
    }
    private fun notifyPermissionCheck(res: Boolean){
        if (res) {
            notifyClient("Permissions verified")
        } else {
            notifyClient("Some permissions are not accepted")
        }
    }
    private fun startService(){
        Log.i(logTag, "Starting service...")
        val serviceIntent = Intent(applicationContext, VoiceService::class.java)
        serviceIntent.putExtra("inputExtra", "A message to Voice Service")
        applicationContext.startForegroundService(serviceIntent)

    }

    private fun stopService(){
        Log.i(logTag, "[MAIN ACTIVITY] STOPPING SERVICE...")
        val serviceIntent = Intent(applicationContext, VoiceService::class.java)
        application.stopService(serviceIntent)
    }


    override fun onResume() {
        super.onResume()
        voiceService?.toggleUIAttachement(true)
       if(voiceService?.didModifyExperiment() == true) {
           Log.i(logTag, "[MAIN ACTIVITY] onResume() called: UPDATING UI STATE")
           voiceService?.updateState()
       } else {
           Log.i(logTag, "[MAIN ACTIVITY] onResume() called")
       }
    }

    override fun onPause() {
        super.onPause()
        voiceService?.toggleUIAttachement(false)
        if(!voiceServiceBound) {
            Log.i(logTag, "[MAIN ACTIVITY] onPause() called: Binding Service..")
            bindService()
        } else {

            Log.i(logTag, "[MAIN ACTIVITY] onPause() called")
        }
    }
    override fun onDestroy() {
        stopService()
        unbindService()
        super.onDestroy()
        Log.i(logTag, "[MAIN ACTIVITY] onDestroy() called. Stopping and Unbinding service..")
    }


    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        Log.i(logTag, "[MAIN ACTIVITY] onCreate() called")
        startObservers()
        noteState.makingNote.postValue(false)
        Log.i(logTag, "Creating and Instantiating Bluetooth Manager..")
    }
    private fun startObservers(){
        mainChannel.setMethodCallHandler {
            // Note: this method is invoked on the main thread.
                call, result ->
            if(call.method == "startService"){
                permissionManager.checkBluetoothPermissions() //Check Bluetooth Perms before launching service
                startService()
                bindService()
            } else if(call.method == "startBluetoothManager"){
                result.success(bluetoothManager.configureAdapter(applicationContext));
            }
            else if(call.method == "setNoteCutoff"){
                NOTE_CUTOFF = call.arguments as Int
            }
            else if(call.method == "setGapLimit"){
                GAP_LIMIT = call.arguments as Int
            }
            else if(call.method == "setVADAggressiveness"){
                VAD_AGGRESSION = call.arguments as String
            }
            else if(call.method == "checkAllPermissions") {
                val res = permissionManager.checkAllPermissions()
                notifyPermissionCheck(res)
                result.success(res)
            } else if(call.method == "stopService") {
                stopService()
                unbindService()
            } else if(call.method == "isInternetAvailable"){
                Log.i(logTag, "[Main Activity] Internet Availability..");
                result.success(connectionManager.isOnline())
            } else {
                Log.i(logTag, "Method not implemented")
                result.notImplemented()
            }
        }
    }
}

