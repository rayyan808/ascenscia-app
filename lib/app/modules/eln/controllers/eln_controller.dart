import 'package:elementa/app/app_config.dart';
import 'package:elementa/app/data/models/settings_model.dart';
import 'package:elementa/app/routes/app_pages.dart';
import 'package:elementa/app/services/google_service.dart';
import 'package:elementa/app/services/notification_service.dart';
import 'package:elementa/app/services/settings_service.dart';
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
    previousAPI = await settingsService.getAPI();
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
        settingsService.setAPI("ElabJournal");
        loginElab(currentSettings);
        break;
      case 1://RSpace
        settingsService.setAPI("RSpace");
        loginRSpace(currentSettings);
        break;
      case 2://Google Drive
        settingsService.setAPI("Google");
        googleSignIn();
        break;
      default:
        print("Default switch case was invoked in ELN controller!");
        return;
    }
  }


  //// LOG IN ELABJOURNAL ////
  void loginElab(SettingsModel currentSettings) async {
      if (!currentSettings.admin) {
        print("The last log in was elab");
        print(currentSettings.rootURL.contains('elab'));
        bool rootContainsElab = currentSettings.rootURL.contains('elab');
        // If the accesstoken is not empty AND the rootURL contains elab (we should make it better later), use credentials

        if(rootContainsElab && currentSettings.accessToken != "empty"){
          settingsService.printCredentials();
          print("User credentials verified from previous session...Automatically logging in");
          AppConfig.rootUrl = currentSettings.rootURL;
          Get.offAndToNamed(Routes.HOME);
        }
        else{
          Get.offAndToNamed(Routes.QRLOGIN);
        }
      } else {
        print("Admin override. Injecting default ELABJOURNAL credentials.");
                                       
        settingsService.setCredentials("67b65d98be02ce1827b4b0301438ac98","https://elabjournal.com/api/v1/");
        settingsService.setAPI("ElabJournal");
        settingsService.saveSettings();
        AppConfig.rootUrl = currentSettings.rootURL;
        print("User credentials injected manually via admin override...Logging in");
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
          settingsService.setCredentials("eBimq6tgtiqginYmya5hvIYQWexfjw3V","https://community.researchspace.com/api/v1/");
          settingsService.setAPI("RSpace");
          settingsService.saveSettings();
          AppConfig.rootUrl = currentSettings.rootURL;
          Get.offAndToNamed(Routes.HOME);
    }
  }

  /*=============== GOOGLE ================*/
  Future<void> googleSignIn() async {
    try {
      var googleService = Get.put(GoogleService());
      googleService.signInWithGoogle();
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
