

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../ui_constants.dart';

class NotificationService extends GetxService {
 void notifyClient(String s) async {
    print("Notfying client: " + s);
    await Future.delayed(Duration(seconds: 1));
    Get.snackbar("Elementa info", s,
        backgroundColor: UiConstants.primaryColor,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM);
  }
}