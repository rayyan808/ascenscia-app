package com.elementa.elementaapp

import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothHeadset
import android.content.*
import android.net.Uri
import android.os.Bundle
import android.os.IBinder
import android.provider.Settings
import android.text.TextUtils
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import pub.devrel.easypermissions.EasyPermissions

class MainActivity: FlutterActivity() {

    /*============== SERVICE MANAGEMENT ======*/
    var voiceService : VoiceService? = null
    var voiceServiceBound : Boolean = false
    var voiceAssisantActivated : Boolean = false
    var accessibilityEnabled = 0
    private val logTag = javaClass.simpleName
    private val connectionManager : ConnectionManager = ConnectionManager(this.context)
    private val permissionManager : PermissionManager = PermissionManager(this.context, this)
    private var bluetoothManager : BluetoothManager = BluetoothManager(this.context)
    private var audioEngine : AudioEngine? = null
    /*====================== MAIN ACTIVITY =========================*/



    /* Passes string value directly to the Flutter notfiyClient function */
    fun notifyClient(message: String) {
        logger.i(logTag, "[MAIN ACTIVITY] NotifyClient($message)")
        this@MainActivity.runOnUiThread( {
            activityChannel.invokeMethod("notifyClient", message)
        })
    }


    private fun bindService() {
        if(!voiceServiceBound) {
            logger.i(logTag, "BINDING SERVICE..")
            Intent(this, VoiceService::class.java).also { intent ->
                this.bindService(intent, serviceConnection, BIND_AUTO_CREATE) //0 = BIND_AUTO_CREATE
            }
        } else {
            logger.e(logTag, "ERROR: Attempting to bind a bounded service")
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
            voiceService = VoiceService.getSharedInstance();
            /*val binder = iBinder as VoiceService.MyBinder
            voiceService =iBinder.instance*/
            if(voiceService != null) {
                logger.i(logTag, "Bound to accessability service...pushing AudioEngine")
                voiceServiceBound = true
                voiceService!!.initializeAudioEngine(audioEngine!!)
            } else {
                logger.i(logTag, "ACCESSABILITY SERVICE WAS NULL!")
                voiceServiceBound = false //Zombie instance was still running and we couldn't latch
                navigateToAccessability()
            }
            //getRandomNumberFromService() // return a random number from the service
        }

        override fun onServiceDisconnected(arg0: ComponentName) {
            logger.i(logTag, "ServiceConnection: disconnected from service.")
            voiceServiceBound = false
            voiceAssisantActivated = false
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
        audioEngine = AudioEngine()
        mainChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, MAIN_CHANNEL)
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
        if(voiceAssisantActivated) {
            logger.i(logTag, "[MAIN ACTIVITY] STOPPING SERVICE...")
            val serviceIntent = Intent(applicationContext, VoiceService::class.java)
            application.stopService(serviceIntent)
        }
    }


    override fun onResume() {
        super.onResume()
        //voiceService?.awaitingMicrophoneStreamReboot = false
        if(voiceServiceBound) {
            voiceService!!.toggleUIAttachement(true)
            if (voiceService!!.didModifyExperiment() == true) {
                logger.i(logTag, "[MAIN ACTIVITY] onResume() called: UPDATING UI STATE")
                voiceService!!.updateUI()
            }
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
    override fun onDestroy() {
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


    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        logger.i(logTag, "[MAIN ACTIVITY] onCreate() called")
        NoteState.makingNote.postValue(false)
        logger.i(logTag, "Creating and Instantiating Bluetooth Manager..")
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
            if(call.method == "checkAccessibilityPermission"){
                result.success(isAccessibilitySettingsOn(applicationContext))
            } else if(call.method == "navigateToAccessibility") {
               navigateToAccessability()
            }
            else if(call.method == "startService"){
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
            } else if(call.method == "startBluetoothManager"){
                logger.i(logTag, "Flutter invoked startBluetoothManager")
                result.success(bluetoothManager.configureAdapter(applicationContext))
            }
            else if(call.method == "redirectToBluetoothSettings"){
                startActivity( Intent(android.provider.Settings.ACTION_BLUETOOTH_SETTINGS));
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
            } else if(call.method == "isInternetAvailable"){
                logger.i(logTag, "[Main Activity] Internet Availability..")
                result.success(connectionManager.isOnline())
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

    // To check if service is enabled
    private fun isAccessibilitySettingsOn(mContext: Context): Boolean {
        val service = packageName + "/" + VoiceService::class.java.canonicalName
        try {
            accessibilityEnabled = Settings.Secure.getInt(
                mContext.applicationContext.contentResolver,
                Settings.Secure.ACCESSIBILITY_ENABLED
            )
            logger.i(logTag, "accessibilityEnabled = $accessibilityEnabled")
        } catch (e: Settings.SettingNotFoundException) {
            logger.i(logTag, "Error finding setting, default accessibility to not found: ")
        }
        if (accessibilityEnabled == 1) {
            logger.i(logTag, "***ACCESSIBILITY IS ENABLED***")
            val settingValue: String = Settings.Secure.getString(
                mContext.applicationContext.contentResolver,
                Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES
            )
            if (settingValue != null) {
                val mStringColonSplitter: TextUtils.SimpleStringSplitter =
                    TextUtils.SimpleStringSplitter(':')
                mStringColonSplitter.setString(settingValue)
                while (mStringColonSplitter.hasNext()) {
                    val accessibilityService: String = mStringColonSplitter.next()
                    logger.i(logTag, "-------------- > accessibilityService :: $accessibilityService $service")
                    if (accessibilityService.equals(service, ignoreCase = true)) {
                        logger.i(logTag, "We've found the correct setting - accessibility is switched on!")
                        return true
                    }
                }
            }
        } else {
            logger.i(logTag, "***ACCESSIBILITY IS DISABLED***")
        }
        return false
    }
}

