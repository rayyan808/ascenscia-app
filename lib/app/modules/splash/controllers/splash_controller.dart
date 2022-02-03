import 'package:elementa/app/data/models/settings_model.dart';
import 'package:elementa/app/routes/app_pages.dart';
import 'package:elementa/app/services/settings_cache_provider.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_settings_screens/flutter_settings_screens.dart';
import 'package:get/get.dart';

class SplashController extends GetxController {
  Image? gif;
  @override
  void onInit() async {
    //Find the same service instant
    SettingsService settingsService = Get.find();
    await Settings.init();
    gif = Image.asset('assets/images/splashpretty.gif');
    //@TODO: Load All ELN Assets here so there isn't lag post-splash
    await Future.delayed(Duration(seconds: 8));
    SettingsModel currentSettings = settingsService.loadSettings();
    if (currentSettings.surveyVirgin){
      print("User needs to agree and do the survey");
      Get.offAllNamed(Routes.AGREEMENT);
    } else {
      print("User is not a survey virgin. Going straight to Elementa log in");
      Get.offAllNamed(Routes.ELEMENTALOGIN);
    }
    super.onInit();
  }
}
