package com.elementa.elementaapp

import android.media.MediaPlayer
import android.net.Uri
import android.provider.MediaStore
import kotlin.concurrent.fixedRateTimer

class AudioEngine {
    var logTag = "Audio Engine"
    /*==================== PLAYBACK FUNCTIONS ===================*/
    private var mediaPlayer: MediaPlayer? = MediaPlayer()

    init {
        exoPlayerChannel.setMethodCallHandler { call, result ->
            if(call.method == "loadAudio"){
                logger.i(logTag, "LOADING AUDIO..")
                val uri = Uri.parse(call.arguments as String)
                result.success(loadAudio(uri))
            } else if (call.method == "playAudio") { //Possible States => STOPPED, PLAYING, PAUSED
                playNote()
            } else if(call.method == "pauseAudio"){
                pauseAudio()
            } else if(call.method == "stopAudio"){
                stopAudio()
            }
        }
        mediaPlayer?.setOnCompletionListener {
            logger.i(logTag, "[Audio Engine] Audio completion.")
            exoPlayerChannel.invokeMethod("audioFinished", null)

        }
        mediaPlayer?.setOnPreparedListener {
            logger.i(logTag, "[Audio Engine[ Audio prepared.")
        }
    }
    fun release(){
        mediaPlayer?.release()
        mediaPlayer = null
    }
    private fun playNote(){
        mediaPlayer?.start()
        fixedRateTimer("Note Timestamp", daemon = false, initialDelay = 0.toLong(), period = 200) {
            if(mediaPlayer?.isPlaying == true) {
                sendTimeStamp()
            } else {
                this.cancel()
            }
        }
        logger.i(logTag, "[Audio Engine] Playing Audio..")
    }
    fun playAudio(uri: Uri) {
        loadAudio(uri)
        mediaPlayer?.start()
    }
    fun getPlayer() : MediaPlayer {
        return mediaPlayer!!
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
                exoPlayerChannel.invokeMethod("noteTimestamp", pos)
            }
        }
    }
}