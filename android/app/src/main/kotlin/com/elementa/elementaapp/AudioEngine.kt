package com.elementa.elementaapp

import android.media.MediaPlayer
import android.net.Uri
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
                playAudio()
            } else if(call.method == "pauseAudio"){
                pauseAudio()
            } else if(call.method == "stopAudio"){
                stopAudio()
            }
        }
    }
    fun release(){
        mediaPlayer?.release()
        mediaPlayer = null
    }
    private fun playAudio(){
        mediaPlayer?.start()
        fixedRateTimer("Note Timestamp", daemon = false, initialDelay = 0.toLong(), period = 1000) {
            if(mediaPlayer?.isPlaying == true) {
                logger.i(logTag, "TIME STAMP SENDING..")
                sendTimeStamp()
            } else {
                this.cancel()
            }
        }
    }
    /* IDLE ==> INITIALIZED ==> PREPARED */
    private fun loadAudio(uri: Uri): Int? {
        mediaPlayer?.reset() //STATE ==> IDLE
        mediaPlayer?.setDataSource(uri.path) //IDLE ==> INITIALIZED
        mediaPlayer?.prepare() //INITIALIZED ==> PREPARED
        return mediaPlayer?.duration
    }
    private fun stopAudio(){
        mediaPlayer?.seekTo(0)
        mediaPlayer?.pause()
        //mediaPlayer?.reset() //STATE ==> IDLE
    }
    private fun pauseAudio(){
        mediaPlayer?.pause() //STATE ==> PAUSED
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