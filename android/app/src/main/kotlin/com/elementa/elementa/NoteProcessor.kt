package com.elementa.elementa;
import com.elementa.elementa.RecordWaveTask

import android.content.Context
import android.os.SystemClock
import android.media.AudioFormat;
import android.media.AudioRecord;
import android.media.MediaRecorder.AudioSource;
import androidx.lifecycle.*;
import androidx.lifecycle.Observer;
import android.util.Log
import io.spokestack.spokestack.SpeechConfig
import io.spokestack.spokestack.SpeechContext
import io.spokestack.spokestack.SpeechPipeline
import io.spokestack.spokestack.SpeechProcessor
import java.nio.ByteBuffer
import java.nio.Buffer;
import java.io.FileOutputStream
import java.nio.channels.FileChannel
import java.nio.ByteOrder
import java.io.File
import java.io.FileNotFoundException
import java.io.IOException
import java.nio.charset.Charset
/*================ CUSTOM SPEECH PROCESSOR ===========================*/
public class NoteProcessor(config: SpeechConfig) : SpeechProcessor {
    public final var DEFAULT_SAMPLE_MAX = 50; //Max number of notes that can be recorded
    // private val request: ApiStreamObserver<StreamingRecognizeRequest>? = null
    val logTag = javaClass.simpleName
    private var sampleMax = 0
    private var sampleId = 0
    private lateinit var noteDirectory: String;
    var stream : FileOutputStream? = null;
    var frameCount: Int = 0;
    var filepath : String? = null;
    var fileName : String = "initial";
    private var header: ByteBuffer? = null
    init {
        this.noteDirectory = config.getString("sample-log-path")
        this.sampleMax = config.getInteger(
                "sample-log-max-files",
                DEFAULT_SAMPLE_MAX)
        // create the log path if it doesn't exist
        File(noteDirectory).mkdirs()
        // create the wav file header
        val sampleRate: Int = config.getInteger("sample-rate")
        this.header = ByteBuffer
                .allocate(44)
                .order(ByteOrder.LITTLE_ENDIAN)
        // riff/wave header
        val charset = Charsets.US_ASCII
        this.header!!.put("RIFF".toByteArray(charset))
        this.header!!.putInt(Integer.MAX_VALUE)

        this.header!!.put("WAVE".toByteArray(charset))
        // format chunk
        // format chunk
        this.header!!.put("fmt ".toByteArray(charset))
        this.header!!.putInt(16) // size of format chunk
        this.header!!.putShort(1.toShort()) // pcm
        this.header!!.putShort(1.toShort()) // channels
        this.header!!.putInt(sampleRate) // sample rate
        this.header!!.putInt(sampleRate * 2) // byte rate
        this.header!!.putShort(2.toShort()) // block align
        this.header!!.putShort(16.toShort()) // bits per sample
        // data chunk
        this.header!!.put("data".toByteArray(charset))
        this.header!!.putInt(Integer.MAX_VALUE) // size of data chunk

    }

    @Throws(Exception::class)
    /*
    * Each time context is updated, extract the byteBuffer
    * & add to our increasing totalBuffer
    * */
    override fun process(context: SpeechContext, frame: ByteBuffer?) {
        if (context.isSpeech() && this.stream == null && noteState.startRecording) {
            //First instance of note speech recognized
            noteState.makingNote = true;
            noteState.startRecording = false;
            fileName = String.format("recording_" + (System.currentTimeMillis() / 1000).toString() + ".wav", this.sampleId++ % this.sampleMax)
            val file = File(this.noteDirectory, fileName)
            this.stream = FileOutputStream(file)
            this.stream!!.write(header?.array())
            Log.i(logTag, "[NOTE PROCESSOR] Initial buffer zone setup. ");
        } else if (!context.isSpeech() && this.stream != null) {
            /* Stream is null when not making a note.
            * this.stream != null === noteState.makingNote == true*/
            // speech falling edge, flush changes and close
                // Audio is no longer speech and we were in a note process
            this.stream!!.close()
            this.stream = null;
            noteState.audioPath.postValue(this.noteDirectory + File.separator + fileName);
            fileName = "notRecording";
            noteState.makingNote = false;
            Log.i(logTag, "[NOTE PROCESSOR] Note finished with (" + frameCount * 20 + ") frames");
            frameCount = 0;
        }
        // write the current audio frame to the wav file if we still have valid speech audio
        if (this.stream != null && frame != null) {
            val data = ByteArray(frame.remaining())
            frame.get(data)
            this.stream!!.write(data)
            frameCount++;
        }
    }
    override fun close(){
        this.stream!!.close();
    }
    override fun reset() {
        //Reset the buffer for new voice data input
        close();
    }

}