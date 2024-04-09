import 'package:ascenscia/app/app_config.dart';
import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/api/notebook_api.dart';
import 'package:ascenscia/app/data/models/settings_model.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/services/google_service.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'package:flutter/foundation.dart';

class ElnController extends GetxController {
  String selectedAPI = "empty";
  final count = 0.obs;
  final box = GetStorage();
  NotebookAPI notebookAPI = Get.find<NotebookAPI>();
  SettingsService settingsService = Get.find<SettingsService>();
  LoadingState loadingState = LoadingState.waiting;
  @override
  void onInit() async {
    super.onInit();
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

  void setSelectedAPI(String chosen) {
    selectedAPI = chosen;
  }

  Future<bool> isAPISaved(String previousAPI) async {
    if (previousAPI != "empty") {
      debugPrint('User was signed into $previousAPI, Attempting re-login..');
      //invoke choose function manually
      selectedAPI = previousAPI;
      await callAPILogin();
      return true;
    } else {
      debugPrint('User was logged out, allowing ELN selection');
      return false;
    }
  }

  Future<void> callAPILogin() async {
    var isTokenValid = settingsService.getToken() != "empty";
    var rootUrl = settingsService.getRootURL();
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
      AppConfig.rootUrl = rootUrl;
      var auth = await notebookAPI
          .loadAPI("LabFolder", {"token": settingsService.getToken()});
      if (auth) {
        disposeAndTransfer();
      } else {
        //Auto-login failure
        notebookAPI.nullifyToken();
        settingsService.setElnCredentials("empty", "empty", "empty");
        Get.offAndToNamed(Routes.LABFOLDERLOGIN);
      }
    } else {
      //Auto-login not possible, continue to normal login
      settingsService.setElnCredentials("empty", "empty", "empty");
      Get.offAndToNamed(Routes.LABFOLDERLOGIN);
    }
    return;
  }

  Future<void> loginBiovia(bool isTokenValid, String rootUrl) async {
    if (isTokenValid) {
      debugPrint("Attempting to verify previous access token..");
      AppConfig.rootUrl = rootUrl;
      var auth = await notebookAPI
          .loadAPI("Biovia", {"token": settingsService.getToken()});
      if (auth) {
        disposeAndTransfer();
      } else {
        //Auto-login failure
        notebookAPI.nullifyToken();
        settingsService.setElnCredentials("empty", "empty", "empty");
        Get.offAndToNamed(Routes.BIOVIALOGIN);
      }
    } else {
      //Auto-login not possible, continue to normal login
      settingsService.setElnCredentials("empty", "empty", "empty");
      Get.offAndToNamed(Routes.BIOVIALOGIN);
    }
    return;
  }

  Future<void> loginElabFTW(bool isTokenValid, String rootUrl) async {
    if (isTokenValid) {
      debugPrint("Attempting to verify previous access token..");
      AppConfig.rootUrl = rootUrl;
      var auth = await notebookAPI
          .loadAPI("ElabFTW", {"token": settingsService.getToken()});
      if (auth) {
        disposeAndTransfer();
      } else {
        //Auto-login failure
        notebookAPI.nullifyToken();
        settingsService.setElnCredentials("empty", "empty", "empty");
        Get.offAndToNamed(Routes.ELABFTWLOGIN);
      }
    } else {
      //Auto-login not possible, continue to normal login
      settingsService.setElnCredentials("empty", "empty", "empty");
      Get.offAndToNamed(Routes.ELABFTWLOGIN);
    }
    return;
  }

  Future<void> loginLabOperator(bool isTokenValid, String rootUrl) async {
    if (isTokenValid) {
      debugPrint("Attempting to verify previous client ID and secret..");

      Map<String, String> oAuthCredentials =
          settingsService.getOAuthCredentials();

      // SETTING THE APPURL TO MAIN LABOPERATOR FOR AUTH
      AppConfig.rootUrl = "https://laboperator.labforward.app/";
      var organization = settingsService.getELNOrganization();
      print("READING STORAGE VALUE: $organization");
      var auth = await notebookAPI
          .loadAPI("LabOperator", {"settingsService": settingsService});
      debugPrint('TOKEN! ${notebookAPI.getToken()}');
      if (auth) {
        // WHEN THE TOKEN IS THERE, SWITCH THE ROOT URL TO THE ORGANIZATION
        AppConfig.rootUrl =
            "https://laboperator.labforward.app/api/v2/$organization/";
        disposeAndTransfer();
      } else {
        //Auto-login failure
        notebookAPI.nullifyToken();
        settingsService.setElnCredentials("empty", "empty", "empty");
        Get.offAndToNamed(Routes.LABOPERATORLOGIN);
      }
    } else {
      //Auto-login not possible, continue to normal login
      settingsService.setElnCredentials("empty", "empty", "empty");
      Get.offAndToNamed(Routes.LABOPERATORLOGIN);
    }
    return;
  }

   Future<void> loginSciNote(bool isTokenValid, String rootUrl) async {
    if (isTokenValid) {
      debugPrint("Attempting to verify previous client ID and secret..");
      var organization = settingsService.getELNOrganization();
      print("READING STORAGE VALUE: $organization");

      AppConfig.rootUrl = "https://ascenscia-test.scinote.net/";

      var auth = await notebookAPI
          .loadAPI("SciNote", {"settingsService": settingsService});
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
      AppConfig.rootUrl = rootUrl;
      var auth = await notebookAPI.loadAPI("ElabJournal");
      if (auth) {
        disposeAndTransfer();
        return;
      }
    } //Wasn't verified at this point
    Get.offAndToNamed(Routes.ELABJOURNALLOGIN);
  }

  /*============= RSPACE LOGIN ================= */
  Future<void> loginRSpace(bool isTokenValid, String rootUrl) async {
    if (isTokenValid) {
      AppConfig.rootUrl = rootUrl;
      debugPrint("setting root URL to: ${AppConfig.rootUrl}");
      var auth = await notebookAPI
          .loadAPI("RSpace", {"token": settingsService.getToken()});
      if (auth) {
        disposeAndTransfer();
        return;
      } else {
        //Wasn't verified at this point
        AppConfig.rootUrl = "empty";
        Get.offAndToNamed(Routes.RSPACELOGIN);
        Get.delete<ElnController>();
        return;
      }
    } else {
      AppConfig.rootUrl = "empty";
      Get.offAndToNamed(Routes.RSPACELOGIN);
      Get.delete<ElnController>();
    }
  }

  /*=============== GOOGLE ================*/
  Future<void> googleSignIn() async {
    try {
      settingsService.setElnCredentials("Google", "empty", "empty");
      settingsService.saveSettings();
      var auth = await notebookAPI.loadAPI(
          "Google", {"GoogleService": Get.put<GoogleService>(GoogleService())});
      if (auth) {
        disposeAndTransfer();
        return;
      }
    } catch (error) {
      NotificationService notificationService = Get.put(NotificationService());
      notificationService.notifyClientError("Login failed.");
      print(error);
    }
    Get.offAndToNamed(Routes.ELN);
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
    isAPISaved(settingsService.getAPI()).then((signedIn) {
      if (!signedIn) {
        this.loadingState =
            LoadingState.done; //Done implies we show the Carousal normally
        update();
      } else {
        this.disposeAndTransfer();
      }
    }); //Logical Indexing
  }

  void increment() => count.value++;
}
