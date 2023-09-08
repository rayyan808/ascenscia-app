package com.ascenscia.ascenscia

import android.Manifest
import android.app.Activity
import android.content.Context
import android.os.Build
import android.util.Log
import androidx.annotation.RequiresApi
import pub.devrel.easypermissions.EasyPermissions
import pub.devrel.easypermissions.PermissionRequest

class PermissionManager(ctx: Context, act: Activity) : EasyPermissions.PermissionCallbacks {
    private val logTag = javaClass.simpleName
    private val context : Context = ctx;
    private val activity : Activity = act;
    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        EasyPermissions.onRequestPermissionsResult(requestCode, permissions, grantResults)
    }

    override fun onPermissionsGranted(requestCode: Int, perms: MutableList<String>) {
        Log.i(logTag,"All permissions granted by user. Code: $requestCode")
    }

    override fun onPermissionsDenied(requestCode: Int, perms: MutableList<String>) {
        Log.i(logTag,"All permissions denied by user. Code: $requestCode")
        //@TODO: Display Error Dialogue
    }
    /* Exposes this function to allow other activities to batch check all permissions*/
    fun checkAllPermissions(): Boolean {
        val perms =
            arrayOf(
                Manifest.permission.READ_EXTERNAL_STORAGE,
                Manifest.permission.READ_MEDIA_AUDIO,
                Manifest.permission.READ_MEDIA_IMAGES,
                Manifest.permission.WRITE_EXTERNAL_STORAGE,
                Manifest.permission.MANAGE_EXTERNAL_STORAGE,
                Manifest.permission.REQUEST_IGNORE_BATTERY_OPTIMIZATIONS,
                Manifest.permission.BLUETOOTH,
                Manifest.permission.BLUETOOTH_ADMIN,
                Manifest.permission.BLUETOOTH_CONNECT,
                Manifest.permission.ACCESS_WIFI_STATE,
                Manifest.permission.RECORD_AUDIO,
                Manifest.permission.WAKE_LOCK
            )
        if (EasyPermissions.hasPermissions(context, *perms)) {
            Log.i(logTag, "[Permission Manager] Permission check passed.")
            return true
        } else {
            Log.i(logTag, "[Permission Manager] Requesting permission...")
            val req: PermissionRequest = PermissionRequest.Builder(activity, 69, *perms).build()
            EasyPermissions.requestPermissions(req)
            return false //@TODO: Recursive calling until user accepts
            //return false
        }
    }

    fun checkBluetoothPermissions() {
        val perms =
            arrayOf(
                Manifest.permission.BLUETOOTH,
                Manifest.permission.BLUETOOTH_ADMIN,
                Manifest.permission.BLUETOOTH_CONNECT
            )
        if (EasyPermissions.hasPermissions(context, *perms)) {
            Log.i(logTag, "[Permission Manager] Permission check passed.")
        } else {
            Log.i(logTag, "[Permission Manager] Requesting permission...")
            val req: PermissionRequest = PermissionRequest.Builder(activity, 69, *perms).build()
            EasyPermissions.requestPermissions(req)
            //return false
        }
    }
}