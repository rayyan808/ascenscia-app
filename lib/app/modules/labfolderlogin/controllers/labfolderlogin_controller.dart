import 'package:elementa/app/app_config.dart';
import 'package:elementa/app/data/api/experiment_api.dart';
import 'package:elementa/app/routes/app_pages.dart';
import 'package:elementa/app/services/network_service.dart';
import 'package:elementa/app/services/notification_service.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LabFolderController extends GetxController {
  ExperimentAPI experimentAPI = Get.find<ExperimentAPI>();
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
        "LabFolder", "empty", "https://eln.labfolder.com/api/v2/");
    AppConfig.rootUrl = "https://eln.labfolder.com/api/v2/";
    var res = await experimentAPI.loadAPI("LabFolder", {"user": username, "password": password});
    if(res){
        settingsService.setCredentials("LabFolder", experimentAPI.getToken(),
            "https://eln.labfolder.com/api/v2/");
        Get.offAndToNamed(Routes.HOME); 
        Get.delete<LabFolderController>(); 
    } else {
      notificationService.notifyClientError("Login Failed.");
      settingsService.setCredentials("empty", "empty", "empty");
      Get.offAndToNamed(Routes.ELN);
    }
  }

  void notifyClient(String category, String message, Color c) async {
    await Future.delayed(Duration(seconds: 1));
    Get.snackbar(
      category, message,
      backgroundColor: c,
      colorText: Colors.white,
      snackPosition: SnackPosition.TOP,
      shouldIconPulse: true,
      duration: (Duration(seconds: 2)),
      //animationDuration: (Duration(seconds: 1))
    );
  }
}
