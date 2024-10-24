import 'package:ascenscia/app/app_theme.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

class SplashController extends GetxController {
  Image? gif;
  @override
  void onInit() async {
    gif = Image.asset('assets/images/ascenscia_splash_hq_5s.gif');
    //Find the same service instant
    SettingsService settingsService = Get.find();
    settingsService.loadSettings();
    //@TODO: Load All ELN Assets here so there isn't lag post-splash
    await Future.delayed(Duration(seconds: 5));
    setDarkMode(settingsService.getDarkMode());

    if (!settingsService.agreementSigned()) {
      Navigator.restorablePushNamedAndRemoveUntil(
          Get.context!, Routes.AGREEMENT, (route) => false);
    } else {
      Navigator.restorablePushNamedAndRemoveUntil(
          Get.context!, Routes.ELEMENTALOGIN, (route) => false);
    }
    super.onInit();
    Get.delete<SplashController>();
  }

  void setDarkMode(bool darkMode) {
    Get.changeTheme(!darkMode ? appMainTheme : appDarkTheme);
  }
}
