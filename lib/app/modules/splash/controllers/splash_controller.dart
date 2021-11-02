import 'package:elementa/app/data/models/settings_model.dart';
import 'package:elementa/app/routes/app_pages.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

class SplashController extends GetxController {
  Image? gif;
  @override
  void onInit() async {
    //Find the same service instant
    SettingsService settingsService = Get.find();
    settingsService.loadSettings();
    Get.put(settingsService);
    gif = Image.asset('assets/images/splashpretty.gif');
    //@TODO: Load All ELN Assets here so there isn't lag post-splash
    await Future.delayed(Duration(seconds: 8));
    SettingsModel currentSettings = settingsService.currentSettings;
    if (currentSettings.surveyVirgin) {
      print("User is a survey virgin. Displaying Survey..");
      Get.offAllNamed(Routes.SURVEY);
    } else {
      print("User is not a survey virgin. Going straight to Elementa log in");
      Get.offAllNamed(Routes.ELEMENTALOGIN);
    }
    super.onInit();
  }
}
