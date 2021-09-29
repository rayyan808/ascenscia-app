package com.elementa.elementa;
import android.content.Context
import android.net.Uri
import android.os.Bundle
import android.util.Log
import androidx.lifecycle.MutableLiveData
import com.google.android.exoplayer2.*
import com.google.android.exoplayer2.source.MediaSource
import com.google.android.exoplayer2.source.ProgressiveMediaSource
import com.google.android.exoplayer2.upstream.DefaultDataSourceFactory
import com.google.android.exoplayer2.util.Util
import com.microsoft.cognitiveservices.speech.intent.IntentRecognizer
class ExoPlayerHandler(private var context: Context) : Player.EventListener {
    private var exoPlayer: SimpleExoPlayer? = null;
    private var playbackPosition: Long = 0
    /*===============  INI AND DE-INI =========================*/
    init {
        initializeExoPlayer();
    }

    private fun initializeExoPlayer() {
        exoPlayer = SimpleExoPlayer.Builder(this.context).build()
        exoPlayer?.let {
            it.addListener(this)
            it.setPlayWhenReady(true)
            it.seekTo(0, playbackPosition)
        }
    }
    private fun releasePlayer() {
        //@TODO: Add resource flush
        exoPlayer?.let {
            it.removeListener(this)
            it.release()
            exoPlayer = null
        }
    }
    /*==================== PLAYBACK FUNCTIONS ===================*/
    fun playFile(url: String){
        exoPlayer?.let {
            it.stop()
            it.seekTo(0L)
        }
        val mediaSource = buildMediaSource(url);
        exoPlayer?.let {
            it.prepare(mediaSource, false, false)
        }
    }
    private fun buildMediaSource(url: String): MediaSource {
        val dataSourceFactory = DefaultDataSourceFactory(this.context, "sample_exoplayer")
        return ProgressiveMediaSource.Factory(
            dataSourceFactory
        ).createMediaSource(Uri.parse(url))
    }
    /*========================= LISTENER ===========================*/
    override fun onPlayerError(error: PlaybackException) {
        super.onPlayerError(error);
        print("[EXOPLAYER] Error during Playback : $error");
    }
    override fun onPlayerStateChanged(playWhenReady: Boolean, playbackState: Int){

        when(playbackState) {
            Player.STATE_READY -> print("[EXOPLAYER] Ready for Playback. ");
            Player.STATE_ENDED -> { print("[EXOPLAYER] Playback finished."); }
            Player.STATE_BUFFERING -> { print("[EXOPLAYER] Buffering... "); }
        }
        exoPlayer_PlaybackState.postValue(playbackState);
    }

}