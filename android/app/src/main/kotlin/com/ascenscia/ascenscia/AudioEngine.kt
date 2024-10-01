package com.ascenscia.ascenscia

import android.content.Context
import android.content.Context.AUDIO_SERVICE
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.media.AudioManager.OnAudioFocusChangeListener
import android.media.MediaPlayer
import android.net.Uri
import kotlin.concurrent.fixedRateTimer

class AudioEngine(applicationContext: Context) {
    private var logTag = "Audio Engine"
    /*==================== PLAYBACK FUNCTIONS ===================*/
    private var mediaPlayer: MediaPlayer? = MediaPlayer()
    private var audioManager = applicationContext.getSystemService(AUDIO_SERVICE) as AudioManager?
    private var audioAttributes : AudioAttributes = AudioAttributes.Builder()
        .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
        .setUsage(AudioAttributes.USAGE_MEDIA)
        .build()
    private var audioFocusListener =
        OnAudioFocusChangeListener { focusChange: Int ->
            when (focusChange) {
                AudioManager.AUDIOFOCUS_LOSS_TRANSIENT_CAN_DUCK -> {
                    logger.i(logTag, "[Audio Engine] We are being ducked!")
                }
                AudioManager.AUDIOFOCUS_GAIN -> {
                    logger.i(logTag, "[Audio Engine] Gained Audio Focus")
                    configureAudioPlayback()
                }
                AudioManager.AUDIOFOCUS_LOSS -> {
                    releaseAudioFocus()
                    logger.i(logTag, "[Audio Engine] Lost Audio Focus!")
                }

            }
        }
    private var audioFocusRequest : AudioFocusRequest =
        AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN_TRANSIENT_MAY_DUCK)
            .setAudioAttributes(audioAttributes)
            .setAcceptsDelayedFocusGain(false)
            .setOnAudioFocusChangeListener(audioFocusListener)
            .build()

    private fun requestLoudspeaker(){
        if(!bluetoothConnected) {
            audioManager?.mode = AudioManager.MODE_NORMAL
            audioManager?.isSpeakerphoneOn = true
        }
    }
    private fun configureAudioPlayback(){
        routeAudio()
    }
    fun requestAudioFocus(){
        audioManager?.requestAudioFocus(audioFocusRequest)
            //  routeAudio() force audio route dont wait for request
    }

    private fun routeAudio() {
        if (bluetoothConnected) {
            logger.i(logTag, "[Audio Engine] Routing Playback Audio to BT..")
            audioManager?.isSpeakerphoneOn = false
            audioManager?.mode = AudioManager.MODE_NORMAL
            audioManager?.isBluetoothScoOn = true
        } else {
            logger.i(logTag, "[Audio Engine] Routing Playback Audio to LoudSpeaker..")
           requestLoudspeaker()
        }
    }

    fun releaseAudioFocus(){
        logger.i(logTag, "[Audio Engine] Releasing Audio Focus")
        audioManager?.abandonAudioFocusRequest(audioFocusRequest)
    }
    init {
        audioChannel.setMethodCallHandler { call, result ->
            if(call.method == "loadAudio"){
                logger.i(logTag, "LOADING AUDIO..")
                val uri = Uri.parse(call.arguments as String)
                result.success(loadAudio(uri))
            } else if (call.method == "playAudio") { //Possible States => STOPPED, PLAYING, PAUSED
                playAudio()
            } else if(call.method == "pauseAudio"){
                pauseAudio()
            } else if(call.method == "stopAudio"){
                stopAudio()
            }
        }
        mediaPlayer?.setOnCompletionListener {
            logger.i(logTag, "[Audio Engine] Audio completion.")
            audioChannel.invokeMethod("audioFinished", null)

        }
        mediaPlayer?.setOnPreparedListener {
            logger.i(logTag, "[Audio Engine[ Audio prepared.")
        }
    }

    fun release(){
        mediaPlayer?.release()
        mediaPlayer = null
    }
    private fun playAudio(){
        requestAudioFocus()
        fixedRateTimer("Note Timestamp", daemon = false, initialDelay = 0.toLong(), period = 200) {
            if(mediaPlayer?.isPlaying == true) {
                sendTimeStamp()
            } else {
                this.cancel()
            }
        }
        logger.i(logTag, "[Audio Engine] Playing Audio..")
        mediaPlayer?.start()
    }
    /* IDLE ==> INITIALIZED ==> PREPARED */
    private fun loadAudio(uri: Uri): Int? {
        mediaPlayer?.reset() //STATE ==> IDLE
        mediaPlayer?.setDataSource(uri.path) //IDLE ==> INITIALIZED
        mediaPlayer?.prepare() //INITIALIZED ==> PREPARED
        logger.i(logTag, "[Audio Engine] Loading Audio..")
        return mediaPlayer?.duration
    }
    private fun stopAudio(){
        mediaPlayer?.seekTo(0)
        mediaPlayer?.pause()
        logger.i(logTag, "[Audio Engine] Stopping Audio.")
    }
    private fun pauseAudio(){
        mediaPlayer?.pause() //STATE ==> PAUSED
        logger.i(logTag, "[Audio Engine] Pausing Audio.")
    }
    private fun sendTimeStamp() {
        val pos = mediaPlayer?.currentPosition //duration in milliseconds
        if(pos != null) {
            runOnUiThread {
                audioChannel.invokeMethod("noteTimestamp", pos)
            }
        }
    }
}