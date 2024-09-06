package com.ascenscia.ascenscia

import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothHeadset
import android.content.*
import android.net.Uri
import android.os.Bundle
import android.os.IBinder
import android.os.PersistableBundle
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.plugin.common.MethodChannel
import pub.devrel.easypermissions.EasyPermissions

class MainActivity: FlutterActivity() {

    /*============== SERVICE MANAGEMENT ======*/
    private var flutterEngineID: String? = null
    var voiceService : VoiceService? = null
    var voiceServiceBound : Boolean = false
    var voiceAssisantActivated : Boolean = false
    private lateinit var serviceSetupResult : MethodChannel.Result;
    private val logTag = javaClass.simpleName
    private val permissionManager : PermissionManager = PermissionManager(this.context, this)
    private var bluetoothManager : BluetoothManager = BluetoothManager(this.context)
    /*====================== METHOD CHANNELS =========================*/
    lateinit var voiceChannel: MethodChannel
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
            Intent(this, VoiceService::class.java).also { intent ->
                this.bindService(intent, serviceConnection, BIND_AUTO_CREATE) //0 = BIND_AUTO_CREATE
            }
        } else {
            logger.e(logTag, "INFO: Service is already binded, skipping..")
            serviceSetupResult.success(true)
        }
    }

    /**
     * Used to unbind and stop our service class
     */
    private fun unbindService() {
        if(voiceServiceBound) {
            logger.i(logTag, "UNBINDING SERVICE")
            Intent(this, VoiceService::class.java).also { intent ->

                unbindService(serviceConnection)
            }
        } else {
            logger.e(logTag, "ERROR: Attempting to unbind a bounded service")
        }
    }
    private val serviceConnection = object : ServiceConnection {
        override fun onServiceConnected(className: ComponentName, iBinder: IBinder) {
            logger.i(logTag, "ServiceConnection: connected to service.")
            // We've bound to VoiceService, cast the IBinder and get MyBinder instance
            val binder = iBinder as VoiceService.MyBinder
            voiceService = binder.service;
            voiceServiceBound = true
            if(voiceService != null) {
                logger.i(logTag, "Android Voice Service started!")
                voiceServiceBound = true
                serviceSetupResult.success(true)
                voiceService!!.initializeMethodChannels(voiceChannel, protocolChannel, tableChannel, uiChannel)
            } else {
                logger.i(logTag, "Android Voice Service startup failure!")
                voiceServiceBound = false //Zombie instance was still running and we couldn't latch
                serviceSetupResult.error("N-S","Service was null (Couldn't bind properly)","");
            }
        }

        override fun onServiceDisconnected(arg0: ComponentName) {
            logger.i(logTag, "ServiceConnection: disconnected from service.")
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

    private fun initializeFlutterMethodChannels(){
        logger.i(logTag, "Initializing Flutter Method Channels...")
        voiceChannel =
            MethodChannel(flutterEngine!!.dartExecutor.binaryMessenger, VOICE_CHANNEL)
        uiChannel =
            MethodChannel(flutterEngine!!.dartExecutor.binaryMessenger, UI_CHANNEL)
        protocolChannel =
            MethodChannel(flutterEngine!!.dartExecutor.binaryMessenger, PROTOCOL_CHANNEL)
        tableChannel =
            MethodChannel(flutterEngine!!.dartExecutor.binaryMessenger, TABLE_CHANNEL)
        platformChannel =
            MethodChannel(flutterEngine!!.dartExecutor.binaryMessenger, PLATFORM_CHANNEL)
        bluetoothChannel =
            MethodChannel(flutterEngine!!.dartExecutor.binaryMessenger, BLUETOOTH_CHANNEL)
        audioChannel =
            MethodChannel(flutterEngine!!.dartExecutor.binaryMessenger, EXOPLAYER_CHANNEL)

        startObservers()
        if(voiceService != null) {
            logger.i(logTag, "[initializeFlutterMethodChannels] Voice Service was not null");
        } else {
            startService()
        }
    }
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        //Store the flutterEngineID
        flutterEngineID = flutterEngine.dartExecutor.isolateServiceId
        //Store this Flutter Engine to the FlutterEngineCache with associated ID
        if(flutterEngineID != null){
            logger.i(logTag, "[configureFlutterEngine] Storing flutterEngineID..")
            FlutterEngineCache.getInstance().put(flutterEngineID!!, flutterEngine)
        }
        initializeFlutterMethodChannels()
        logger.i(logTag, "Flutter Engine Configured")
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
        if(voiceAssisantActivated) {
            logger.i(logTag, "[MAIN ACTIVITY] STOPPING SERVICE...")
            val serviceIntent = Intent(applicationContext, VoiceService::class.java)
            application.stopService(serviceIntent)
        }
    }


    override fun onResume() {
        super.onResume()
        platformChannel.invokeMethod("OS_LIFECYCLE_RESUME", null)
        //voiceService?.awaitingMicrophoneStreamReboot = false
        if(voiceServiceBound) {
            voiceService!!.toggleUIAttachement(true)
        } else {
           logger.i(logTag, "[MAIN ACTIVITY] onResume() called")
       }
    }

    override fun onPause() {
        super.onPause()
        if(voiceServiceBound){
            voiceService!!.toggleUIAttachement(false)
            logger.i(logTag, "User entering background mode..")
            voiceService!!.awaitingMicrophoneStreamReboot = true
        }
    }

    override fun onStart() {
        platformChannel.invokeMethod("OS_LIFECYCLE_START", null)
        super.onStart()
    }
    override fun onStop() {
        com.ascenscia.ascenscia.runOnUiThread {
            platformChannel.invokeMethod("OS_LIFECYCLE_STOP", null)
        }
        super.onStop()
    }
    override fun onDestroy() {
        logger.i(logTag, "[MAIN ACTIVITY] onDestroy() called")
        unregisterReceiver(bluetoothManager)
        bluetoothManager.onStop()
        if(voiceServiceBound) {
            voiceService!!.stopVoiceAssisant();
            voiceAssisantActivated = false
            stopService()
            unbindService()
            logger.i(logTag, "[MAIN ACTIVITY] onDestroy() called. Destroyed Voice Service Accessability")
        }
        super.onDestroy()
    }

    override fun onRestoreInstanceState(
        savedInstanceState: Bundle?,
        persistentState: PersistableBundle?
    ) {
        //Call a function on VoiceService which will restore our methodChannels??
        //And assign the handlers

        logger.i(logTag, "[MAIN ACTIVITY] OnRestoreInstanceState called!")
        com.ascenscia.ascenscia.runOnUiThread {
            platformChannel.invokeMethod("OS_RESTORE_STATE", null)
        }
        flutterEngineID = savedInstanceState?.getString("flutter_engine_id")
        if(flutterEngineID != null){
            logger.i(logTag, "[onRestoreInstance] Using flutterEngineID to restore from Engine Cache..")
            val flutterEngine = FlutterEngineCache.getInstance().get(flutterEngineID!!)
            configureFlutterEngine(flutterEngine!!)
        }
        super.onRestoreInstanceState(savedInstanceState, persistentState)
    }
    override fun onSaveInstanceState(outState: Bundle) {
        super.onSaveInstanceState(outState)
        //Call a function on VoiceService which will store our methodChannels??
        logger.i(logTag, "[MAIN ACTIVITY] onSaveInstanceState called!")
        logger.i(logTag, "[onSaveInstanceState] Storing Flutter Engine ID...")
        outState.putString("flutter_engine_id", flutterEngineID)
        com.ascenscia.ascenscia.runOnUiThread {
            platformChannel.invokeMethod("OS_SAVE_STATE", null)
        }

    }
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        logger.i(logTag, "[MAIN ACTIVITY] onCreate() called")
        if (savedInstanceState != null) {
            logger.i(logTag, "[onCreate] Previous Bundle found, restoring Flutter Engine ID..")
            flutterEngineID = savedInstanceState.getString("flutter_engine_id")
        }

        platformChannel.invokeMethod("OS_LIFECYCLE_CREATED", null)

        NoteState.makingNote.postValue(false)
    }
    private fun navigateToAccessability(){
        runOnUiThread {
            startActivity(Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS));
        }
    }
    private fun startObservers(){

        platformChannel.setMethodCallHandler {
            // Note: this method is invoked on the main thread.
                call, result ->
            if(call.method == "startService"){
                logger.i(logTag, "[Platform Native] Starting Voice Service..")
                try {
                    serviceSetupResult = result;
                    voiceAssisantActivated = true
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
                result.success(true)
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
                unbindService()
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

}

