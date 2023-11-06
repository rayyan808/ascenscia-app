import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../ui_constants.dart';

class NotificationService extends GetxService {
  void notifyClient(String s) async {
    debugPrint("Notfying client: " + s);
    Get.snackbar("Message: ", s,
        duration: Duration(seconds: 2),
        margin: EdgeInsets.all(10),
        backgroundColor: UiConstants.primaryColor,
        colorText: Colors.white,
        forwardAnimationCurve: Curves.bounceIn,
        snackPosition: SnackPosition.TOP);
  }

  void notifyClientError(String s) async {
    debugPrint("Notfying client: " + s);
    Get.snackbar("Message: ", s,
        duration: Duration(seconds: 3),
        backgroundColor: Colors.red,
        margin: EdgeInsets.all(10),
        instantInit: true,
        colorText: Colors.white,
        forwardAnimationCurve: Curves.bounceIn,
        snackPosition: SnackPosition.TOP);
  }

  void notifyClientSuccess(String s) async {
    debugPrint("Notfying client: " + s);
    Get.snackbar("Message: ", s,
        duration: Duration(seconds: 2),
        margin: EdgeInsets.all(10),
        backgroundColor: Color.fromARGB(255, 5, 130, 9),
        colorText: Colors.white,
        forwardAnimationCurve: Curves.bounceIn,
        snackPosition: SnackPosition.TOP);
  }

  void notifyClientNegative(String s) async {
    debugPrint("Notfying client: " + s);
    Get.snackbar("Message: ", s,
        duration: Duration(seconds: 2),
        backgroundColor: UiConstants.primaryColor,
        colorText: Colors.orangeAccent,
        snackPosition: SnackPosition.TOP);
  }
}
