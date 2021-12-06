import 'package:elementa/app/app_api_url.dart';
import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/data/api/auth_api.dart';
import 'package:elementa/app/app_config.dart';
import 'package:elementa/app/data/models/settings_model.dart';
import 'package:elementa/app/routes/app_pages.dart';
import 'package:elementa/app/services/network_service.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class QRLoginController extends GetxController {
  var authApi = Get.find<AuthApi>();
  SettingsService settingsService = Get.find();
  NetworkService networkService = Get.find();
  String username = "dev@elementalabs.com";
  String password = ":7LSHoA4";
  int userID = 0;
  qrState QRState = qrState.closed;

  @override
  void onInit() async {
    SettingsModel currentSettings = settingsService.loadSettings();
    if (currentSettings.accessToken == "empty" ||
        currentSettings.rootURL == "empty") {
      print("User hasn't used QR yet [" +
          currentSettings.accessToken +
          " | " +
          currentSettings.rootURL +
          "], re-direct to main qr.");
    } else {
      print(
          "User credentials verified from previous session...Automatically logging in");
      Get.offAllNamed(Routes.HOME);
    }
  }

  void openQR() {
    QRState = qrState.open;
    update();
  }

  void closeQR() {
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

  Future<bool> elementaLogin(String rawString) async {
    try {
      print("Recieved raw QR value: " + rawString);
      int midPoint = rawString.lastIndexOf(';');
      String rootURL = rawString.substring(0, midPoint);
      String accessToken = rawString.substring(midPoint + 1, rawString.length);
      print(
          "Parsed root: " + rootURL + " | Parsed Access Token: " + accessToken);
      rootURL = "https://" + rootURL + "/api/v1/"; //Clean-up
      if (securityCheck(accessToken)) {
        await Future.delayed(Duration(seconds: 2));
        print("User credentials verified, storing session..");
        Get.snackbar("Success", "Credentials verified",
            backgroundColor: UiConstants.primaryColor, colorText: Colors.white);
        // GET USER ID WITH ACCESSTOKEN
        userID = await getUserID(accessToken);
        print(userID);
        settingsService.currentSettings.accessToken = accessToken;
        settingsService.currentSettings.rootURL = rootURL;
        settingsService.saveSettings();
        AppConfig.rootUrl = rootURL;
        return true;
      } else {
        print(
            "User credentials were not verified. Re-directing user back to QR Scan.");
        Get.snackbar("Error", "Credentials not verified.",
            backgroundColor: UiConstants.redAccent, colorText: Colors.white);
        Get.offAndToNamed(Routes.ELEMENTALOGIN);
      }
    } catch (ex) {
      Get.snackbar("Error", "Error LoginController/ElementaLogin",
          backgroundColor: UiConstants.redAccent, colorText: Colors.white);
    }
    return false;
  }

  bool securityCheck(String accessToken) {
    //primitive length check security
    int len = accessToken.length;
    if (len == 32) {
      return true;
    } else {
      print("Access Token Length: " + len.toString());
      //ca5ce8584e398562e1fa16a8f5a2631
      return false;
    }
  }

  Future<int> getUserID (String token) async {
    var response = await networkService.get(AppApiUrl.login,
        headers: {"Authorization": token});
    print(response.data.toString());
    var userID = response.data['user']['userID'];
    return userID;
  }
}
