package com.elementa.elementa

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.os.Bundle
import android.util.Log
import androidx.annotation.NonNull
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.spokestack.spokestack.BuildConfig
import io.spokestack.spokestack.SpeechContext
import io.spokestack.spokestack.Spokestack
import io.spokestack.spokestack.SpokestackAdapter
import io.spokestack.spokestack.nlu.NLUResult
import io.spokestack.spokestack.tts.SynthesisRequest
import java.io.File
import java.io.FileOutputStream

private const val PREF_NAME = "AppPrefs"
private const val versionKey = "versionCode"
private const val nonexistent = -1
class MainActivity: FlutterActivity() {
    private val CHANNEL = "elementa.api/spokestack"
    private val logTag = javaClass.simpleName
    private val audioPermission = 1337
    private lateinit var spokestack: Spokestack
    private val listener: SpokestackAdapter = SpokestackListener()
    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler {
            // Note: this method is invoked on the main thread.
            call, result ->
            if (call.method == "iniSpokestack") {
                     spokestack = buildSpokestack();
               spokestack.start();
                     result.success("spokestack_built")
                // SUCCESS: result.success(batteryLevel)
                //SUCCESS: result.error("UNAVAILABLE", "Battery level not available.", null)
            } else {
                result.notImplemented()
            }
        }
        //You should now be able to run the app on Android.If using the Android Emulator, set the battery level in the Extended Controls panel accessible from the … button in the toolbar.
    }
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Spokestack setup
        spokestack = buildSpokestack()
        checkMicPermission()
        if (checkMicPermission()) {
            spokestack.start()
        }
    }
    private fun checkForModels() {
        if (!modelsCached()) {
            decompressModels()
        } else {
            val currentVersionCode = 19421//BuildConfig.VERSION_CODE
            val prefs = getSharedPreferences(PREF_NAME, Context.MODE_PRIVATE)
            val savedVersionCode = prefs.getInt(versionKey, nonexistent)
            if (currentVersionCode != savedVersionCode) {
                decompressModels()

                // Update the shared preferences with the current version code
                prefs.edit().putInt(versionKey, currentVersionCode).apply()
            }
        }
    }
    private fun modelsCached(): Boolean {
        // We'll use the presence of one of the wakeword models as a proxy for everything being
        // decompressed since we do it all in the same step. You may wish to be more thorough.
        val filterName = "filter.tflite"
        val filterFile = File("$cacheDir/$filterName")
        return filterFile.exists()
    }

    private fun decompressModels() {
        listOf(
                "detect.tflite",
                "encode.tflite",
                "filter.tflite",
                "nlu.tflite",
                "nlu.json",
                "vocab.txt"
        ).forEach(::cacheAsset)
    }
    private fun cacheAsset(fileName: String) {
        val cachedFile = File("$cacheDir/$fileName")
        val inputStream = assets.open(fileName)
        val size = inputStream.available()
        val buffer = ByteArray(size)
        inputStream.read(buffer)
        inputStream.close()
        val fos = FileOutputStream(cachedFile)
        fos.write(buffer)
        fos.close()
    }
    private fun checkMicPermission(): Boolean {
        // On API levels >= 23, users can revoke permissions at any time, and API levels >= 26
        // require the RECORD_AUDIO permission to be requested at runtime, so we'll need
        // to verify it on launch
        val recordPerm = Manifest.permission.RECORD_AUDIO
        val granted = PackageManager.PERMISSION_GRANTED
        if (ContextCompat.checkSelfPermission(this, recordPerm) == granted) {
            return true
        }
        ActivityCompat.requestPermissions(this, arrayOf(recordPerm), audioPermission)
        return false
    }

    override fun onRequestPermissionsResult(
            requestCode: Int,
            permissions: Array<out String>,
            grantResults: IntArray
    ) {
        val granted = PackageManager.PERMISSION_GRANTED
        // respond to the permission request's asynchronous result
        when (requestCode) {
            audioPermission -> {
                if (grantResults.isNotEmpty() && grantResults[0] == granted) {
                    // if you request permissions when, e.g., a microphone button is tapped, you
                    // may wish to call `activate()` here instead of `start()`
                    spokestack.start()
                } else {
                    Log.w(logTag, "ELEMENTA: Record permission not granted; voice control disabled!")
                }
                return
            }
            else -> {
                // do nothing
            }
        }
    }
    private fun buildSpokestack(): Spokestack {
        checkForModels()
        return Spokestack.Builder()
                .withPipelineProfile("TFWakewordAzureASR")
                .setProperty("azure-api-key", "36a5dce9-567e-437c-b2bd-c1c7800f6eee")
                .setProperty("azure-region", "west europe")
                .setProperty("wake-detect-path", "$cacheDir/detect.tflite")
                .setProperty("wake-encode-path", "$cacheDir/encode.tflite")
                .setProperty("wake-filter-path", "$cacheDir/filter.tflite")
                .setProperty("spokestack-id", "c1fd452b-ab0c-4054-9799-c8346a585747")
                .setProperty("spokestack-secret", "5EF470011DD0461B55E73525A0299648B16E65649C7FA20CF433B0E0CDF7AF89")
                // `applicationContext` is available inside all `Activity`s
                .withAndroidContext(applicationContext)
                // see the next section; `listener` here inherits from `SpokestackAdapter`
                .addListener(listener)
                .build()
    }
    inner class SpokestackListener : SpokestackAdapter() {

        override fun onEvent(event: SpeechContext.Event, context: SpeechContext) {
            when (event) {
                SpeechContext.Event.ACTIVATE -> println("Pipeline activated")
                SpeechContext.Event.DEACTIVATE -> println("Pipeline deactivated")
                SpeechContext.Event.RECOGNIZE -> println("ASR result: ${context.transcript}")
                SpeechContext.Event.TIMEOUT -> println("ASR timeout")
                SpeechContext.Event.ERROR -> println("ASR Error: ${context.error}")
                SpeechContext.Event.TRACE -> println("TRACE: ${context.message}")
                SpeechContext.Event.PARTIAL_RECOGNIZE -> println("partial ASR result: ${context.transcript}")
            }
        }

        // NLU
        override fun call(result: NLUResult) {
            Log.i(logTag, "NLU classification: ${result.intent}")
            Log.i(logTag, "\tintent: ${result.intent} (confidence: ${result.confidence})")
            Log.i(logTag, "\tslots:")
            result.slots.forEach { slot ->
                Log.i(logTag, "\t\t${slot.key}: ${slot.value.value}")
            }
            respond(result.utterance)
        }
        /* A function to synthesize the transcribed text and speak it back to the user.
        * Default TTS: Response is automatically playedback after audio is synthesized */
        private fun respond(utterance: String) {
            val request = SynthesisRequest.Builder("You just said $utterance").build()
            spokestack.synthesize(request)
        }

        /*
        override fun ttsEvent(event: TTSEvent) {
          when (event.type) {
            TTSEvent.Type.ERROR -> Log.w(logTag, event.error)
            // If we want to manage playback ourselves, this is where we should receive the URL of
            // the synthesized audio
            TTSEvent.Type.AUDIO_AVAILABLE ->
              Log.i(logTag, "Audio received: ${event.ttsResponse.audioUri}")
              /* At this point, the audio is played back to the user. Since we want a recursive pipeline,
              we should call pipeline?.activate() here and set the grammar syntax variable to the next stage.
              i.e "Hey Elementa" received -> pipeline?.activate() -> "Grammar Stage: <Command>" -> "Make a Note" -> "Grammar Stage: <>"*/
            TTSEvent.Type.PLAYBACK_COMPLETE -> Log.i(logTag, "TTS playback complete")
            else -> {
              // do nothing
            }
          }
        }

        override fun onTrace(level: EventTracer.Level, message: String) {
          when (level) {
            EventTracer.Level.ERROR -> Log.e(logTag, message)
            EventTracer.Level.DEBUG -> Log.d(logTag, message)
            EventTracer.Level.INFO -> Log.i(logTag, message)
            EventTracer.Level.WARN -> Log.w(logTag, message)
            else -> Log.v(logTag, message)
          }
        } */
    }
}