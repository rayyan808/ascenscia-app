package com.elementa.elementa;
import android.util.Log

import io.spokestack.spokestack.SpeechConfig
import io.spokestack.spokestack.SpeechContext
import io.spokestack.spokestack.SpeechPipeline
import io.spokestack.spokestack.SpeechProcessor

import java.nio.ByteBuffer
import java.nio.Buffer;
import java.nio.ByteOrder
/*================ CUSTOM SPEECH PROCESSOR ===========================*/
public class NoteProcessor(speechConfig: SpeechConfig) : SpeechProcessor {
    // private val request: ApiStreamObserver<StreamingRecognizeRequest>? = null
    private val logTag = javaClass.simpleName
    var totalBuffer = mutableListOf<ByteBuffer>()
    @Throws(Exception::class)
    /*
    * Each time context is updated, extract the byteBuffer
    * & add to our increasing totalBuffer
    * */
    override fun process(context: SpeechContext, frame: ByteBuffer?) {
        if(noteState.makingNote) {
            if (frame != null) {
                totalBuffer.add(frame);
            } else {
                Log.i(logTag, "[NOTE PROCESSOR] Null Frame entered during Note Record")
            }
        } else if(!totalBuffer.isEmpty()){
            //Not making note but the buffer wasnt emptied
            Log.i(logTag,"[NOTE PROCESSOR] Saving buffer to noteState");
            noteState.buffer = convertToOne(totalBuffer);
            totalBuffer.clear();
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
    fun convertToOne(src: MutableList<ByteBuffer>): byte[] {

        var bufferSize = 0; var i=0; var j=0;
        while(i < src.size){
            bufferSize += src[i].limit()
            i++;
        }
        var newBuffer : ByteBuffer = ByteBuffer.allocate(bufferSize);
        while(j < src.size) {
            newBuffer.put(src[i]);
            j++;
        }
        newBuffer.rewind();
        var byte[] array = new byte[newBuffer.remaining()];
        newBuffer.get(array);
        return newBuffer;
    }
    override fun reset() {

        TODO("Find out if reset() is needed")
    }

}