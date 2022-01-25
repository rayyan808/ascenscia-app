import 'dart:ffi';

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

  void setSilenceWindow(double val) {
    platformChannel.invokeMethod("setSilenceWindow", val / 10);
  }

  void setLowPass(double val) {
    platformChannel.invokeMethod("setLowPass", val * 0.01);
  }
  Future<bool> isInternetAvailable() async {
    final bool result = await platformChannel.invokeMethod("isInternetAvailable");
    return result;
  }
  Future<double> getAverageVoiceVolume(){
    return platformChannel.invokeMethod("getAverageVoiceVolume") as Future<double>;
  }
}
