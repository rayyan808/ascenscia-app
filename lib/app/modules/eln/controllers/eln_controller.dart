import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/api/notebook_api.dart';
import 'package:ascenscia/app/data/api/notebooks/labfolder/constants.dart';
import 'package:ascenscia/app/data/api/notebooks/laboperator/constants.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'package:flutter/foundation.dart';
import 'package:sprintf/sprintf.dart';

class ElnController extends GetxController {
  String selectedAPI = "empty";
  final count = 0.obs;
  final box = GetStorage();
  NotebookAPI notebookAPI = Get.find<NotebookAPI>();
  SettingsService settingsService = Get.find<SettingsService>();
  LoadingState loadingState = LoadingState.waiting;

  void setSelectedAPI(String chosen) {
    selectedAPI = chosen;
  }

  Future<bool> isAPISaved(String previousAPI) async {
    if (previousAPI != "empty") {
      debugPrint('User was signed into $previousAPI, Attempting re-login..');
      selectedAPI = previousAPI;
      await callAPILogin();
      return true;
    } else {
      debugPrint('User was logged out, allowing ELN selection');
      return false;
    }
  }

  Future<void> callAPILogin() async {
    var isAPIValid = settingsService.getAPI() != "empty";
    if (!isAPIValid) {
      settingsService.setAPI(selectedAPI);
    }
    var isTokenValid = settingsService.getAccessToken() != "empty";
    if (!isTokenValid) {
      Get.offAndToNamed(Routes.ELNLOGIN);
    }
    var rootUrl = settingsService.getSavedRootURL();
    switch (selectedAPI) {
      case "ElabJournal":
        await loginElab(isTokenValid, rootUrl);
        break;
      case "RSpace":
        await loginRSpace(isTokenValid, rootUrl);
        break;
      case "LabFolder":
        await loginLabFolder(isTokenValid, rootUrl);
        break;
      case "LabOperator":
        await loginLabOperator(isTokenValid, rootUrl);
        break;
      case "Biovia":
        await loginBiovia(isTokenValid, rootUrl);
        break;
      case "ElabFTW":
        await loginElabFTW(isTokenValid, rootUrl);
        break;
      case "SciNote":
        await loginSciNote(isTokenValid, rootUrl);
        break;
      default:
        debugPrint("Logical error, callAPILogin with $selectedAPI");
    }
  }

  Future<void> loginLabFolder(bool isTokenValid, String rootUrl) async {
    if (isTokenValid) {
      debugPrint("Attempting to verify previous access token..");
      var organization = settingsService.getELNOrganization();
      var auth = await notebookAPI.loadAPI(
          "LabFolder",
          sprintf(LabFolderAPI.defaultURL, [organization]),
          settingsService.getAccessToken());
      if (auth) {
        disposeAndTransfer();
        return;
      }
    }
  }

  Future<void> loginBiovia(bool isTokenValid, String rootUrl) async {
    if (isTokenValid) {
      debugPrint("Attempting to verify previous access token..");
      var auth = await notebookAPI.loadAPI(
          "Biovia", rootUrl, settingsService.getAccessToken());
      if (auth) {
        disposeAndTransfer();
        return;
      }
    }
  }

  Future<void> loginElabFTW(bool isTokenValid, String rootUrl) async {
    if (isTokenValid) {
      debugPrint("Attempting to verify previous access token..");
      var auth = await notebookAPI.loadAPI(
          "ElabFTW", rootUrl, settingsService.getAccessToken());
      if (auth) {
        disposeAndTransfer();
        return;
      }
    }
  }

  Future<void> loginLabOperator(bool isTokenValid, String rootUrl) async {
    if (isTokenValid) {
      debugPrint("Attempting to verify previous client ID and secret..");

      var organization = settingsService.getELNOrganization();
      print("READING STORAGE VALUE: $organization");
      var auth = await notebookAPI.loadAPI(
          "LabOperator",
          sprintf(LabOperatorAPI.defaultURL, [organization]),
          settingsService.getAccessToken());
      debugPrint('TOKEN! ${notebookAPI.getToken()}');
      if (auth) {
        disposeAndTransfer();
        return;
      }
    }
  }

  Future<void> loginSciNote(bool isTokenValid, String rootUrl) async {
    if (isTokenValid) {
      debugPrint("Attempting to verify previous client ID and secret..");
      AppConfig.rootUrl = "https://ascenscia-test.scinote.net/api/";

      var auth = await notebookAPI
          .loadAPI("SciNote", {"token": settingsService.getELNAccessToken()});
      debugPrint('TOKEN! ${notebookAPI.getToken()}');

      if (auth) {
        // WHEN THE TOKEN IS THERE, SWITCH THE ROOT URL TO THE ORGANIZATION
        disposeAndTransfer();
      } else {
        //Auto-login failure
        notebookAPI.nullifyToken();
        settingsService.setElnCredentials("empty", "empty", "empty");
        Get.offAndToNamed(Routes.SCINOTELOGIN);
      }
    } else {
      //Auto-login not possible, continue to normal login
      settingsService.setElnCredentials("empty", "empty", "empty");
      Get.offAndToNamed(Routes.SCINOTELOGIN);
    }
    return;
  }

  Future<void> loginSciNote(bool isTokenValid, String rootUrl) async {
    if (isTokenValid) {
      debugPrint("Attempting to verify previous client ID and secret..");
      AppConfig.rootUrl = "https://ascenscia-test.scinote.net/api/";

      var auth = await notebookAPI
          .loadAPI("SciNote", {"token": settingsService.getELNAccessToken()});
      debugPrint('TOKEN! ${notebookAPI.getToken()}');

      if (auth) {
        // WHEN THE TOKEN IS THERE, SWITCH THE ROOT URL TO THE ORGANIZATION
        disposeAndTransfer();
      } else {
        //Auto-login failure
        notebookAPI.nullifyToken();
        settingsService.setElnCredentials("empty", "empty", "empty");
        Get.offAndToNamed(Routes.SCINOTELOGIN);
      }
    } else {
      //Auto-login not possible, continue to normal login
      settingsService.setElnCredentials("empty", "empty", "empty");
      Get.offAndToNamed(Routes.SCINOTELOGIN);
    }
    return;
  }

  Future<void> loginElab(bool isTokenValid, String rootUrl) async {
    if (isTokenValid) {
      debugPrint("Attempting to verify previous credentials..");
      var auth = await notebookAPI.loadAPI(
          "ElabJournal", rootUrl, settingsService.getAccessToken());
      if (auth) {
        disposeAndTransfer();
        return;
      }
    }
  }

  /*============= RSPACE LOGIN ================= */
  Future<void> loginRSpace(bool isTokenValid, String rootUrl) async {
    if (isTokenValid) {
      var auth = await notebookAPI.loadAPI(
          "RSpace", rootUrl, settingsService.getAccessToken());
      if (auth) {
        disposeAndTransfer();
        return;
      }
    }
  }

  void disposeAndTransfer() {
    Get.offAndToNamed(Routes.HOME);
    Get.delete<ElnController>();
  }

  void logOut() async {
    settingsService.setElnCredentials("empty", "empty", "empty");
    settingsService.unmakeAdmin();
    settingsService.setElementaToken("");
    settingsService.setElementaUsername("");
    settingsService.setElementaRefreshToken("");
    settingsService.setElementaOrganization("");
    settingsService.saveCredentials();
    settingsService.saveSettings();
    Get.offAndToNamed(Routes.ELEMENTALOGIN);
    await Get.delete<ElnController>();
  }

  @override
  void onReady() {
    selectedAPI = settingsService.getAPI();
    isAPISaved(settingsService.getAPI()).then((signedIn) {
      if (!signedIn) {
        this.loadingState = LoadingState.done;
        selectedAPI = UiConstants.elnTiles.entries.first.key;
        update();
      } else {
        this.disposeAndTransfer();
      }
    });
  }

  void increment() => count.value++;
}
