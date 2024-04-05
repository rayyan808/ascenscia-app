import 'package:ascenscia/app/app_api_url.dart';
import 'package:ascenscia/app/app_config.dart';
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

  String elnOrganization = "";

  String username = "";
  String password = "";

  String token = "";
  String apiKey = "";

  String connectionUrl = "";
  String customUrlValue = "";
  String url = "";

  // When are these used? when not?
  String orgName = "";
  String appid = "";
  String secret = "";

  // Why is this used in the other ones
  @override
  void onInit() {
    super.onInit();
  }

  void login(String eln) async {
    switch (eln) {
      // Constants gebruiken
      // case "ElabJournal":
      // elabJournalLogin(rawString)
      // case "RSpace":
      // rSpaceLogin(sendUrl);
      case "LabFolder":
        labFolderLogin();
      case "LabOperator":
        labOperatorLogin();
      case "Biovia":
        bioviaLogin();
      case "ElabFTW":
        elabFTWLogin();
      default:
        print('Eln not found');
        break;
    }

    // String url =
    // settingsService.setElnCredentials(apiName, accessTok, rtURL);
    // AppConfig.rootUrl;

    // Call check if is correct (try catch)???
    // var result =
    // if (result) {
    // setCredentials
    // saveCredentails
    // getOffAndToNamed
    // Delete ELN LoginCOntroller

    // } else {
    // error

    // }
  }

// BIOVIA
  void bioviaLogin() async {
    String url = BioviaApi.standardBioviaUrl;
    settingsService.setElnCredentials("Biovia", "empty", url);
    AppConfig.rootUrl = url;
    var res = await notebookAPI.loadAPI("Biovia", {
      "user": username.removeAllWhitespace,
      "password": password.removeAllWhitespace
    });
    if (res) {
      settingsService.setElnCredentials("Biovia", notebookAPI.getToken(), url);
      settingsService.saveCredentials();
      Get.offAndToNamed(Routes.HOME);
      Get.delete<ElnLoginController>();
    } else {
      notificationService.notifyClientError("Login Failed.");
      settingsService.setElnCredentials("empty", "empty", "empty");
      AppConfig.rootUrl = "";
      settingsService.setAPI("empty");
      settingsService.saveSettings();
      Get.offAndToNamed(Routes.ELN);
      Get.delete<ElnLoginController>();
    }
  }

  Future<bool> qrLogin(String rawString) async {
    try {
      debugPrint("Recieved raw QR value: " + rawString);
      int midPoint = rawString.lastIndexOf(';');
      String rootURL = rawString.substring(0, midPoint);
      String accessToken = rawString.substring(midPoint + 1, rawString.length);
      rootURL = "https://" + rootURL + "/api/v1/"; //Clean-up
      if (securityCheck(accessToken)) {
        settingsService.setElnCredentials("ElabJournal", accessToken, rootURL);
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

  // elab journal
  Future<bool> elabJournalLogin(String rawString) async {
    try {
      debugPrint("Recieved raw QR value: " + rawString);
      int midPoint = rawString.lastIndexOf(';');
      String rootURL = rawString.substring(0, midPoint);
      String accessToken = rawString.substring(midPoint + 1, rawString.length);
      rootURL = "https://" + rootURL + "/api/v1/"; //Clean-up
      if (securityCheck(accessToken)) {
        settingsService.setElnCredentials("ElabJournal", accessToken, rootURL);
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

  Future<void> elabFTWLogin() async {
    settingsService.setElnCredentials("ElabFTW", apiKey.removeAllWhitespace,
        connectionUrl.removeAllWhitespace);
    settingsService.saveCredentials();
    AppConfig.rootUrl = connectionUrl;
    try {
      var auth = await notebookAPI.loadAPI("ElabFTW");
      if (!auth) throw "UNAUTHORIZED";
    } catch (e) {
      debugPrint("CAUGHT: $e");
      AppConfig.rootUrl = "";
      notificationService.notifyClientError("Check API Credentials");
      settingsService.setElnCredentials("empty", "empty", "empty");
      settingsService.setAPI("empty");
      settingsService.saveSettings();
      Get.offAndToNamed(Routes.ELN);
      Get.delete<ElnLoginController>();
      return;
    }
    Get.offAndToNamed(Routes.HOME);
  }

  // Labfolder
  void labFolderLogin() async {
    print(settingsService.currentSettings.currentAPI);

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
      Get.offAndToNamed(Routes.HOME);
      Get.delete<ElnLoginController>();
    } else {
      notificationService.notifyClientError("Login Failed.");
      settingsService.setElnCredentials("empty", "empty", "empty");
      Get.offAndToNamed(Routes.ELN);
    }
  }

  void labOperatorLogin() async {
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
      Get.offAndToNamed(Routes.HOME);
      settingsService.saveCredentials();
      Get.delete<ElnLoginController>();
    } else {
      notificationService.notifyClientError("Login Failed.");
      settingsService.setElnCredentials("empty", "empty", "empty");
      Get.offAndToNamed(Routes.ELN);
    }
  }

  Future<void> rSpaceLogin(String sendUrl) async {
    settingsService.setElnCredentials("RSpace", token, sendUrl);
    AppConfig.rootUrl = sendUrl;
    try {
      var auth = await notebookAPI.loadAPI("RSpace", {"token": token});
      if (!auth) throw "UNAUTHORIZED";
    } catch (e) {
      debugPrint("CAUGHT: $e");
      AppConfig.rootUrl = "";
      notificationService.notifyClientError("Check API Credentials");
      settingsService.setElnCredentials("empty", "empty", "empty");
      settingsService.setAPI("empty");
      settingsService.saveSettings();
      await Get.delete<ElnLoginController>();
      await Get.offAndToNamed(Routes.ELN);
      return;
    }
    Get.offAndToNamed(Routes.HOME);
  }
}
