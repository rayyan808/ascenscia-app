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

  String username = "";
  String password = "";

  String token = "";
  String apiKey = "";
  String secret = "";

  String url = "";

  String orgName = "";
  String appid = "";

  String qrCode = "";

  @override
  void onInit() {
    super.onInit();
  }

  void login(Eln elnType) async {
    switch (elnType) {
      case Eln.elabJournal:
        loginElabJournal();
      case Eln.rSpace:
        loginRSpace();
      case Eln.labFolder:
        loginLabFolder();
      case Eln.labOperator:
        loginLabOperator();
      case Eln.biovia:
        loginBiovia();
      case Eln.elabFTW:
        loginElabFTW();
    }
  }

  // ElabJournal
  void loginElabJournal() async {
    try {
      debugPrint("Recieved raw QR value: " + qrCode);
      int midPoint = qrCode.lastIndexOf(';');
      String rootURL = qrCode.substring(0, midPoint);
      String accessToken = qrCode.substring(midPoint + 1, qrCode.length);
      rootURL = "https://" + rootURL + "/api/v1/"; //Clean-up

      if (securityCheck(accessToken)) {
        settingsService.setElnCredentials(
            ElnNames.elabJournal, accessToken, rootURL);
        debugPrint("CALLING LOAD API..");
        var authenticated = await notebookAPI.loadAPI(ElnNames.elabJournal);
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

  // RSPACE
  Future<void> loginRSpace() async {
    settingsService.setElnCredentials(ElnNames.rSpace, token, url);
    AppConfig.rootUrl = url;
    try {
      var auth = await notebookAPI.loadAPI(ElnNames.rSpace, {"token": token});
      if (!auth) throw "UNAUTHORIZED";
      loginSucceeded();
    } catch (e) {
      loginFailed(exception: e.toString());
      return;
    }
  }

  // LabFolder
  void loginLabFolder() async {
    settingsService.setElnCredentials(ElnNames.labFolder, "empty",
        "https://labfolder.labforward.app/api/v2/");
    AppConfig.rootUrl = "https://labfolder.labforward.app/api/v2/";
    var res = await notebookAPI.loadAPI(ElnNames.labFolder, {
      "user": username.removeAllWhitespace,
      "password": password.removeAllWhitespace
    });
    if (res) {
      settingsService.setElnCredentials(ElnNames.labFolder,
          notebookAPI.getToken(), "https://labfolder.labforward.app/api/v2/");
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
        ElnNames.labOperator, "empty", "https://laboperator.labforward.app/");
    AppConfig.rootUrl = "https://laboperator.labforward.app/";
    var res = await notebookAPI.loadAPI(
        ElnNames.labOperator, {"clientId": appid, "clientSecret": secret});

    if (res) {
      settingsService.setElnCredentials(
          ElnNames.labOperator,
          notebookAPI.getToken(),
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

  // BIOVIA
  void loginBiovia() async {
    settingsService.setElnCredentials(ElnNames.biovia, "empty", url);
    AppConfig.rootUrl = url;
    var res = await notebookAPI.loadAPI(ElnNames.biovia, {
      "user": username.removeAllWhitespace,
      "password": password.removeAllWhitespace
    });
    if (res) {
      settingsService.setElnCredentials(
          ElnNames.biovia, notebookAPI.getToken(), url);
      settingsService.saveCredentials();
      loginSucceeded();
    } else {
      loginFailed();
    }
  }

  // ElabFTW
  Future<void> loginElabFTW() async {
    settingsService.setElnCredentials(
        ElnNames.elabFTW, apiKey.removeAllWhitespace, url.removeAllWhitespace);
    settingsService.saveCredentials();
    AppConfig.rootUrl = url;
    try {
      var auth = await notebookAPI.loadAPI(ElnNames.elabFTW);
      if (!auth) throw "UNAUTHORIZED";
      loginSucceeded();
    } catch (e) {
      loginFailed(
          exception: e.toString(), errorMessage: "Check API Credentials");
      return;
    }
  }

  void loginSucceeded() {
    notificationService.notifyClientSuccess(SnackBarMessage.loginSucceeded);
    Get.offAndToNamed(Routes.HOME);
    Get.delete<ElnLoginController>();
  }

  void loginFailed({String? exception, String? errorMessage}) {
    if (exception != null) {
      debugPrint("CAUGHT: $exception");
    }
    AppConfig.rootUrl = "";
    notificationService
        .notifyClientError(errorMessage ?? SnackBarMessage.loginFailed);
    settingsService.setElnCredentials("empty", "empty", "empty");
    settingsService.setAPI("empty");
    settingsService.saveSettings();
    Get.delete<ElnLoginController>();
    Get.offAndToNamed(Routes.ELN);
  }
}
