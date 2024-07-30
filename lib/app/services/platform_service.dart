import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'dart:io' as io;

class PlatformService extends GetxService {
  static const platformChannel = const MethodChannel('ascenscia.api/platform');

  Future<bool> startService() async {
    debugPrint("Starting Android Service..");
    return await platformChannel.invokeMethod("startService");
  }

  Future<bool> cancelWakeword() async {
    return await platformChannel.invokeMethod("cancelWakeword");
  }

  Future<bool> stopProtocolMode() async {
    var stopped = await platformChannel.invokeMethod("stopProtocolMode");
    return stopped;
  }

  void startProtocolMode(String currentLanguage, String luisAppID) async {
    //If android, the service should be started first
    if (io.Platform.isAndroid) await startService();
    platformChannel.invokeMethod("startProtocolMode",
        {"currentLanguage": currentLanguage, "luisAppID": luisAppID});
  }

  Future<void> startTableMode(String currentLanguage, String luisAppID) async {
    //If android, the service should be started first
    if (io.Platform.isAndroid) await startService();
    print("[Platform Service] Calling Start Table Mode..");
    await platformChannel.invokeMethod("startTableMode",
        {"currentLanguage": currentLanguage, "luisAppID": luisAppID});
  }

  Future<bool> stopTableMode() async {
    var stopped = await platformChannel.invokeMethod("stopTableMode");
    return stopped;
    
  }

  Future<bool> checkAllPermissions() async {
    return await platformChannel.invokeMethod("checkAllPermissions");
  }

  void setIsInternetAvailable(bool val) {
    platformChannel.invokeMethod("isInternetAvailable", val);
  }

  void setBTProfile(String val) {
    platformChannel.invokeMethod("setBTProfile", val);
  }

  void setSilenceWindow(double val) {
    platformChannel.invokeMethod("setSilenceWindow", val / 10);
  }

  void setVADAggressiveness(String val) {
    platformChannel.invokeMethod("setVADAggressiveness", val);
  }

  void setNoteCutoff(int val) {
    if (Platform.isAndroid) {
      platformChannel.invokeMethod("setNoteCutoff", val * 6);
    } else {
      platformChannel.invokeMethod("setNoteCutoff", val);
    }
  }

  void setGapLimit(int val) {
    platformChannel.invokeMethod("setGapLimit", val);
  }

  void setLowPass(double val) {
    platformChannel.invokeMethod("setLowPass", val * 0.01);
  }

  /* Only invoked for Android */
  Future<bool> startBluetoothManager() async {
    return await platformChannel.invokeMethod("startBluetoothManager");
  }

  void redirectToBluetoothSettings() async {
    platformChannel.invokeMethod("redirectToBluetoothSettings");
  }

  Future<double> getAverageVoiceVolume() {
    return platformChannel.invokeMethod("getAverageVoiceVolume")
        as Future<double>;
  }
}
