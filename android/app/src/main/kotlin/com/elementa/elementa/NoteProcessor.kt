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
/*================ CUSTOM SPEECH PROCESSOR ===========================*/
public class NoteProcessor(speechConfig: SpeechConfig) : SpeechProcessor {
    // private val request: ApiStreamObserver<StreamingRecognizeRequest>? = null
    val logTag = javaClass.simpleName
    var fileWriter: FileOutputStream? = null;
    var fileChannel : FileChannel? = null;
    var frameCount: Int = 0;
    var lastFrame : ByteBuffer? = null;
    var totalBuffer = mutableListOf<ByteBuffer>()
    var rawFilePath: File? = null;
    var filepath : String? = null;
    init {
    }
    //@TODO: MainActivity should call this when makingNote starts
    public fun startRecording(context: Context) {
        Log.i(logTag,"[NOTE PROCESSOR] Starting Recording");
        filepath = context.getExternalFilesDir(null)?.getAbsolutePath() + "recording_" + (System.currentTimeMillis() / 1000).toString() + ".pcm";
        try {
            fileWriter = FileOutputStream(filepath, true); //true = Append
            fileChannel = fileWriter?.getChannel();
        } catch (e: FileNotFoundException) {
            Log.i(logTag, "[NOTE PROCESSOR] FileNotFound")
            e.printStackTrace()
        }
        noteState.startRecording = false;
    }
    public fun stopRecording(){
        Log.i(logTag,"[NOTE PROCESSOR] Stopped Recording with: " + frameCount * 20 + "ms of audio");
        noteState.stopRecording = false;
        frameCount = 0;
        Log.i(logTag, "[NOTE PROCESSOR] Notifying change in audioPath");
        noteState.audioPath.postValue(filepath);
    //    fileWriter?.write(totalBuffer.toByteArray())
        Log.i(logTag, "[NOTE PROCESSOR] Closing file writer.");
        try {
            fileChannel?.close();
            fileWriter?.close();
        } catch (e: IOException) {
            e.printStackTrace()
            Log.i(logTag, "[NOTE PROCESSOR] Error trying to close file writer.");
        }
        fileWriter = null;
        //noteState.buffer.postValue(convertToOne(totalBuffer));
        //Log.i(logTag, "Buffer length: " + noteState.buffer);
        //noteState.justTriggered = false;
        //Reset file path to avoid collision
        //Delegates control back to Main Activity for Buffer Handling
    }
    @Throws(Exception::class)
    /*
    * Each time context is updated, extract the byteBuffer
    * & add to our increasing totalBuffer
    * */
    override fun process(context: SpeechContext, frame: ByteBuffer?) {
        if(noteState.startRecording == true && context.getAndroidContext() != null){
            startRecording(context.getAndroidContext()!!);
            noteState.makingNote = true;
            Log.i(logTag, "[NOTE PROCESSOR] Making Note = false");
        }
        if(noteState.stopRecording == true){
            stopRecording();
            noteState.makingNote = false;
            Log.i(logTag, "[NOTE PROCESSOR] Making Note = false");
        }
        //Check if frame is valid and not already written to disk. Compare buffers last to preserve resources
        if(noteState.makingNote && frame != null) {
            frameCount++;
            //Log.i(logTag,"[NOTE PROCESSOR] Frame (" + frameCount + ") isDirect:" + frame.isDirect());
            //Write the buffer from index 0 till its position. pos = number of bytes written
            //Log.i(logTag, "[NOTE PROCESSOR] Writing Buffer. Size in Bytes: " + frame.array().size);
            //@TODO: confirm if capacity = sizeinBytes
            frame.rewind();
            fileChannel?.write(frame);
           // fileWriter?.write(frame.array(), 0, frame.array().size);
            lastFrame = frame;
        }
    }
    override fun close(){
    }
    /*
    * Convert to ByteBuffer, Stream into Byte Array
    * Returns NEW value for noteState.buffer
    * Complexity: O(N^2) //@TODO: Post-Release: Optimize Buffer Concat
    * Input: ArrayList of Bytebuffers
    * Returns: Combined ByteBuffer*/
    fun convertToOne(src: MutableList<ByteBuffer>): ByteBuffer {
    Log.i(logTag, "Converting List<ByteBuffer> of size: " + src.size);
        var bufferSize = 0; var i=0; var j=0;
        while(i < src.size){
            bufferSize += src[i].limit()
            i++;
        }
        var newBuffer : ByteBuffer = ByteBuffer.allocateDirect(bufferSize);

        Log.i(logTag, "Creating new ByteBuffer of size: " + bufferSize);
        while(j < src.size) {
            newBuffer.put(src[j]);
            j++;
        }
        Log.i(logTag, "Merged " + j + "Buffers into one");
        //Rewind the buffer for re-reading
        //newBuffer.rewind();
        Log.i(logTag, "Rewinding buffer for read (size: " + bufferSize + ")");
        //Send to NoteRecorder
       // noteRecorder.setInputBuffer(totalBuffer);
       // noteRecorder.recordWavStart();

                noteState.bufferSize = bufferSize;
                return newBuffer;
    }
    private fun getByteArrayFromByteBuffer(byteBuffer: ByteBuffer): ByteArray? {
        Log.i(logTag, "getByteArray called.");
        val bytesArray = ByteArray(byteBuffer.remaining())
        Log.i(logTag, "bytesarray assigned");
        byteBuffer.get(bytesArray, 0, bytesArray.size)
        Log.i(logTag, "byteBuffer.get called");
        return bytesArray
    }
    override fun reset() {
        //Reset the buffer for new voice data input
        Log.i(logTag, "Buffer Reset");
        totalBuffer.clear();
    }

}