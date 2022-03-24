import 'dart:ffi';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:get/get.dart';

class PlatformService extends GetxService {
  static const platformChannel = const MethodChannel('elementa.api/platform');
  PlatformService() {
    platformChannel.setMethodCallHandler(platformMethodCallHandler);
  }
   Future<dynamic> platformMethodCallHandler(MethodCall methodCall) async {
    switch (methodCall.method) {
      case "averageVolume":
        var data = methodCall.arguments as int;

        break;
      case "connectStatus":
        var data = methodCall.arguments as bool;
        
        break;
      default: 
        break;
    }
  }
  void startService(){
    platformChannel.invokeMethod("startService");
  }
  Future<bool> checkAllPermissions() async {
    return await platformChannel.invokeMethod("checkAllPermissions");
  }
  Future<bool> checkAccessibilityPermission() async {
    return await platformChannel.invokeMethod("checkAccessibilityPermission");
  }
  void navigateToAccessibility(){
    platformChannel.invokeMethod("navigateToAccessibility");
  }
  void setBTProfile(String val){
    platformChannel.invokeMethod("setBTProfile", val);
  }
  void setSilenceWindow(double val) {
    platformChannel.invokeMethod("setSilenceWindow", val / 10);
  }
  void setVADAggressiveness(String val){
     platformChannel.invokeMethod("setVADAggressiveness", val);
  }
  void setNoteCutoff(int val){
    if(Platform.isAndroid) { platformChannel.invokeMethod("setNoteCutoff", val * 6);} else { platformChannel.invokeMethod("setNoteCutoff", val); }
  }
   void setGapLimit(int val){
     platformChannel.invokeMethod("setGapLimit", val);
  }
  void setLowPass(double val) {
    platformChannel.invokeMethod("setLowPass", val * 0.01);
  }
  Future<bool> isInternetAvailable() async {
    final bool result = await platformChannel.invokeMethod("isInternetAvailable");
    return result;
  }
  /* Only invoked for Android */
  Future<bool> startBluetoothManager() async {
    return await platformChannel.invokeMethod("startBluetoothManager");
  }
  void redirectToBluetoothSettings() async {
    platformChannel.invokeMethod("redirectToBluetoothSettings");
  }
  Future<double> getAverageVoiceVolume(){
    return platformChannel.invokeMethod("getAverageVoiceVolume") as Future<double>;
  }
}
