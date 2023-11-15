import '/app/app_config.dart';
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

class AutoLoginController extends GetxController {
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
      case "Google":
        index = 2;
        return index;
      case "LabFolder":
        index = 3;
        return index;
      case "LabOperator":
        index = 4;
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
      case 2: //Google Drive
        await googleSignIn();
        break;
      case 3: //LabFolder
        await loginLabFolder();
        break;
      case 4: //LabOperator
        await loginLabOperator();
        break;
      default:
        debugPrint("Default switch case was invoked in ELN controller!");
        return;
    }
    return;
  }

  /* LabOperator uses OAuth 2.0 */
  Future<void> loginLabOperator() async {
    Map<String, String> oAuthCredentials =
        settingsService.getOAuthCredentials();
    print(oAuthCredentials); //Kept for debugging PR
    if (oAuthCredentials['secret'] != oAuthCredentials['applicationID']) {
      debugPrint("Attempting to verify previous OAuth credentials..");
      AppConfig.rootUrl = settingsService.getRootURL();
      var auth = await notebookAPI.loadAPI("LabOperator", oAuthCredentials);
      if (auth) {
        disposeAndTransfer();
      }
    } else {
      //Auto-login failure
      // notebookAPI.nullifyToken(); //UNSAFE call within a logically assured re-initilization cycle (Interface is not initialized)
      settingsService.setCredentials("empty", "empty", "empty");
      Get.offAndToNamed(Routes.LABFOLDERLOGIN);
      Get.delete<AutoLoginController>();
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
      }
    } else {
      //Auto-login failure
      // notebookAPI.nullifyToken(); //UNSAFE call within a logically assured re-initilization cycle (Interface is not initialized)
      settingsService.setCredentials("empty", "empty", "empty");
      Get.offAndToNamed(Routes.LABFOLDERLOGIN);
      Get.delete<AutoLoginController>();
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
    Get.delete<AutoLoginController>();
  }

  /*============= RSPACE LOGIN ================= */
  Future<void> loginRSpace() async {
    // if in currentsettings, the API is RSPace, the token is not empty and the rooturl is correct, go straight to home
    // If user was logged in before
    if (currentSettings.rootURL.contains("researchspace") &&
        currentSettings.accessToken != "empty") {
      AppConfig.rootUrl = currentSettings.rootURL;
      var auth = await notebookAPI.loadAPI("RSpace");
      if (auth) {
        disposeAndTransfer();
        return;
      }
    } //Wasn't verified at this point
    Get.offAndToNamed(Routes.RSPACELOGIN);
    Get.delete<AutoLoginController>();
  }

  /*=============== GOOGLE ================*/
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
    Get.delete<AutoLoginController>();
  }

  void disposeAndTransfer() {
    Get.offAndToNamed(Routes.HOME);
    Get.delete<AutoLoginController>();
  }

// @TODO: Rayyan refactor here
  void logOut(bool elementaLogout) async {
    debugPrint("Logging out of ELN..");
    if (settingsService.getAPI() == "Google") {
      var googleService = Get.find<GoogleService>();
      await googleService.signOut();
      await Get.delete<GoogleService>();
    }
    settingsService.setCredentials("empty", "empty", "empty");
    settingsService.unmakeAdmin();
    notebookAPI.dispose();
    await Get.delete<NotebookAPI>();
    if (elementaLogout == true) {
      settingsService.setElementaToken("empty");
      Get.offAndToNamed(Routes.ELEMENTALOGIN);
    } else {
      Get.offAndToNamed(Routes.ELN);
    }
    settingsService.saveSettings();
    await Get.delete<AutoLoginController>();
  }

  @override
  void onReady() {}

  @override
  void onClose() {}

  void increment() => count.value++;
}
