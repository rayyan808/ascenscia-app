import 'package:ascenscia/app/app_theme.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_settings_screens/flutter_settings_screens.dart';
import 'package:get/get.dart';

class SplashController extends GetxController {
  Image? gif;
  @override
  void onInit() async {
    gif = Image.asset('assets/images/ascenscia_splash_hq_5s.gif');
    //Find the same service instant
    SettingsService settingsService = Get.find();
    settingsService.loadSettings();
    debugPrint(settingsService.getElementaRefreshToken());
    debugPrint('the agreement bool is ${settingsService.agreementSigned()}');
    debugPrint('Darkmode is ${settingsService.getDarkMode()}');
    await Settings.init();
    setDarkMode(settingsService.getDarkMode());
    //@TODO: Load All ELN Assets here so there isn't lag post-splash
    await Future.delayed(Duration(seconds: 5));
    if (!settingsService.agreementSigned()) {
      Get.offAllNamed(Routes.AGREEMENT);
    } else {
      Get.offAllNamed(Routes.ELEMENTALOGIN);
    }
    super.onInit();
    Get.delete<SplashController>();
  }

  void setDarkMode(bool darkMode){
    Get.changeTheme(!darkMode? appMainTheme : appDarkTheme);
  }
}
