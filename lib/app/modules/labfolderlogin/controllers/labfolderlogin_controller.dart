import 'dart:convert';

import 'package:elementa/app/app_config.dart';
import 'package:elementa/app/data/models/settings_model.dart';
import 'package:elementa/app/routes/app_pages.dart';
import 'package:elementa/app/services/network_service.dart';
import 'package:elementa/app/services/notification_service.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:elementa/app/app_api_url.dart';
import 'package:sprintf/sprintf.dart';

class LabFolderController extends GetxController {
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
    //POST
    //@TODO: Put this inside a login area
    print("logging into labfolder..");

    settingsService.setCredentials(
        "LabFolder", "empty", "https://eln.labfolder.com/api/v2/");
    AppConfig.rootUrl = "https://eln.labfolder.com/api/v2/";
    var networkService = Get.put(NetworkService());
    try {
      var response = await networkService.post(LabFolderApi.login,
          body: jsonEncode({"user": username, "password": password}));
      if (response.data['token'] == null) {
        throw "Invalid Token";
      } else {
        settingsService.setCredentials("LabFolder", response.data['token'],
            "https://eln.labfolder.com/api/v2/");
        Get.offAndToNamed(Routes.HOME);
      }
    } catch (e) {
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
