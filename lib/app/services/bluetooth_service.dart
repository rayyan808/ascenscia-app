import 'dart:html';
import 'dart:io';

import 'package:elementa/app/data/models/auth_model.dart';
import 'package:elementa/app/data/models/settings_model.dart';
import 'package:elementa/app/data/models/user_model.dart';
import 'package:elementa/app/services/notification_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/get_state_manager.dart';
import 'dart:convert';
import 'package:path_provider/path_provider.dart';
import 'package:get_storage/get_storage.dart';

class BluetoothService extends GetxService { 
  static const bluetoothChannel = const MethodChannel('elementa.api/bluetooth');
  NotificationService notificationService = Get.find();
   /*================================================= METHOD HANDLERS FOR API ========================================================== */
  /*This function handles the Callback between Native Code and Dart  */
  Future<dynamic> bluetoothMethodCallHandler(MethodCall methodCall) async {
    switch (methodCall.method) {
      case "activateBluetooth":
        print("WTF just happened");
        break;
      case "bluetoothConnected":
        notificationService.notifyClient("BT connected!");
        break;
      case "bluetoothDisconnected":
        notificationService.notifyClient("BT Disconnected.");
        break;
      case "bluetoothConnecting":
        notificationService.notifyClient("BT Connecting..");
        return "Nothing";
      default:
        return "Nothing";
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
}