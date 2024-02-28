import 'package:ascenscia/app/app_api_url.dart';
import 'package:ascenscia/app/app_config.dart';
import 'package:ascenscia/app/data/api/notebook_api.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BioviaLoginController extends GetxController {
  NotebookAPI notebookAPI = Get.find<NotebookAPI>();
  SettingsService settingsService = Get.find();
  NetworkService networkService = Get.find();
  NotificationService notificationService = Get.find();
  String username = "";
  String password = "";
  String url = BioviaApi.standardBioviaUrl;

  @override
  void onInit() {
    super.onInit();
  }

  void login() async {
    settingsService.setCredentials(
        "Biovia", "empty", url);
    AppConfig.rootUrl = url;
    var res = await notebookAPI
        .loadAPI("Biovia", {"user": username.removeAllWhitespace, "password": password.removeAllWhitespace});
    if (res) {
      settingsService.setCredentials("Biovia", notebookAPI.getToken(),
          url);
      settingsService.saveCredentials();
      Get.offAndToNamed(Routes.HOME);
      Get.delete<BioviaLoginController>();
    } else {
      notificationService.notifyClientError("Login Failed.");
      settingsService.setCredentials("empty", "empty", "empty");
      AppConfig.rootUrl = "";
      settingsService.setAPI("empty");
      settingsService.saveSettings();
      Get.offAndToNamed(Routes.ELN);
      Get.delete<BioviaLoginController>();
    }
  }
}
