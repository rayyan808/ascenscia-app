import 'dart:convert';
import 'dart:ui';
import 'package:elementa/app/data/models/auth_model.dart';
import 'package:elementa/app/data/models/settings_model.dart';
import 'package:elementa/app/routes/app_pages.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class SplashController extends GetxController {
  Image? gif;
  SettingsService settingsService = Get.put(SettingsService());
  @override
  void onInit() async {
    settingsService.loadSettings();
    gif = Image.asset('assets/images/splashpretty.gif');
    //@TODO: Load All ELN Assets here so there isn't lag post-splash
    await Future.delayed(Duration(seconds: 8));
    SettingsModel currentSettings = settingsService.currentSettings;
    if (currentSettings.surveyVirgin) {
      print("User is a survey virgin. Displaying Survey..");
      Get.offAllNamed(Routes.SURVEY);
    } else if (currentSettings.accessToken == "empty" ||
        currentSettings.rootURL == "empty") {
      print("Invalid ElEMENTA credentials [" +
          currentSettings.accessToken +
          " | " +
          currentSettings.rootURL +
          "], re-direct to main login.");
      Get.offAllNamed(Routes.ELEMENTALOGIN);
    } else {
      print(
          "User credentials verified from previous session...Automatically logging in");
    }
    super.onInit();
  }
}
