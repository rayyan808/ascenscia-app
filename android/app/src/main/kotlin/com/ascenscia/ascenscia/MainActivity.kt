package com.ascenscia.ascenscia

import android.app.ActivityManager
import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothHeadset
import android.content.*
import android.net.Uri
import android.os.Bundle
import android.os.IBinder
import android.provider.Settings
import android.speech.tts.Voice
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import pub.devrel.easypermissions.EasyPermissions


class MainActivity: FlutterActivity() {

    /*============== SERVICE MANAGEMENT ======*/
    var voiceService : VoiceService? = VoiceService.instance
    var voiceServiceBound : Boolean = false
    var voiceAssisantActivated : Boolean = false
    var isRestore: Boolean = false
    private var serviceSetupResult : MethodChannel.Result? = null
    private val logTag = javaClass.simpleName
    private val permissionManager : PermissionManager = PermissionManager(this.context, this)
    private var bluetoothManager : BluetoothManager = BluetoothManager(this.context)
    /*====================== METHOD CHANNELS =========================*/
    lateinit var voiceChannel: MethodChannel
    lateinit var audioChannel: MethodChannel
    lateinit var uiChannel: MethodChannel
    lateinit var protocolChannel: MethodChannel
    lateinit var tableChannel: MethodChannel
    lateinit var platformChannel: MethodChannel


    /* Passes string value directly to the Flutter notfiyClient function */
    fun notifyClient(message: String) {
        logger.i(logTag, "[MAIN ACTIVITY] NotifyClient($message)")
        this@MainActivity.runOnUiThread {
            voiceChannel.invokeMethod("notifyClient", message)
        }
    }


    private fun bindService() {
        if(!voiceServiceBound) {
            logger.i(logTag, "BINDING SERVICE..")
                applicationContext.bindService(
                    Intent(
                        applicationContext,
                        VoiceService::class.java
                    ), serviceConnection, BIND_AUTO_CREATE
                )
         //   }
        } else {
            logger.i(logTag, "Voice Service is Bound, initializing only..")
            initializeService()
        }
    }

    /**
     * Used to unbind and stop our service class
     */
    private fun safeUnbindService() {
        if (voiceServiceBound) {
            try {
                unbindService(serviceConnection)
                voiceServiceBound = false
                logger.i(logTag, "Service unbound successfully.")
            } catch (e: IllegalArgumentException) {
                logger.e(logTag, "Service not registered: ${e.message}")
            }
        } else {
            logger.e(logTag, "Attempted to unbind a service that was not bound.")
        }
    }
    private fun initializeService(){
        voiceService!!.initializeMethodChannels(
            voiceChannel,
            protocolChannel,
            tableChannel,
            uiChannel
        )
        voiceService!!.setupAudioChain(bluetoothManager, audioChannel)
        voiceService!!.toggleUIAttachement(true)
        logger.i(logTag, "Android Voice Service started!")
        serviceSetupResult?.success(true)
    }
    private val serviceConnection = object : ServiceConnection {
        override fun onServiceConnected(className: ComponentName, iBinder: IBinder) {
            logger.i(logTag, "ServiceConnection: connected to service.")
            // We've bound to VoiceService, cast the IBinder and get MyBinder instance
            voiceServiceBound = true
            val binder = iBinder as VoiceService.MyBinder
            voiceService = binder.service;
            initializeService()
        }

        override fun onServiceDisconnected(arg0: ComponentName) {
            logger.i(logTag, "ServiceConnection: disconnected from service.")
            VoiceService.isRunning = false
            voiceServiceBound = false
            voiceAssisantActivated = false
        }

        override fun onNullBinding(name: ComponentName?) {
            super.onNullBinding(name)
            logger.e(logTag, "ServiceConnection: onBind returned null (no Binding)")
            throw Throwable("$name.toString() : On NULL BINDING");
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        EasyPermissions.onRequestPermissionsResult(requestCode,permissions,grantResults)
    }
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        /*================= INITIALIZATION ===============*/
        voiceChannel =
            MethodChannel(flutterEngine.dartExecutor.binaryMessenger, VOICE_CHANNEL)
        uiChannel =
            MethodChannel(flutterEngine.dartExecutor.binaryMessenger, UI_CHANNEL)
        protocolChannel =
            MethodChannel(flutterEngine.dartExecutor.binaryMessenger, PROTOCOL_CHANNEL)
        tableChannel =
            MethodChannel(flutterEngine.dartExecutor.binaryMessenger, TABLE_CHANNEL)
        platformChannel =
            MethodChannel(flutterEngine.dartExecutor.binaryMessenger, PLATFORM_CHANNEL)
        bluetoothChannel =
            MethodChannel(flutterEngine.dartExecutor.binaryMessenger, BLUETOOTH_CHANNEL)
        audioChannel =
            MethodChannel(flutterEngine.dartExecutor.binaryMessenger, AUDIO_CHANNEL)

        logger.i(logTag, "Flutter Engine Configured")
        startObservers()
    }
    private fun notifyPermissionCheck(res: Boolean){
        if (res) {
            notifyClient("Permissions verified")
        } else {
            notifyClient("Some permissions are not accepted")
        }
    }
    private fun startService(){
        if(!voiceAssisantActivated) {
            logger.i(logTag, "Starting service...")
            val serviceIntent = Intent(applicationContext, VoiceService::class.java)
            serviceIntent.putExtra("inputExtra", "A message to Voice Service")
            runOnUiThread {
                applicationContext.startForegroundService(serviceIntent)
            }
            voiceAssisantActivated = true
        }
    }

    private fun stopService(){
        if(VoiceService.isRunning) {
            logger.i(logTag, "[MAIN ACTIVITY] STOPPING SERVICE...")
            val serviceIntent = Intent(applicationContext, VoiceService::class.java)
            application.stopService(serviceIntent)

        }
    }


    override fun onResume() {
        super.onResume()
        //voiceService?.awaitingMicrophoneStreamReboot = false
        if(voiceService != null) {
            voiceService!!.toggleUIAttachement(true)
        } else {
           logger.i(logTag, "[MAIN ACTIVITY] onResume() called")
       }
    }

    override fun onPause() {
        super.onPause()
        if(voiceServiceBound && voiceService != null){
            voiceService!!.toggleUIAttachement(false)
            logger.i(logTag, "User entering background mode..")
            voiceService!!.awaitingMicrophoneStreamReboot = true
        }
    }
    private fun shutdownService(){
        voiceService?.let {
            if (VoiceService.isRunning) {
                it.stopVoiceAssisant()
                logger.i(logTag, "Voice service stopped from activity.")
            }
        }
    }
    override fun onStop() {
        safeUnbindService()
        super.onStop()
    }
    override fun onStart(){
        super.onStart()
        if (VoiceService.isRunning && !voiceServiceBound) {
            logger.i(logTag, "Service is running but not bound; binding now.")
            bindService()
        } else if (!VoiceService.isRunning) {
            logger.e(logTag, "Service is not running; cannot bind.")
        }
    }
    override fun onDestroy() {
        unregisterReceiver(bluetoothManager)
        voiceService!!.onDestroy()
        safeUnbindService()
        shutdownService()
        super.onDestroy()
    }


    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        logger.i(logTag, "[MAIN ACTIVITY] onCreate() called")
    }
    private fun navigateToAccessability(){
        runOnUiThread {
            startActivity(Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS))
        }
    }

    private fun isServiceRunning(serviceClass: Class<*>): Boolean {
        val activityManager = getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
        for (service in activityManager.getRunningServices(Int.MAX_VALUE)) {
            if (serviceClass.name == service.service.className) {
                return true
            }
        }
        return false
    }

    private fun startObservers(){

        platformChannel.setMethodCallHandler {
            // Note: this method is invoked on the main thread.
                call, result ->
            if(call.method == "startService"){
                serviceSetupResult = result
                if(isRestore){
                    logger.e(logTag, "[MAIN ACTIVITY] Binding with previous service")
                    bindService()
                } else {
                    try {
                        startActivity(
                            Intent(
                                Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS, Uri.parse(
                                    "package:$packageName"
                                )
                            )
                        )
                        permissionManager.checkBluetoothPermissions() //Check Bluetooth Perms before launching service
                        startService()
                        bindService()
                    } catch (e: Throwable){
                        logger.e(logTag, e.toString())
                        result.success(false)
                    }
                }


            } else if(call.method == "startTableMode"){
                val args = call.arguments as? Map<String, Any>
                val luisAppID = args?.get("luisAppID") as? String
                logger.i(logTag, "[Platform Method Handler] Calling Start Pipeline with $luisAppID")
                voiceService!!.startPipeline(
                    result,
                    luisAppID!!,
                    voiceService!!::beepFinishedPlaying_TableMode,
                    voiceService!!::synthesisCompletedEventHandler_TableMode,
                    voiceService!!::handleIntentSpeechRecognized_TableMode
                )
                voiceService!!.voiceAssistantMode = "tableMode"
            } else if(call.method == "stopTableMode"){
                result.success(voiceService!!.stopPipeline())
            } else if(call.method == "startProtocolMode") {
                val args = call.arguments as? Map<String, Any>
                val luisAppID = args?.get("luisAppID") as? String
                voiceService!!.startPipeline(
                    result,
                    luisAppID!!,
                    voiceService!!::beepFinishedPlaying_ProtocolMode ,
                    voiceService!!::synthesisCompletedEventHandler_ProtocolMode,
                    voiceService!!::handleIntentSpeechRecognized_ProtocolMode
                )
                voiceService!!.voiceAssistantMode = "protocolMode"
            }
            else if(call.method == "stopProtocolMode"){
                result.success(voiceService!!.stopPipeline())
            }
            else if(call.method == "startBluetoothManager"){
                logger.i(logTag, "Flutter invoked startBluetoothManager")
                result.success(bluetoothManager.configureAdapter(applicationContext))
            }
            else if(call.method == "cancelWakeword"){
                voiceService!!.cancelWakeword(result)
            }
            else if(call.method == "redirectToBluetoothSettings"){
                startActivity( Intent(android.provider.Settings.ACTION_BLUETOOTH_SETTINGS));
            }
            else if(call.method == "isInternetAvailable"){
                IS_INTERNET_AVAILABLE = call.arguments as Boolean
            }
            else if(call.method == "setNoteCutoff"){
                NOTE_CUTOFF = call.arguments as Int
            }
            else if(call.method == "setGapLimit"){
                GAP_LIMIT = call.arguments as Int
            }
            else if(call.method == "setBTProfile"){
                val newProfile = call.arguments as String
                logger.i(logTag, "SETBTPROFILE ==> $newProfile")
                BLUETOOTH_MIC_PROFILE = BLUETOOTH_MIC_PROFILE_MAP[newProfile]!!
            }
            else if(call.method == "setVADAggressiveness"){
                VAD_AGGRESSION = call.arguments as String
            }
            else if(call.method == "checkAllPermissions") {
                val res = permissionManager.checkAllPermissions()
                notifyPermissionCheck(res)
                result.success(res)
            } else if(call.method == "stopService") {
                voiceAssisantActivated = false
                stopService()
                safeUnbindService()
            } else {
                logger.i(logTag, "Method not implemented")
                result.notImplemented()
            }
        }
        /*============ Broadcast Recievers ======*/
        var bluetoothFilters : IntentFilter = IntentFilter(BluetoothAdapter.ACTION_CONNECTION_STATE_CHANGED)
        bluetoothFilters.addAction(BluetoothAdapter.ACTION_STATE_CHANGED)
        bluetoothFilters.addAction(BluetoothHeadset.ACTION_AUDIO_STATE_CHANGED)
        bluetoothFilters.addAction(BluetoothDevice.ACTION_ACL_CONNECTED)
        registerReceiver(bluetoothManager, bluetoothFilters)
    }

    override fun onSaveInstanceState(outState: Bundle) {
        super.onSaveInstanceState(outState)

        isRestore = true
        outState.putBoolean("isRestore", isRestore)
    }

    override fun onRestoreInstanceState(savedInstanceState: Bundle) {
        super.onRestoreInstanceState(savedInstanceState)
        isRestore = savedInstanceState.getBoolean("isRestore")
    }

}

