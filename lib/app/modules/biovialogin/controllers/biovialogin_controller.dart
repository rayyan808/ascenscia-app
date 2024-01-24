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

  @override
  void onInit() {
    super.onInit();
  }

  void login() async {
    settingsService.setCredentials(
        "Biovia", "empty", "https://sandbox.sciencecloud.com/");
    AppConfig.rootUrl = "https://sandbox.sciencecloud.com/";
    var res = await notebookAPI
        .loadAPI("Biovia", {"user": username.removeAllWhitespace, "password": password.removeAllWhitespace});
    if (res) {
      settingsService.setCredentials("Biovia", notebookAPI.getToken(),
          "https://sandbox.sciencecloud.com/");
      Get.offAndToNamed(Routes.HOME);
      Get.delete<BioviaLoginController>();
    } else {
      notificationService.notifyClientError("Login Failed.");
      settingsService.setCredentials("empty", "empty", "empty");
      Get.offAndToNamed(Routes.ELN);
    }
  }
}
