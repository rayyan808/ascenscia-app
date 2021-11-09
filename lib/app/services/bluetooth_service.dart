
import 'package:elementa/app/services/notification_service.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/get_state_manager.dart';

class BluetoothService extends GetxService { 
  static const bluetoothChannel = const MethodChannel('elementa.api/bluetooth');
  NotificationService notificationService = Get.find();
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
        print("Recieved undefined Method Call at Bluetooth Service.");
        break;
    }
  }
  Future<bool> attemptSwitch() async {
    try {
      final String result = await bluetoothChannel.invokeMethod('activateBluetooth'); 
      print('Bluetooth System response: $result %');
      return true;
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
      notificationService.notifyClientError("BT disconnected");
      break;
      case "UNSUPPORTED":
      notificationService.notifyClientError("Your OS does not support BT Recording");
      break;
      case "UNDISCOVERED":
      notificationService.notifyClientNegative("No suitable BT Device found. Re-connect.");
      break;
    }
  }
}