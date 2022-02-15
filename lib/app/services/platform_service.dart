import 'dart:ffi';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:get/get.dart';

class PlatformService extends GetxService {
  static const platformChannel = const MethodChannel('elementa.api/platform');
  static const mainChannel = const MethodChannel('elementa.api/mainactivity');
  PlatformService() {
    platformChannel.setMethodCallHandler(platformMethodCallHandler);
    mainChannel.setMethodCallHandler(mainChannelMethodCallHandler);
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
  /* Handles callbacks and sends STRICTLY from the Main Activity channel */
  Future<dynamic> mainChannelMethodCallHandler(MethodCall methodCall) async {
    switch (methodCall.method) {
      case "callbackMethod":
        var data = methodCall.arguments as int;

        break;
      case "callbackMethod":
        var data = methodCall.arguments as bool;
        
        break;
      default: 
        break;
    }
  }
  void startService(){
    mainChannel.invokeMethod("startService");
  }
  Future<bool> checkAllPermissions() async {
    return await mainChannel.invokeMethod("checkAllPermissions");
  }
  void setSilenceWindow(double val) {
    platformChannel.invokeMethod("setSilenceWindow", val / 10);
  }
  void setVADAggressiveness(String val){
    if(Platform.isAndroid) { mainChannel.invokeMethod("setVADAggressiveness", val);} else { platformChannel.invokeMethod("setVADAggressiveness", val); }
    
  }
  void setNoteCutoff(int val){
    if(Platform.isAndroid) { mainChannel.invokeMethod("setNoteCutoff", val);} else { platformChannel.invokeMethod("setNoteCutoff", val); }
  }
   void setGapLimit(int val){
    if(Platform.isAndroid) { mainChannel.invokeMethod("setGapLimit", val);} else { platformChannel.invokeMethod("setGapLimit", val); }
  }
  void setLowPass(double val) {
    platformChannel.invokeMethod("setLowPass", val * 0.01);
  }
  Future<bool> isInternetAvailable() async {
    final bool result = await platformChannel.invokeMethod("isInternetAvailable");
    return result;
  }
  Future<bool> startBluetoothManager() async {
    return await mainChannel.invokeMethod("startBluetoothManager");
  }
   Future<bool> isActivityInternetAvailable() async {
    print("Checking internet..");
    if(Platform.isIOS == true) { return isInternetAvailable(); } //iOS doesn't need isolated activity channels
    final bool result = await mainChannel.invokeMethod("isInternetAvailable");
    return result;
  }
  Future<double> getAverageVoiceVolume(){
    return platformChannel.invokeMethod("getAverageVoiceVolume") as Future<double>;
  }
}
