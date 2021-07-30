package com.elementa.elementa
import java.nio.ByteBuffer

/*============================================ SPEECH PROCESSOR ================================================*/
public class NoteProcessor(speechConfig: SpeechConfig) : SpeechProcessor {
    // private val request: ApiStreamObserver<StreamingRecognizeRequest>? = null
    var totalBuffer : MutableList<ByteBuffer>
    var bufferLength: int
    override fun close() {
        TODO("Not yet implemented")
    }

    @Throws(Exception::class)
    override fun process(context: SpeechContext, frame: ByteBuffer?) {
        if(makingNote){
            //@TODO: Add Byte Buffer to totalBuffer.
            val byteArray = ByteArray(frame?.capacity())
            totalBuffer.add(frame);

        }
    }
    fun convertToOne(): ByteBuffer? {
        var size = totalBuffer.size;
        val newBuffer: ByteBuffer = ByteBuffer.allocate(size)
        var sizeAt = 0; var i = 0;
        /* For each Bytebuffer, get its array form and the current offset we are at within the new bytebuffer*/
       while (i != size-1) {
            newBuffer.put(totalBuffer[i].array(), sizeAt)
            sizeAt += totalBuffer[i].array().length
            i++;
        }
        return newBuffer
    }
    override fun reset() {
        TODO("Not yet implemented")
    }

}