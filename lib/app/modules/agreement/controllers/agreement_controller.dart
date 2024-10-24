import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

class AgreementController extends GetxController {
  SettingsService settingsService = Get.find();

  @override
  void onInit() async {
    super.onInit();
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {}

  void agreed() async {
    settingsService.setAgreementSigned(true);
    settingsService.saveSettings();
    Navigator.restorablePushNamedAndRemoveUntil(
        Get.context!, Routes.ELEMENTALOGIN, (route) => false);
  }
}
