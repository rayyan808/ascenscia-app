import 'package:elementa/app/data/models/settings_model.dart';
import 'package:elementa/app/routes/app_pages.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_settings_screens/flutter_settings_screens.dart';
import 'package:get/get.dart';

class SplashController extends GetxController {
  Image? gif;
  @override
  void onInit() async {
    gif = Image.asset('assets/images/splashpretty.gif');
    //Find the same service instant
    SettingsService settingsService = Get.find();
    settingsService.loadSettings();
    await Settings.init();
    //@TODO: Load All ELN Assets here so there isn't lag post-splash
    await Future.delayed(Duration(seconds: 8));
    if (!settingsService.agreementSigned()) {
      Get.offAllNamed(Routes.AGREEMENT);
    } else if(settingsService.getSurveyVirgin()) {
      Get.offAllNamed(Routes.SURVEY);
    } else {
      Get.offAllNamed(Routes.ELEMENTALOGIN);
    }
    super.onInit();
  }
}
