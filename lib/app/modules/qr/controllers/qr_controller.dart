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
        settingsService.setCredentials(accessToken, rootURL);
        print("In the qr scanner, this was saved ${settingsService.currentSettings.rootURL}" );
        settingsService.saveSettings();
        AppConfig.rootUrl = rootURL;
        print("In the app config, this was saved ${AppConfig.rootUrl}" );
        // GET USER ID WITH ACCESSTOKEN
        userID = await getUserID(accessToken);
        print(userID);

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
