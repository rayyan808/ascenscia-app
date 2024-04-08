import 'package:ascenscia/app/app_config.dart';
import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/api/notebook_api.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ElnLoginController extends GetxController {
  NotebookAPI notebookAPI = Get.find<NotebookAPI>();
  SettingsService settingsService = Get.find();
  NetworkService networkService = Get.find();
  NotificationService notificationService = Get.find();

  // USERNAME / PASSWORD (LabFolder / Biovia)
  String username = "";
  String password = "";

  // TOKEN / API KEY / SECRET
  String token = ""; // used by RSPACE
  String apiKey = ""; // used by ElabFTW
  String secret = ""; // used by LabOperator

  // URL (ElabFTW, RSPACE, Biovia)
  String url = "";

  // ORG / APP ID (LabOperator)
  String orgName = "";
  String appid = "";

  // QR Code
  String qrCode = "";

  @override
  void onInit() {
    super.onInit();
  }

  void login(ElnType elnType) async {
    switch (elnType) {
      case ElnType.rSpace:
        loginRSpace();
      case ElnType.labFolder:
        loginLabFolder();
      case ElnType.labOperator:
        loginLabOperator();
      case ElnType.biovia:
        loginBiovia();
      case ElnType.elabFTW:
        loginElabFTW();
      case ElnType.elabJournal:
        loginElabJournal();
    }
  }

// BIOVIA
  void loginBiovia() async {
    settingsService.setElnCredentials("Biovia", "empty", url);
    AppConfig.rootUrl = url;
    var res = await notebookAPI.loadAPI("Biovia", {
      "user": username.removeAllWhitespace,
      "password": password.removeAllWhitespace
    });
    if (res) {
      settingsService.setElnCredentials("Biovia", notebookAPI.getToken(), url);
      settingsService.saveCredentials();
      loginSucceeded();
    } else {
      loginFailed();
    }
  }

  // ElabJournal
  void loginElabJournal() async {
    try {
      debugPrint("Recieved raw QR value: " + qrCode);
      int midPoint = qrCode.lastIndexOf(';');
      String rootURL = qrCode.substring(0, midPoint);
      String accessToken = qrCode.substring(midPoint + 1, qrCode.length);
      rootURL = "https://" + rootURL + "/api/v1/sdf"; //Clean-up

      if (securityCheck(accessToken)) {
        settingsService.setElnCredentials("ElabJournal", accessToken, rootURL);
        debugPrint("CALLING LOAD API..");
        var authenticated = await notebookAPI.loadAPI("ElabJournal");
        debugPrint("GOT AUTHENTICATED: $authenticated");
        if (authenticated) {
          debugPrint("User credentials verified, storing session..");
          loginSucceeded();
        } else {
          loginFailed(errorMessage: "Error: Invalid QR");
        }
      }
      print(
          "User credentials were not verified. Re-directing user back to QR Scan.");
      Get.offAndToNamed(Routes.ELEMENTALOGIN);
    } catch (ex) {
      loginFailed(
          exception: ex.toString(), errorMessage: "Error: Failed to read QR");
    }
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

  // ElabFTW
  Future<void> loginElabFTW() async {
    settingsService.setElnCredentials(
        "ElabFTW", apiKey.removeAllWhitespace, url.removeAllWhitespace);
    settingsService.saveCredentials();
    AppConfig.rootUrl = url;
    try {
      var auth = await notebookAPI.loadAPI("ElabFTW");
      if (!auth) throw "UNAUTHORIZED";
      loginSucceeded();
    } catch (e) {
      loginFailed(
          exception: e.toString(), errorMessage: "Check API Credentials");
      return;
    }
  }

  // LabFolder
  void loginLabFolder() async {
    settingsService.setElnCredentials(
        "LabFolder", "empty", "https://labfolder.labforward.app/api/v2/");
    AppConfig.rootUrl = "https://labfolder.labforward.app/api/v2/";
    var res = await notebookAPI.loadAPI("LabFolder", {
      "user": username.removeAllWhitespace,
      "password": password.removeAllWhitespace
    });
    if (res) {
      settingsService.setElnCredentials("LabFolder", notebookAPI.getToken(),
          "https://labfolder.labforward.app/api/v2/");
      loginSucceeded();
    } else {
      loginFailed();
    }
  }

  // LabOperator
  void loginLabOperator() async {
    appid = appid.removeAllWhitespace;
    secret = secret.removeAllWhitespace;
    orgName = orgName.removeAllWhitespace;

    settingsService.setElnCredentials(
        "LabOperator", "empty", "https://laboperator.labforward.app/");
    AppConfig.rootUrl = "https://laboperator.labforward.app/";
    var res = await notebookAPI
        .loadAPI("LabOperator", {"clientId": appid, "clientSecret": secret});

    if (res) {
      settingsService.setElnCredentials("LabOperator", notebookAPI.getToken(),
          "https://laboperator.labforward.app/api/v2/$orgName/");
      settingsService.setOAuthCredentials(appid, secret, orgName);
      debugPrint('TOKEN! ${notebookAPI.getToken()}');

      // SET NEW ROOT URL BECAUSE WE LOGGED IN SUCCESFULLY
      AppConfig.rootUrl = "https://laboperator.labforward.app/api/v2/$orgName/";
      settingsService.saveCredentials();
      loginSucceeded();
    } else {
      loginFailed();
    }
  }

  // RSPACE
  Future<void> loginRSpace() async {
    settingsService.setElnCredentials("RSpace", token, url);
    AppConfig.rootUrl = url;
    try {
      var auth = await notebookAPI.loadAPI("RSpace", {"token": token});
      if (!auth) throw "UNAUTHORIZED";
      loginSucceeded();
    } catch (e) {
      loginFailed(exception: e.toString());
      return;
    }
  }

  void loginSucceeded() {
    notificationService.notifyClientSuccess("Login succeeded!");
    Get.offAndToNamed(Routes.HOME);
    Get.delete<ElnLoginController>();
  }

  void loginFailed(
      {String? exception,
      String? errorMessage,
      String? snackbarTitle,
      String? snackBarMessage}) {
    if (exception != null) {
      debugPrint("CAUGHT: $exception");
    }
    AppConfig.rootUrl = "";
    notificationService.notifyClientError(errorMessage ?? "Login failed.");
    settingsService.setElnCredentials("empty", "empty", "empty");
    settingsService.setAPI("empty");
    settingsService.saveSettings();
    Get.delete<ElnLoginController>();
    Get.offAndToNamed(Routes.ELN);
  }
}
