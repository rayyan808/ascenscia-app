import 'package:elementa/app/app_config.dart';
import 'package:elementa/app/data/models/settings_model.dart';
import 'package:elementa/app/routes/app_pages.dart';
import 'package:elementa/app/services/google_service.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
class ElnController extends GetxController {
  SettingsService settingsService = Get.find();
  GoogleService googleService = Get.find();
  int index = 0;
  final count = 0.obs;
  final box = GetStorage();
  @override
  void onInit() {
    super.onInit();
  }
    void setIndex(int chosenIndex){
    index = chosenIndex;
  }
  Future<void> googleSignIn() async {
    try {
      await googleService.signInWithGoogle();
    } catch (error) {
      print(error);
    }
  }
  void choose() {
    //@TODO: Add Parameter index, refactor each API auth to its own method
    SettingsModel currentSettings = settingsService.loadSettings();
    if (currentSettings.accessToken == "empty" ||
        currentSettings.rootURL == "empty") {
      print("Invalid QR credentials [" +
          currentSettings.accessToken +
          " | " +
          currentSettings.rootURL +
          "], user must use QR");
      //re-direct to QR Scan
      //@TODO: Refactor Routes.login to QRScanner
      if (!currentSettings.admin) {
        Get.offAndToNamed(Routes.LOGIN);
      } else {
        currentSettings.accessToken = "22a05179479a60fc99a1b4f893f8871d";
        currentSettings.rootURL = "https://sandbox.elabjournal.com/api/v1/";
        AppConfig.rootUrl = currentSettings.rootURL;
        settingsService.saveSettings();
        print("Admin override. Default credentials injected.");
        print("ELN-Controller: " +
            currentSettings.accessToken +
            " | " +
            currentSettings.rootURL);
        print(
            "User credentials verified from previous session...Automatically logging in");
        Get.offAndToNamed(Routes.HOME);
      }
    } else {
      AppConfig.rootUrl = currentSettings.rootURL;
      print("ELN-Controller: " +
          currentSettings.accessToken +
          " | " +
          currentSettings.rootURL);
      print(
          "User credentials verified from previous session...Automatically logging in");
      Get.offAndToNamed(Routes.HOME);
    }
  }

  @override
  void onReady() {}

  @override
  void onClose() {}

  void increment() => count.value++;
}
