import 'package:elementa/app/app_config.dart';
import 'package:elementa/app/data/api/experiment_api.dart';
import 'package:elementa/app/data/models/settings_model.dart';
import 'package:elementa/app/routes/app_pages.dart';
import 'package:elementa/app/services/network_service.dart';
import 'package:elementa/app/services/notification_service.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:elementa/app/app_api_url.dart';
import 'package:sprintf/sprintf.dart';
class RSpaceLoginController extends GetxController {
  SettingsService settingsService = Get.find();
  NetworkService networkService = Get.find();
  NotificationService notificationService = Get.find();
  ExperimentAPI experimentAPI = Get.find();
  var token = "";

  @override
  void onInit(){
    super.onInit();
  }

  Future<void> login() async {
    SettingsModel currentSettings = settingsService.loadSettings();
    settingsService.setCredentials("RSpace", token,"https://community.researchspace.com/api/v1/");
    try { 
      var auth = await experimentAPI.loadAPI("RSpace");
      if(!auth) throw "UNAUTHORIZED";
      var response = await networkService.get(sprintf(RSpaceApi.status,[]));
      print(response);
    } catch (e) {
      print("CAUGHT: $e");
      notificationService.notifyClientError("Check API Credentials");
      settingsService.setCredentials("empty", "empty", "empty");
      settingsService.setAPI("empty");
      settingsService.saveSettings();
      Get.offAndToNamed(Routes.ELN);
      return;
    }
    Get.offAndToNamed(Routes.HOME);
  }


  Future<void> loginCustom(String url) async {
    SettingsModel currentSettings = settingsService.loadSettings();
    settingsService.setCredentials("RSpace", token, url);
    try {
      var auth = await experimentAPI.loadAPI("RSpace");
      if(!auth) throw "UNAUTHORIZED";
      var response = await networkService.get(sprintf(RSpaceApi.status,[]));
      print(response);
    } catch (e) {
      print("CAUGHT: $e");
      notificationService.notifyClientError("Check API Credentials");
      settingsService.setCredentials("empty", "empty", "empty");
      settingsService.setAPI("empty");
      settingsService.saveSettings();
      Get.offAndToNamed(Routes.ELN);
      return;
    }
    Get.offAndToNamed(Routes.HOME);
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
