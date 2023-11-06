
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
//@deprecated 
class BluetoothService extends GetxService { 
  /*
  static const bluetoothChannel = const MethodChannel('elementa.api/bluetooth');
  NotificationService notificationService = Get.find();
  bool deviceSupported = true;
  bool isAdapterReady = false;
  bool isHeadsetReady = false;
   /*================================================= METHOD HANDLERS FOR API ========================================================== */
  void init() async {
     bluetoothChannel.setMethodCallHandler(bluetoothMethodCallHandler);
  }
  /*This function handles the Callback between Native Code and Dart  */
  Future<dynamic> bluetoothMethodCallHandler(MethodCall methodCall) async {
    switch (methodCall.method) {
      case "status":
        handleStatusChange(methodCall.arguments);
        break;
      default:
        debugPrint("Recieved undefined Method Call at Bluetooth Service.");
        break;
    }
  }
  /* Sets the Bluetooth Toggle boolean value according to native response
  Disables the Toggle Switch if the device does not support Bluetooth Recording */
  Future<bool?> attemptSwitch() async {
    try {
      final String result = await bluetoothChannel.invokeMethod('activateBluetooth'); 
      debugPrint("Native returned: $result");
      switch(result){
        case "UNSUPPORTED":
        notificationService.notifyClientError("BT Adapter turned off");
        deviceSupported = false;
        return null; //Disable Toggle 
        case "CONNECTED":
        notificationService.notifyClientSuccess("BT Headset connected!");
        return true;
        case "CONNECTING":
        notificationService.notifyClient("Connecting to BT Headset..");
        return null; //Disable Toggle
        case "DISCONNECTED":
        notificationService.notifyClientNegative("BT Headset not/dis-connected");
        return false;
        default:
        return false;
      }
    } on PlatformException catch (e) {
      print(e.message);
      return false;
    }
  }
  void handleStatusChange(String value){
    switch(value) {
      case "CONNECTED":
      notificationService.notifyClientSuccess("BT connected!");
      break;
      case "DISCONNECTED":
      notificationService.notifyClientNegative("BT is not connected");
      break;
      case "CONNECTING":
      notificationService.notifyClient("BT Connecting..");
      break;
      case "ERROR":
      notificationService.notifyClientError("BT ERROR");
      break;
      case "UNSUPPORTED":
      notificationService.notifyClientError("Your OS does not support BT Recording");
      break;
      case "UNDISCOVERED":
      notificationService.notifyClientNegative("No suitable BT Device found. Re-connect.");
      break;
    }
  }*/
}