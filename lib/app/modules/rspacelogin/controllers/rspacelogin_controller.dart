import 'package:elementa/app/app_config.dart';
import 'package:elementa/app/data/api/notebook_api.dart';
import 'package:elementa/app/routes/app_pages.dart';
import 'package:elementa/app/services/notification_service.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class RSpaceLoginController extends GetxController {
  SettingsService settingsService = Get.find();
  NotificationService notificationService = Get.find();
  NotebookAPI notebookAPI = Get.find();
  var token = "";
  @override
  void onInit() {
    super.onInit();
  }

  Future<void> login(String sendUrl) async {
    print('the url in the login function is' + sendUrl);
    print('the token in the login function is ' + token);
    settingsService.setCredentials("RSpace", token, sendUrl);
    settingsService.saveCredentials();
    AppConfig.rootUrl = sendUrl;
    print("new root url: ${AppConfig.rootUrl}");
    try {
      var auth = await notebookAPI.loadAPI("RSpace");
      if (!auth) throw "UNAUTHORIZED";
    } catch (e) {
      print("CAUGHT: $e");
      AppConfig.rootUrl = "";
      notificationService.notifyClientError("Check API Credentials");
      settingsService.setCredentials("empty", "empty", "empty");
      settingsService.setAPI("empty");
      settingsService.saveSettings();
      Get.offAndToNamed(Routes.ELN);
      Get.delete<RSpaceLoginController>();
      return;
    }
    Get.offAndToNamed(Routes.HOME);
  }

  void notifyClient(String category, String message, Color c) async {
    await Future.delayed(Duration(seconds: 1));
    Get.snackbar(
      category, message,
      backgroundColor: c,
      colorText: Colors.white,
      snackPosition: SnackPosition.TOP,
      shouldIconPulse: true,
      duration: (Duration(seconds: 2)),
      //animationDuration: (Duration(seconds: 1))
    );
  }
}
