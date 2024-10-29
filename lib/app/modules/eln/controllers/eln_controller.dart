import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/api/notebook_api.dart';
import 'package:ascenscia/app/data/api/notebooks/labfolder/constants.dart';
import 'package:ascenscia/app/data/api/notebooks/laboperator/constants.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/main.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:sprintf/sprintf.dart';

class ElnController extends GetxController {
  String selectedAPI = "empty";
  final count = 0.obs;
  final box = GetStorage();
  NotebookAPI notebookAPI = Get.find<NotebookAPI>();
  SettingsService settingsService = getIt<SettingsService>();
  LoadingState loadingState = LoadingState.waiting;

  void setSelectedAPI(String chosen) {
    selectedAPI = chosen;
  }

  Future<bool> isAPISaved(String previousAPI) async {
    if (previousAPI != "empty") {
      print('User was signed into $previousAPI, Attempting re-login..');
      selectedAPI = previousAPI;
      await callAPILogin();
      return true;
    } else {
      print('User was logged out, allowing ELN selection');
      return false;
    }
  }

  Future<void> callAPILogin() async {
    var isTokenValid = settingsService.getAccessToken() != "empty";
    if (!isTokenValid) {
      Navigator.restorablePushNamedAndRemoveUntil(
          Get.context!, Routes.ELNLOGIN, (route) => false);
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
      case "LabGuru":
        await loginLabGuru(isTokenValid, rootUrl);
        break;
      default:
        print("Logical error, callAPILogin with $selectedAPI");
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
      var organization = settingsService.getELNOrganization();
      print("READING STORAGE VALUE: $organization");
      var auth = await notebookAPI.loadAPI(
          "LabOperator",
          sprintf(LabOperatorAPI.defaultURL, [organization]),
          settingsService.getAccessToken());
      if (auth) {
        disposeAndTransfer();
        return;
      }
    }
  }

  Future<void> loginSciNote(bool isTokenValid, String rootUrl) async {
    if (isTokenValid) {
      print("Attempting to verify previous client ID and secret..");
      var auth = await notebookAPI.loadAPI(
          "SciNote", rootUrl, settingsService.getAccessToken());

      if (auth) {
        disposeAndTransfer();
        return;
      }
    }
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

  Future<void> loginLabGuru(bool isTokenValid, String rootUrl) async {
    if (isTokenValid) {
      print("Attempting to verify previous client ID and secret..");
      var auth = await notebookAPI.loadAPI(
          "LabGuru", rootUrl, settingsService.getAccessToken());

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
    Navigator.restorablePushNamedAndRemoveUntil(
      Get.context!,
      Routes.HOME,
      (Route<dynamic> route) => false, // Remove all previous routes
    );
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

    Navigator.restorablePushNamedAndRemoveUntil(
        Get.context!, Routes.ELEMENTALOGIN, (route) => false);
    await Get.delete<ElnController>();
  }

  @override
  void onReady() {
    selectedAPI = settingsService.getAPI();
    isAPISaved(settingsService.getAPI()).then((signedIn) {
      if (!signedIn) {
        this.loadingState = LoadingState.done;
        selectedAPI = UiConstants.elnTiles.entries.first.key;
        settingsService.setAPI(selectedAPI);
        update();
      } else {
        this.disposeAndTransfer();
      }
    });
  }

  void increment() => count.value++;
}
