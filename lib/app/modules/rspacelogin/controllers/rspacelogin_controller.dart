import 'package:ascenscia/app/app_config.dart';
import 'package:ascenscia/app/data/api/notebook_api.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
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
    debugPrint('the url in the login function is' + sendUrl);
    debugPrint('the token in the login function is ' + token);
    settingsService.setElnCredentials("RSpace", token, sendUrl);
    settingsService.saveCredentials();
    AppConfig.rootUrl = sendUrl;
    try {
      var auth = await notebookAPI.loadAPI("RSpace", {"token": token});
      if (!auth) throw "UNAUTHORIZED";
    } catch (e) {
      debugPrint("CAUGHT: $e");
      AppConfig.rootUrl = "";
      notificationService.notifyClientError("Check API Credentials");
      settingsService.setElnCredentials("empty", "empty", "empty");
      settingsService.setAPI("empty");
      settingsService.saveSettings();
      await Get.delete<RSpaceLoginController>();
      await Get.offAndToNamed(Routes.ELN);
      return;
    }
    Get.offAndToNamed(Routes.HOME);
  }
}
