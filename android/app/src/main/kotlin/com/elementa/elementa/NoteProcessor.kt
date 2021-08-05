package com.elementa.elementa;
import com.elementa.elementa.RecordWaveTask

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
import java.nio.ByteOrder
import java.io.File
/*================ CUSTOM SPEECH PROCESSOR ===========================*/
public class NoteProcessor(speechConfig: SpeechConfig) : SpeechProcessor {
    // private val request: ApiStreamObserver<StreamingRecognizeRequest>? = null
    private val logTag = javaClass.simpleName
    var totalBuffer = mutableListOf<ByteBuffer>()
    val bufferSize: Int = AudioRecord.getMinBufferSize(
            44100,
            AudioFormat.CHANNEL_IN_MONO,
            AudioFormat.ENCODING_PCM_16BIT
    )
    private val recorder = AudioRecord(
    AudioSource.VOICE_RECOGNITION,
    44100,
    AudioFormat.CHANNEL_IN_MONO,
    AudioFormat.ENCODING_PCM_16BIT,
    bufferSize
    );
    var rawFilePath: File? = null;
    val sampleRate: Int = 44100

    @Throws(Exception::class)
    /*
    * Each time context is updated, extract the byteBuffer
    * & add to our increasing totalBuffer
    * */
    override fun process(context: SpeechContext, frame: ByteBuffer?) {

            if (noteState.makingNote) {
                if (frame != null) {
                    totalBuffer.add(frame);
                } else {
                    Log.i(logTag, "[NOTE PROCESSOR] Null Frame entered during Note Record")
                }
            } else {
                //Not making note
                // check if not making note was just triggered
                if (noteState.justTriggered) {
                    //Construct Buffer and assign to noteState
                    Log.i(logTag, "[NOTE PROCESSOR] Saving buffer to noteState");
                    noteState.buffer.postValue(convertToOne(totalBuffer));
                    Log.i(logTag, "Buffer length: " + noteState.buffer);
                    noteState.justTriggered = false;
                    //Reset file path to avoid collision
                    //Delegates control back to Main Activity for Buffer Handling
                } else {

                }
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