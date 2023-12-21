import 'package:ascenscia/app/app_api_url.dart';
import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/api/notebook_api.dart';
import 'package:ascenscia/app/data/models/settings_model.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ElabJournalLoginController extends GetxController {
  SettingsService settingsService = Get.find();
  NetworkService networkService = Get.find();
  NotebookAPI notebookAPI = Get.find<NotebookAPI>();
  NotificationService notificationService = Get.find<NotificationService>();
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

  /*void login() async {
    try {
      var auth = await authApi.login(username, password);
      settingsService.currentUser = auth;
      Get.toNamed(Routes.HOME);
    } catch (ex) {
      Get.snackbar("Error", "Check your email and password",
          backgroundColor: UiConstants.redAccent, colorText: Colors.white);
    }
  }*/

  Future<bool> qrLogin(String rawString) async {
    try {
      debugPrint("Recieved raw QR value: " + rawString);
      int midPoint = rawString.lastIndexOf(';');
      String rootURL = rawString.substring(0, midPoint);
      String accessToken = rawString.substring(midPoint + 1, rawString.length);
      rootURL = "https://" + rootURL + "/api/v1/"; //Clean-up
      if (securityCheck(accessToken)) {
        settingsService.setCredentials("ElabJournal", accessToken, rootURL);
        debugPrint("CALLING LOAD API..");
        var authenticated = await notebookAPI.loadAPI("ElabJournal");
        debugPrint("GOT AUITHENTICATED: $authenticated");
        if (authenticated) {
          debugPrint("User credentials verified, storing session..");
          notificationService.notifyClientSuccess("Log in success!");
          return true;
        } else {
          notificationService
              .notifyClientError("Error: Credentials not verified");
        }
      }
      print(
          "User credentials were not verified. Re-directing user back to QR Scan.");
      Get.offAndToNamed(Routes.ELEMENTALOGIN);
      return false;
    } catch (ex) {
      Get.snackbar("Error", "Failed to read QR",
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
      //ca5ce8584e398562e1fa16a8f5a2631
      return false;
    }
  }

  Future<int> getUserID(String token) async {
    var response = await networkService
        .get(AppApiUrl.login, headers: {"Authorization": token});
    var userID = response.data['user']['userID'];
    return userID;
  }
}
