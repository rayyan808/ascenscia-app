import 'dart:convert';

import 'package:elementa/app/app_api_url.dart';
import 'package:elementa/app/app_config.dart';
import 'package:elementa/app/data/models/settings_model.dart';
import 'package:elementa/app/routes/app_pages.dart';
import 'package:elementa/app/services/google_service.dart';
import 'package:elementa/app/services/network_service.dart';
import 'package:elementa/app/services/notification_service.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
class ElnController extends GetxController {
  int index = 0;
  String previousAPI = "empty";
  bool signedIn = false;
  final count = 0.obs;
  final box = GetStorage();
  SettingsService settingsService = Get.find<SettingsService>();
  @override
  void onInit() async {
    super.onInit();
    signedIn = await isAPISaved();
    previousAPI = settingsService.getAPI();
    index = UiConstants.elnTiles[previousAPI]!;
    update();
  }

  void setIndex(int chosenIndex){
    index = chosenIndex;
  }

  Future<bool> isAPISaved() async {
    previousAPI = await settingsService.getAPI();
    if(previousAPI != "empty"){
      print('User was signed into $previousAPI, loading again..');
      return true;
    }
    else{
      print('User was logged out, allowing ELN selection');
      return false;
    }
  }

  int getIndexPrevAPI() {
    switch (previousAPI) {
      case "ElabJournal":
        index = 0;
        return index;
      case "RSpace":
        index = 1;
        return index;
      case "Google":
        index = 2;
        return index;
      default:
        print("Logical error, getIndexPrevAPI went to default case");
        index = 0;
        return 0;
    }
  }


  void choose() {
    SettingsModel currentSettings = settingsService.loadSettings();
    switch (index) {
      case 0://ElabJournal
        loginElab(currentSettings);
        break;
      case 1://RSpace
        loginRSpace(currentSettings);
        break;
      case 2://Google Drive
        googleSignIn();
        break;
      case 3://LabFolder
        loginLabFolder(currentSettings);
        break;
      default:
        print("Default switch case was invoked in ELN controller!");
        return;
    }
  }
  void loginLabFolder(SettingsModel currentSettings) async {
      print("logging into labfolder..");
      if(currentSettings.rootURL == "https://eln.labfolder.com/api/v2/" && currentSettings.accessToken != "empty"){
        AppConfig.rootUrl = currentSettings.rootURL;
        Get.offAndToNamed(Routes.HOME);
      }
      else{
        print('log in screen');
        Get.offAndToNamed(Routes.LABFOLDERLOGIN);
      }
      // settingsService.setCredentials("LabFolder", "empty","https://eln.labfolder.com/api/v2/");
      // AppConfig.rootUrl = "https://eln.labfolder.com/api/v2/";
      // var networkService = Get.put(NetworkService());
      // var response = await networkService.post(LabFolderApi.login, body: jsonEncode({"user": "l.pinter@elementalabs.com", "password": "testtest"}));
      // print(response.data['token']);
      // settingsService.setCredentials("LabFolder", response.data['token'],"https://eln.labfolder.com/api/v2/");
      // Get.offAndToNamed(Routes.HOME);
  }

  //// LOG IN ELABJOURNAL ////
  void loginElab(SettingsModel currentSettings) async {
      if (!currentSettings.admin) {
        bool rootContainsElab = currentSettings.currentAPI.contains("elab");
        // If the accesstoken is not empty AND the rootURL contains elab (we should make it better later), use credentials

        if(rootContainsElab && currentSettings.accessToken != "empty"){
          print("User credentials verified from previous session...Automatically logging in");
          AppConfig.rootUrl = currentSettings.rootURL;
          Get.offAndToNamed(Routes.HOME);
        }
        else{
          Get.offAndToNamed(Routes.QRLOGIN);
        }
      } else {
        print("Admin override. Injecting default ELABJOURNAL credentials.");         
        settingsService.setCredentials("ElabJournal", "2ed4a6003962a4ae164ce554f398ab93","https://elabjournal.com/api/v1/");
        Get.offAndToNamed(Routes.HOME);
      }
    }

  /*============= RSPACE LOGIN ================= */
  void loginRSpace(SettingsModel currentSettings){
    // if in currentsettings, the API is RSPace, the token is not empty and the rooturl is correct, go straight to home
    if(!currentSettings.admin){
      // If user was logged in before
      if(currentSettings.rootURL == "https://community.researchspace.com/api/v1/" && currentSettings.accessToken != "empty"){
        AppConfig.rootUrl = currentSettings.rootURL;
        Get.offAndToNamed(Routes.HOME);
      }
      else{
        Get.offAndToNamed(Routes.RSPACELOGIN);
      }
    } else {
          print("Admin override. Injecting default RSPACE credentials.");
          settingsService.setCredentials("RSpace", "eBimq6tgtiqginYmya5hvIYQWexfjw3V","https://community.researchspace.com/api/v1/");
          Get.offAndToNamed(Routes.HOME);
    }
  }

  /*=============== GOOGLE ================*/
   /*=============== GOOGLE ================*/
  Future<void> googleSignIn() async {
    try {
      settingsService.setCredentials("Google", "empty", "empty");
      settingsService.saveSettings();
      var googleService = Get.put(GoogleService());
      var res = await googleService.signInWithGoogle();
      res == true ? Get.offAndToNamed(Routes.HOME) : Get.offAndToNamed(Routes.ELN);
    } catch (error) {
      NotificationService notificationService = Get.put(NotificationService());
      notificationService.notifyClientError("Login failed.");
      print(error);
    }
  }


  @override
  void onReady() {}

  @override
  void onClose() {}

  void increment() => count.value++;
}
