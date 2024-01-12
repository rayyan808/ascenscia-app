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
import '../../../data/api/notebook_api.dart';

class ElnController extends GetxController {
  int index = 0;
  final count = 0.obs;
  final box = GetStorage();
  NotebookAPI notebookAPI = Get.find<NotebookAPI>();
  SettingsService settingsService = Get.find<SettingsService>();
  LoadingState loadingState = LoadingState.waiting;
  late SettingsModel currentSettings;
  @override
  void onInit() async {
    super.onInit();
    var previousAPI = settingsService.getAPI();
    currentSettings = settingsService.currentSettings;
    index = UiConstants.elnTiles[previousAPI]!; //Tile indexing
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

  void setIndex(int chosenIndex) {
    index = chosenIndex;
  }

  Future<bool> isAPISaved(String previousAPI) async {
    if (previousAPI != "empty") {
      debugPrint('User was signed into $previousAPI, Attempting re-login..');
      //invoke choose function manually
      index = getIndexFromAPI(previousAPI);
      await choose();
      return true;
    } else {
      debugPrint('User was logged out, allowing ELN selection');
      return false;
    }
  }

  int getIndexFromAPI(String api) {
    switch (api) {
      case "ElabJournal":
        index = 0;
        return index;
      case "RSpace":
        index = 1;
        return index;
      // case "Google":
      //   index = 2;
      //   return index;
      case "LabFolder":
        index = 2;
        return index;
      case "LabOperator":
        index = 3;
        return index;
      case "Biovia":
        index = 4;
        return index;
      case "ElabFTW":
        index = 5;
        return index;
      default:
        debugPrint("Logical error, getIndexPrevAPI went to default case");
        index = 0;
        return 0;
    }
  }

  Future<void> choose() async {
    debugPrint("choose");
    settingsService.loadSettings();
    switch (index) {
      case 0: //ElabJournal
        await loginElab();
        break;
      case 1: //RSpace
        await loginRSpace();
        break;
      // case 2: //Google Drive
      //   await googleSignIn();
      //   break;
      case 2: //LabFolder
        await loginLabFolder();
        break;
      case 3: //LabOperator
        await loginLabOperator();
        break;
      case 4: //Biovia
        await loginBiovia();
        break;
      case 5: //ElabFTW
        await loginElabFTW();
        break;
      default:
        debugPrint("Default switch case was invoked in ELN controller!");
        return;
    }
    return;
  }

  Future<void> loginLabFolder() async {
    if (settingsService.getRootURL() ==
            "https://labfolder.labforward.app/api/v2/" &&
        settingsService.getToken() != "empty") {
      debugPrint("Attempting to verify previous access token..");
      AppConfig.rootUrl = settingsService.getRootURL();
      var auth = await notebookAPI
          .loadAPI("LabFolder", {"token": settingsService.getToken()});
      if (auth) {
        disposeAndTransfer();
      } else {
        //Auto-login failure
        notebookAPI.nullifyToken();
        settingsService.setCredentials("empty", "empty", "empty");
        Get.offAndToNamed(Routes.LABFOLDERLOGIN);
      }
    } else {
      //Auto-login not possible, continue to normal login
      settingsService.setCredentials("empty", "empty", "empty");
      Get.offAndToNamed(Routes.LABFOLDERLOGIN);
    }
    return;
  }

  Future<void> loginBiovia() async {
    if (settingsService.getRootURL() == "https://sandbox.sciencecloud.com/" &&
        settingsService.getToken() != "empty") {
      debugPrint("Attempting to verify previous access token..");
      AppConfig.rootUrl = settingsService.getRootURL();
      var auth = await notebookAPI
          .loadAPI("Biovia", {"token": settingsService.getToken()});
      if (auth) {
        disposeAndTransfer();
      } else {
        //Auto-login failure
        notebookAPI.nullifyToken();
        settingsService.setCredentials("empty", "empty", "empty");
        Get.offAndToNamed(Routes.BIOVIALOGIN);
      }
    } else {
      //Auto-login not possible, continue to normal login
      settingsService.setCredentials("empty", "empty", "empty");
      Get.offAndToNamed(Routes.BIOVIALOGIN);
    }
    return;
  }

  Future<void> loginElabFTW() async {
    if (settingsService.getToken() != "empty") {
      debugPrint("Attempting to verify previous access token..");
      AppConfig.rootUrl = settingsService.getRootURL();
      var auth = await notebookAPI
          .loadAPI("ElabFTW", {"token": settingsService.getToken()});
      if (auth) {
        disposeAndTransfer();
      } else {
        //Auto-login failure
        notebookAPI.nullifyToken();
        settingsService.setCredentials("empty", "empty", "empty");
        Get.offAndToNamed(Routes.ELABFTWLOGIN);
      }
    } else {
      //Auto-login not possible, continue to normal login
      settingsService.setCredentials("empty", "empty", "empty");
      Get.offAndToNamed(Routes.ELABFTWLOGIN);
    }
    return;
  }

  Future<void> loginLabOperator() async {
    if (settingsService
            .getRootURL()
            .contains("https://laboperator.labforward.app/") &&
        settingsService.getToken() != "empty") {
      debugPrint("Attempting to verify previous client ID and secret..");

      Map<String, String> oAuthCredentials =
          settingsService.getOAuthCredentials();

      // SETTING THE APPURL TO MAIN LABOPERATOR FOR AUTH
      AppConfig.rootUrl = "https://laboperator.labforward.app/";
      var auth = await notebookAPI.loadAPI("LabOperator", {
        "clientId": oAuthCredentials['applicationID'],
        "clientSecret": oAuthCredentials['secret']
      });
      debugPrint('TOKEN! ${notebookAPI.getToken()}');
      if (auth) {
        // WHEN THE TOKEN IS THERE, SWITCH THE ROOT URL TO THE ORGANIZATION
        AppConfig.rootUrl =
            "https://laboperator.labforward.app/api/v2/${oAuthCredentials['organization']}/";
        disposeAndTransfer();
      } else {
        //Auto-login failure
        notebookAPI.nullifyToken();
        settingsService.setCredentials("empty", "empty", "empty");
        Get.offAndToNamed(Routes.LABOPERATORLOGIN);
      }
    } else {
      //Auto-login not possible, continue to normal login
      settingsService.setCredentials("empty", "empty", "empty");
      Get.offAndToNamed(Routes.LABOPERATORLOGIN);
    }
    return;
  }

  //// LOG IN ELABJOURNAL ////
  Future<void> loginElab() async {
    bool rootContainsElab = settingsService.getAPI() == "ElabJournal";
    // If the accesstoken is not empty AND the rootURL contains elab (we should make it better later), use credentials

    if (rootContainsElab && currentSettings.accessToken != "empty") {
      debugPrint("Attempting to verify previous credentials..");
      AppConfig.rootUrl = settingsService.getRootURL();
      var auth = await notebookAPI.loadAPI("ElabJournal");
      if (auth) {
        disposeAndTransfer();
        return;
      }
    } //Wasn't verified at this point
    Get.offAndToNamed(Routes.ELABJOURNALLOGIN);
  }

  /*============= RSPACE LOGIN ================= */
  Future<void> loginRSpace() async {
    // if in currentsettings, the API is RSPace, the token is not empty and the rooturl is correct, go straight to home
    // If user was logged in before
    if (currentSettings.rootURL.contains("researchspace") &&
        currentSettings.accessToken != "empty") {
      AppConfig.rootUrl = currentSettings.rootURL;
      debugPrint("setting root URL to: ${AppConfig.rootUrl}");
      var auth = await notebookAPI.loadAPI("RSpace");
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
      settingsService.setCredentials("Google", "empty", "empty");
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
    settingsService.setCredentials("empty", "empty", "empty");
    settingsService.unmakeAdmin();
    settingsService.setElementaToken("");
    settingsService.setElementaUsername("");
    settingsService.setElementaRefreshToken("");
    settingsService.setOrganization("");
    await settingsService.saveCredentials();
    settingsService.saveSettings();
    Get.offAndToNamed(Routes.ELEMENTALOGIN);
    await Get.delete<ElnController>();
  }

  @override
  void onReady() {}

  @override
  void onClose() {}

  void increment() => count.value++;
}
