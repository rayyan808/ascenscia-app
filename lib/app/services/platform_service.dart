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
}
