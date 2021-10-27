import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/data/api/auth_api.dart';
import 'package:elementa/app/routes/app_pages.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LoginController extends GetxController {
  var authApi = Get.find<AuthApi>();
  var settingsService = Get.find<SettingsService>();
  String username = "dev@elementalabs.com";
  String password = ":7LSHoA4";
  qrState QRState = qrState.closed;

  void openQR(){
    QRState = qrState.open;
    update();
  }

  void closeQR(){
    QRState = qrState.closed;
    update();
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

  void elementaLogin() async {
    try {
      //@TODO: Create elementaLogin function that returns 'auth'. Determine what auth value is, name?
      var auth = await authApi.elementaLogin(username, password);
      settingsService.currentUser = auth;
      Get.toNamed(Routes.HOME); //@TODO: Where to route after elementa login?
    } catch (ex) {
      Get.snackbar("Error", "Check your email and password",
          backgroundColor: UiConstants.redAccent, colorText: Colors.white);
    }
  }
}
