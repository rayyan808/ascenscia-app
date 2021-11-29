import 'package:elementa/app/app_config.dart';
import 'package:elementa/app/data/api/auth_api.dart';
import 'package:elementa/app/data/models/settings_model.dart';
import 'package:elementa/app/routes/app_pages.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RSpaceLoginController extends GetxController {
  SettingsService settingsService = Get.find();
  var token = "";

  @override
  void onInit(){
    super.onInit();
  }

  Future<void> login() async {
    SettingsModel currentSettings = settingsService.loadSettings();
    settingsService.setCredentials(token,"https://community.researchspace.com/api/v1/");
    settingsService.setAPI("RSpace");
    settingsService.saveSettings();
    AppConfig.rootUrl = currentSettings.rootURL;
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
