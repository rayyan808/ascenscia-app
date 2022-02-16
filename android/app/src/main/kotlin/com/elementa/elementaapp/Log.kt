package com.elementa.elementaapp
import android.util.Log
 class Log {
    fun i(logTag: String, msg: String){
        if(DEBUG_MODE) Log.i(logTag, msg)
    }
     fun e(logTag: String, err: String){
         if(DEBUG_MODE) Log.e(logTag, err)
     }
}