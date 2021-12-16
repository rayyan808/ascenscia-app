package com.elementa.elementaapp


import android.Manifest
import android.content.ComponentName
import android.content.Intent
import android.content.ServiceConnection
import android.media.*
import android.os.Bundle
import android.os.IBinder
import android.util.Log
import androidx.annotation.NonNull


import com.microsoft.cognitiveservices.speech.*
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import pub.devrel.easypermissions.EasyPermissions
import pub.devrel.easypermissions.PermissionRequest
import kotlinx.coroutines.*







class MainActivity: FlutterActivity(), EasyPermissions.PermissionCallbacks {


    /*============== SERVICE MANAGEMENT ======*/
    var voiceService : VoiceService? = null
    var voiceServiceBound : Boolean = false

    private val logTag = javaClass.simpleName


    /*====================== MAIN ACTIVITY =========================*/

    private fun checkAllPermissions(): Boolean {
        //@TODO: Add Bluetooth Permissions Check
        val perms =
            arrayOf(
                Manifest.permission.BIND_ACCESSIBILITY_SERVICE,
                Manifest.permission.READ_EXTERNAL_STORAGE,
                Manifest.permission.WRITE_EXTERNAL_STORAGE,
                Manifest.permission.MANAGE_EXTERNAL_STORAGE,
                Manifest.permission.ACCESS_WIFI_STATE,
                Manifest.permission.RECORD_AUDIO,
                Manifest.permission.WAKE_LOCK
            )
        if (EasyPermissions.hasPermissions(this, *perms)) {
            notifyClient("Permissions exist!")
            Log.i(logTag, "[MAIN ACTIVITY] Permissions exist")
            return true
        } else {
            notifyClient("Requesting permissions")
            Log.i(logTag, "[MAIN ACTIVITY] Requesting permission...")
            val req: PermissionRequest = PermissionRequest.Builder(this, 69, *perms).build()
            EasyPermissions.requestPermissions(req)
            return false
        }
    }

    /* Passes string value directly to the Flutter notfiyClient function */
    fun notifyClient(message: String) {
        Log.i(logTag, "[MAIN ACTIVITY] NotifyClient($message)")
        this@MainActivity.runOnUiThread(java.lang.Runnable {
            activityChannel.invokeMethod("notifyClient", message)
        })
    }
    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        EasyPermissions.onRequestPermissionsResult(requestCode, permissions, grantResults)
    }

    override fun onPermissionsGranted(requestCode: Int, perms: MutableList<String>) {
        Log.i(logTag,"All permissions granted by user. Code: $requestCode")
    }

    override fun onPermissionsDenied(requestCode: Int, perms: MutableList<String>) {
        Log.i(logTag,"All permissions denied by user. Code: $requestCode")
        //@TODO: Display Error Dialogue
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
    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        /*================= INITIALIZATION ===============*/
        activityChannel =
            MethodChannel(flutterEngine.dartExecutor.binaryMessenger, ACTIVITY_CHANNEL)
        platformChannel =
            MethodChannel(flutterEngine.dartExecutor.binaryMessenger, EXOPLAYER_CHANNEL)
        bluetoothChannel =
            MethodChannel(flutterEngine.dartExecutor.binaryMessenger, BLUETOOTH_CHANNEL)
        exoPlayerChannel =
            MethodChannel(flutterEngine.dartExecutor.binaryMessenger, EXOPLAYER_CHANNEL)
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
        //bindService()
       // noteManager!!.onResume(this.context)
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
        //noteManager!!.onPause(this.context)
    }
    override fun onDestroy() {
        stopService()
        unbindService()
        super.onDestroy()
        Log.i(logTag, "[MAIN ACTIVITY] onDestroy() called. Stopping and Unbinding service..")

        //stopService()
    }
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        Log.i(logTag, "[MAIN ACTIVITY] onCreate() called")
        Log.i(logTag, "[MAIN ACTIVITY] Checking Permissions called")
        //intentRecognizer!!.addAllIntents(intentModel) //@OTOD: Which intent model to use? AppID or model table?
        checkAllPermissions()
       // startObservers()
        noteState.makingNote.postValue(false)
        startService()
        bindService()
    }

}

