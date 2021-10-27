import 'package:elementa/app/data/api/auth_api.dart';
import 'package:elementa/app/routes/app_pages.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ElementaLoginController extends GetxController {
  var authApi = Get.find<AuthApi>();
  var settingsService = Get.find<SettingsService>();
  String username = "TestLogin";
  String password = "0000000000";
  bool qrOpen = false;

  flip() {
    qrOpen = !qrOpen;
  }

  void login() async {
    try {
      var auth = await authApi.login(username, password);
      settingsService.currentUser = auth;
      Get.toNamed(Routes.HOME);
    } catch (ex) {
      Get.snackbar("Error", "Check your email and password",
          backgroundColor: UiConstants.redAccent, colorText: Colors.white);
    }
  }
}
