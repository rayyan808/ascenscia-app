/*
 * Copyright 2016 Kevin Mark
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *     http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 *
 * --
 * An example of how to read in raw PCM data from Android's AudioRecord API (microphone input, for
 * instance) and output it to a valid WAV file. Tested on API 21/23 on Android and API 23 on
 * Android Wear (modified activity) where AudioRecord is the only available audio recording API.
 * MediaRecorder doesn't work. Compiles against min API 15 and probably even earlier.
 *
 * Many thanks to Craig Stuart Sapp for his invaluable WAV specification:
 * http://soundfile.sapp.org/doc/WaveFormat/
 */
package com.elementa.elementa
import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.media.AudioFormat
import android.media.AudioRecord
import android.media.MediaRecorder
import android.os.AsyncTask
import android.os.Bundle
import android.os.SystemClock
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import android.util.Log
import android.view.View
import android.widget.Toast
import java.io.File
import java.io.FileOutputStream
import java.io.IOException
import java.io.OutputStream
import java.io.RandomAccessFile
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.util.Locale
public class RecordWaveTask {
    private val logTag = javaClass.simpleName
    private val SAMPLE_RATE = 44100 // Hz
    private lateinit var ctx : Context;
    private val ENCODING: Int = AudioFormat.ENCODING_PCM_16BIT
    private val CHANNEL_MASK: Int = AudioFormat.CHANNEL_IN_MONO
    //

    //
    private val BUFFER_SIZE: Int = 2 * AudioRecord.getMinBufferSize(SAMPLE_RATE, CHANNEL_MASK, ENCODING)


    public fun launchTask(buffer: ByteBuffer, bufferSize: Int) : File {
        val wavFile = File(ctx?.getExternalFilesDir(null)?.getAbsolutePath() + "recording_" + (System.currentTimeMillis() / 1000).toString() + ".wav")
        Log.i(logTag, wavFile.getAbsolutePath())
        return convert(wavFile, buffer, bufferSize )
    }

constructor(ctx: Context){
    this.ctx =ctx;
}

            public boolean mediaMux(){
                try {

                    File outputDirectory = new File(outFilePath);
                    if (!outputDirectory.exists()){
                        outputDirectory.mkdir();
                    }
                    File outputFile = new File(outputDirectory.getPath() , outFileName + ".m4a");
                    if (outputFile.exists()) outputFile.delete();

                    MediaMuxer mux = null;
                    mux = new MediaMuxer(outputFile.getAbsolutePath(), MediaMuxer.OutputFormat.MUXER_OUTPUT_MPEG_4);

                    MediaFormat outputFormat = MediaFormat.createAudioFormat(COMPRESSED_AUDIO_FILE_MIME_TYPE,
                    sampleRate, channel);
                    outputFormat.setInteger(MediaFormat.KEY_AAC_PROFILE, MediaCodecInfo.CodecProfileLevel.AACObjectLC);
                    outputFormat.setInteger(MediaFormat.KEY_BIT_RATE, bitrate);


                    MediaCodec codec = MediaCodec.createEncoderByType(COMPRESSED_AUDIO_FILE_MIME_TYPE);
                    codec.configure(outputFormat, null, null, MediaCodec.CONFIGURE_FLAG_ENCODE);
                    codec.start();



                    ByteBuffer[] codecInputBuffers = v; // Note: Array of buffers
                    ByteBuffer[] codecOutputBuffers = codec.getOutputBuffers();

                    MediaCodec.BufferInfo outBuffInfo = new MediaCodec.BufferInfo();

                    byte[] tempBuffer = new byte[bufferSize];

                    double presentationTimeUs = 0;
                    int audioTrackIdx = 0;
                    int totalBytesRead = 0;
                    int percentComplete;

                    do {

                        int inputBufIndex = 0;
                        while (inputBufIndex != -1 && data.size() > 0) {
                            try {
                                Log.w("Read Log","Reading Data");
                                inputBufIndex = codec.dequeueInputBuffer(CODEC_TIMEOUT_IN_MS);

                                if (inputBufIndex >= 0) {
                                    ByteBuffer dstBuf = codecInputBuffers[inputBufIndex];
                                    dstBuf.clear();

                                    byte[] a = data.remove();

                                    int bytesRead = a.length;
                                    //Log.w("DestBuffer Limit",dstBuf.limit() +"");
                                    if (!hasMoreData) { // -1 implies EOS

                                        codec.queueInputBuffer(inputBufIndex, 0, 0, (long) presentationTimeUs, MediaCodec.BUFFER_FLAG_END_OF_STREAM);
                                    } else {
                                        totalBytesRead += bytesRead;
                                        dstBuf.put(a, 0, bytesRead);
                                        codec.queueInputBuffer(inputBufIndex, 0, bytesRead, (long) presentationTimeUs, 0);
                                        presentationTimeUs = 1000000l * (totalBytesRead / 2) / sampleRate;
                                    }
                                }
                            }catch (NoSuchElementException ex){
                                ex.printStackTrace();
                            }
                        }

                        // Drain audio
                        int outputBufIndex = 0;
                        while (outputBufIndex != MediaCodec.INFO_TRY_AGAIN_LATER) {
                            Log.w("Write Log","Writing Data");
                            outputBufIndex = codec.dequeueOutputBuffer(outBuffInfo, CODEC_TIMEOUT_IN_MS);
                            if (outputBufIndex >= 0) {
                                ByteBuffer encodedData = codecOutputBuffers[outputBufIndex];
                                encodedData.position(outBuffInfo.offset);
                                encodedData.limit(outBuffInfo.offset + outBuffInfo.size);

                                if ((outBuffInfo.flags & MediaCodec.BUFFER_FLAG_CODEC_CONFIG) != 0 && outBuffInfo.size != 0) {
                                    codec.releaseOutputBuffer(outputBufIndex, false);
                                } else {
                                    mux.writeSampleData(audioTrackIdx, codecOutputBuffers[outputBufIndex], outBuffInfo);
                                    codec.releaseOutputBuffer(outputBufIndex, false);
                                }
                            } else if (outputBufIndex == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED) {
                                outputFormat = codec.getOutputFormat();
                                Log.v(LOGTAG, "Output format changed - " + outputFormat);
                                audioTrackIdx = mux.addTrack(outputFormat);
                                mux.start();
                            } else if (outputBufIndex == MediaCodec.INFO_OUTPUT_BUFFERS_CHANGED) {
                                Log.e(LOGTAG, "Output buffers changed during encode!");
                            } else if (outputBufIndex == MediaCodec.INFO_TRY_AGAIN_LATER) {
                                // NO OP
                            } else {
                                Log.e(LOGTAG, "Unknown return code from dequeueOutputBuffer - " + outputBufIndex);
                            }
                        }
                        //percentComplete = (int) Math.round(((float) totalBytesRead / (float) inputFile.length()) * 100.0);
                        Log.v(LOGTAG, "Conversion % - " );
                    } while (outBuffInfo.flags != MediaCodec.BUFFER_FLAG_END_OF_STREAM && !mStop);


                    mux.stop();
                    mux.release();
                    Log.v(LOGTAG, "Compression done ...");
                } catch (FileNotFoundException e) {
                    Log.e(LOGTAG, "File not found!", e);
                    return false;
                } catch (IOException e) {
                    Log.e(LOGTAG, "IO exception!", e);
                    return false;
                } catch (Exception e){
                    e.printStackTrace();
                }

                return true;
            }
        }
        /**
         * Opens up the given file, writes the header, and keeps filling it with raw PCM bytes from
         * AudioRecord until it reaches 4GB or is stopped by the user. It then goes back and updates
         * the WAV header to include the proper final chunk sizes.
         *
         * @param files Index 0 should be the file to write to
         * @return Either an Exception (error) or two longs, the filesize, elapsed time in ms (success)
         */

          fun convert(file: File, buffer: ByteBuffer, bufferSize: Int): File {
            var audioRecord: AudioRecord? = null
            var wavOut: FileOutputStream? = null
            var startTime: Long = 0
            var endTime: Long = 0
            try {
                //@TODO:
                wavOut = FileOutputStream(file)

                // Write out the wav file header
                writeWavHeader(wavOut, CHANNEL_MASK, SAMPLE_RATE, ENCODING)

                // Avoiding loop allocations, assigned 8MB limit
                var run = true
                var total: Long = 0

                // Let's go
                startTime = SystemClock.elapsedRealtime()
                    //@TODO: read = number of bytes in the array
                    //read = audioRecord.read(buffer, 0, BUFFER_SIZE)
                    //@TODO: replace read with bufferSize calculated in Note Processor
                    // WAVs cannot be > 4 GB due to the use of 32 bit unsigned integers.
                  /*  if (total + read > 4294967295L) {
                        // Write as many bytes as we can before hitting the max size
                            Log.i(logTag, "4GB EXCEEDED!");
                        var i = 0
                        while (i < read && total <= 4294967295L) {
                            wavOut.write(buffer[i])
                            i++
                            total++
                        }
                    } else {*/
                        // Write out the entire read buffer
                        wavOut.write(buffer.array())
                        total += bufferSize.toLong()
                   // }

            } catch (e: Throwable) {
                //if (e::class in Exceptions) catchBlock(e) else throw e
                Log.i(logTag, e.message.toString());
            } finally {
                if (wavOut != null) {
                    try {
                        wavOut.close()
                    } catch (ex: IOException) {
                        Log.i(logTag, "ERROR DURING WAV CLOSE ")
                    }
                }
            }
            try {
                // This is not put in the try/catch/finally above since it needs to run
                // after we close the FileOutputStream
                updateWavHeader(file)
            } catch (ex: Throwable) {
              //  return arrayOf<Object>(ex)
                Log.i(logTag, ex.message.toString());
            }
            return file;
        }
            /**
             * Writes the proper 44-byte RIFF/WAVE header to/for the given stream
             * Two size fields are left empty/null since we do not yet know the final stream size
             *
             * @param out         The stream to write the header to
             * @param channelMask An AudioFormat.CHANNEL_* mask
             * @param sampleRate  The sample rate in hertz
             * @param encoding    An AudioFormat.ENCODING_PCM_* value
             * @throws IOException
             */
          //  @kotlin.Throws(IOException::class)
             fun writeWavHeader(out: OutputStream?, channelMask: Int, sampleRate: Int, encoding: Int) {
                val channels: Short
                channels = when (channelMask) {
                    AudioFormat.CHANNEL_IN_MONO -> 1
                    AudioFormat.CHANNEL_IN_STEREO -> 2
                    else -> throw IllegalArgumentException("Unacceptable channel mask")
                }
                val bitDepth: Short
                bitDepth = when (encoding) {
                    AudioFormat.ENCODING_PCM_8BIT -> 8
                    AudioFormat.ENCODING_PCM_16BIT -> 16
                    AudioFormat.ENCODING_PCM_FLOAT -> 32
                    else -> throw IllegalArgumentException("Unacceptable encoding")
                }
                if(out != null) {
                    writeWavHeader(out, channels, sampleRate, bitDepth)
                    //@TODO: add else throw
                }
            }

            /**
             * Writes the proper 44-byte RIFF/WAVE header to/for the given stream
             * Two size fields are left empty/null since we do not yet know the final stream size
             *
             * @param out        The stream to write the header to
             * @param channels   The number of channels
             * @param sampleRate The sample rate in hertz
             * @param bitDepth   The bit depth
             * @throws IOException
             */
            //@kotlin.Throws(IOException::class)
             fun writeWavHeader(out: OutputStream, channels: Short, sampleRate: Int, bitDepth: Short) {
                // Convert the multi-byte integers to raw bytes in little endian format as required by the spec
                val littleBytes: ByteArray = ByteBuffer
                        .allocate(14)
                        .order(ByteOrder.LITTLE_ENDIAN)
                        .putShort(channels)
                        .putInt(sampleRate)
                        .putInt(sampleRate * channels * (bitDepth / 8))
                        .putShort((channels * (bitDepth / 8)).toShort())
                        .putShort(bitDepth)
                        .array()

                // Not necessarily the best, but it's very easy to visualize this way
                out.write(byteArrayOf( // RIFF header
                        'R'.toByte(), 'I'.toByte(), 'F'.toByte(), 'F'.toByte(),  // ChunkID
                        0, 0, 0, 0,  // ChunkSize (must be updated later)
                        'W'.toByte(), 'A'.toByte(), 'V'.toByte(), 'E'.toByte(),  // Format
                        // fmt subchunk
                        'f'.toByte(), 'm'.toByte(), 't'.toByte(), ' '.toByte(),  // Subchunk1ID
                        16, 0, 0, 0,  // Subchunk1Size
                        1, 0,  // AudioFormat
                        littleBytes[0], littleBytes[1],  // NumChannels
                        littleBytes[2], littleBytes[3], littleBytes[4], littleBytes[5],  // SampleRate
                        littleBytes[6], littleBytes[7], littleBytes[8], littleBytes[9],  // ByteRate
                        littleBytes[10], littleBytes[11],  // BlockAlign
                        littleBytes[12], littleBytes[13],  // BitsPerSample
                        // data subchunk
                        'd'.toByte(), 'a'.toByte(), 't'.toByte(), 'a'.toByte(),  // Subchunk2ID
                        0, 0, 0, 0))
            }

            /**
             * Updates the given wav file's header to include the final chunk sizes
             *
             * @param wav The wav file to update
             * @throws IOException
             */
          //  @kotlin.Throws(IOException::class)
             fun updateWavHeader(wav: File) {
                val sizes: ByteArray = ByteBuffer
                        .allocate(8)
                        .order(ByteOrder.LITTLE_ENDIAN) // There are probably a bunch of different/better ways to calculate
                        // these two given your circumstances. Cast should be safe since if the WAV is
                        // > 4 GB we've already made a terrible mistake.
                        .putInt((wav.length() - 8) as Int) // ChunkSize
                        .putInt((wav.length() - 44) as Int) // Subchunk2Size
                        .array()
                var accessWave: RandomAccessFile? = null
                try {
                    accessWave = RandomAccessFile(wav, "rw")
                    // ChunkSize
                    accessWave.seek(4)
                    accessWave.write(sizes, 0, 4)

                    // Subchunk2Size
                    accessWave.seek(40)
                    accessWave.write(sizes, 4, 4)
                } catch (ex: IOException) {
                    // Rethrow but we still close accessWave in our finally
                    throw ex
                } finally {
                    if (accessWave != null) {
                        try {
                            accessWave.close()
                        } catch (ex: IOException) {
                            //
                        }
                    }
                }
            }
        }

