import 'package:ascenscia/app/app_config.dart';
import 'package:ascenscia/app/data/api/notebook_api.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ElabFTWLoginController extends GetxController {
  NotebookAPI notebookAPI = Get.find<NotebookAPI>();
  SettingsService settingsService = Get.find();
  NetworkService networkService = Get.find();
  NotificationService notificationService = Get.find();
  String connectionUrl = "";
  String apiKey = "";

  @override
  void onInit() {
    super.onInit();
  }

  Future<void> login() async {
    settingsService.setElnCredentials("ElabFTW", apiKey.removeAllWhitespace,
        connectionUrl.removeAllWhitespace);
    settingsService.saveCredentials();
    AppConfig.rootUrl = connectionUrl;
    try {
      var auth = await notebookAPI.loadAPI("ElabFTW", connectionUrl);
      if (!auth) throw "UNAUTHORIZED";
    } catch (e) {
      debugPrint("CAUGHT: $e");
      AppConfig.rootUrl = "";
      notificationService.notifyClientError("Check API Credentials");
      settingsService.setElnCredentials("empty", "empty", "empty");
      settingsService.setAPI("empty");
      settingsService.saveSettings();
      Get.offAndToNamed(Routes.ELN);
      Get.delete<ElabFTWLoginController>();
      return;
    }
    Get.offAndToNamed(Routes.HOME);
  }
}
