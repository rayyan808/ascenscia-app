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
    var totalBuffer = arrayListOf<ByteBuffer>()
    @Throws(Exception::class)
    /*
    * Each time context is updated, extract the byteBuffer
    * & add to our increasing totalBuffer
    * */
    override fun process(context: SpeechContext, frame: ByteBuffer?) {
        if(noteState.makingNote) {
            if (noteState.makingNote && frame != null) {
                totalBuffer.add(frame);

            } else if (noteState.makingNote == true && frame == null) {
                Log.i(logTag, "[NOTE PROCESSOR] Null Frame entered during Note Record")
            }
        } else if(!totalBuffer.isEmpty()){
            Log.i(logTag,"[NOTE PROCESSOR] No longer making note")
        }
    }
    override fun close(){

    }
    /*
    * Convert to ByteBuffer and use return value for .wav conversion
    * Complexity: O(N^2) //@TODO: Post-Release: Optimize Buffer Concat
    * Input: ArrayList of Bytebuffers
    * Returns: Combined ByteBuffer*/
    fun convertToOne(src: Array<ByteBuffer>): ByteBuffer? {

        var bufferSize = 0; var i=0; var j=0;
        while(i < src.size){
            bufferSize += src[i].limit()
            i++;
        }
        var newBuffer : ByteBuffer = ByteBuffer.allocate(bufferSize);
        while(j < src.size){
            newBuffer.put(src[i]);
            j++;
        }
        newBuffer.rewind();
        return newBuffer
    }
    override fun reset() {

        TODO("Find out if reset() is needed")
    }

}