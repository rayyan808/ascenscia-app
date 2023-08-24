import 'package:ascenscia/app/app_config.dart';
import 'package:ascenscia/app/data/api/notebook_api.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LabOperatorController extends GetxController {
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
        "LabOperator", "empty", "https://laboperator.labforward.app/");
    AppConfig.rootUrl = "https://laboperator.labforward.app/";
    var res = await notebookAPI
        .loadAPI("LabOperator", {"user": username, "password": password});
    if (res) {
      settingsService.setCredentials("LabOperator", notebookAPI.getToken(),
          "https://laboperator.labforward.app/");
      print('TOKEN! ${notebookAPI.getToken()}');

      // SET NEW ROOT URL BECAUSE WE LOGGED IN SUCCESFULLY
      AppConfig.rootUrl = "https://laboperator.labforward.app/api/v2/ascenscia";
      Get.offAndToNamed(Routes.HOME);
      Get.delete<LabOperatorController>();
    } else {
      notificationService.notifyClientError("Login Failed.");
      settingsService.setCredentials("empty", "empty", "empty");
      Get.offAndToNamed(Routes.ELN);
    }
  }
}
