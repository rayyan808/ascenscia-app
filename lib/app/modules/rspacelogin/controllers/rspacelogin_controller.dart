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
  void onInit() {
    super.onInit();
  }

  Future<void> login([String? url]) async {
    var sendUrl =
        url == null ? "https://community.researchspace.com/api/v1/" : url;
    print('the url in the login function is' + sendUrl);
    print('the token in the login function is ' + token);
    settingsService.setCredentials("RSpace", token, sendUrl);
    settingsService.saveCredentials();
    AppConfig.rootUrl = sendUrl;
    try {
      var auth = await experimentAPI.loadAPI("RSpace");
      if (!auth) throw "UNAUTHORIZED";
    } catch (e) {
      print("CAUGHT: $e");
      notificationService.notifyClientError("Check API Credentials");
      settingsService.setCredentials("empty", "empty", "empty");
      settingsService.setAPI("empty");
      settingsService.saveSettings();
      Get.offAndToNamed(Routes.ELN);
      Get.delete<RSpaceLoginController>();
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
