import 'package:elementa/app/app_config.dart';
import 'package:elementa/app/data/models/settings_model.dart';
import 'package:elementa/app/routes/app_pages.dart';
import 'package:elementa/app/services/google_service.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
class ElnController extends GetxController {
  int index = 0;
  final count = 0.obs;
  final box = GetStorage();
  SettingsService settingsService = Get.find<SettingsService>();
  @override
  void onInit() {
    super.onInit();
  }
    void setIndex(int chosenIndex){
    index = chosenIndex;
  }
  Future<void> googleSignIn() async {
    try {

      var googleService = Get.put(GoogleService());
      bool result = await googleService.signInWithGoogle();
      if(result){
        print("[ELN Controller] Login Successful.");
      } else {
        print("[ELN Controller] Google Login Error.");
      }
    } catch (error) {
      print(error);
    }
  }
  void choose() {
    switch (index) {
      case 0://ElabJournal
        elabJournalQR();
        break;
      case 1://RSpace
        loginRSpace();
        break;
      case 2://Google Drive
        googleSignIn();
        break;
      default:
        print("Default switch case was invoked in ELN controller!");
        return;
    }
    //@TODO:refactor each API auth to its own method
    
  }
  void elabJournalQR() async {

    SettingsModel currentSettings = settingsService.loadSettings();
    var prevApi = await settingsService.getAPI();
    if (!settingsService.hasValidElabJournalQR() && prevApi == "ElabJournal") {
      //@TODO: Refactor Routes.login to QRScanner
      if (!currentSettings.admin) {
        print("Invalid QR credentials, re-directing to QR Scanner");
        Get.offAndToNamed(Routes.QRLOGIN);
      } else {  
        print("Admin override. Injecting default ELABJOURNAL credentials.");
                                       
        settingsService.setCredentials("67b65d98be02ce1827b4b0301438ac98","https://elabjournal.com/api/v1/");
        settingsService.setAPI("ElabJournal");
        settingsService.saveSettings();
        AppConfig.rootUrl = currentSettings.rootURL;
        print("User credentials injected manually via admin override...Logging in");
        Get.offAndToNamed(Routes.HOME);
      }
      settingsService.printCredentials();
    } else {
      AppConfig.rootUrl = currentSettings.rootURL;
      settingsService.setAPI("ElabJournal");
      print("User credentials verified from previous session...Automatically logging in");
      settingsService.printCredentials();
      Get.offAndToNamed(Routes.HOME);
    }
  }
  void loginRSpace(){
    SettingsModel currentSettings = settingsService.loadSettings();
    if(!currentSettings.admin){
      print("NOT IMPLEMENTED YET");
      Get.offAndToNamed(Routes.RSPACELOGIN);
    } else {
      print("Admin override. Injecting default RSPACE credentials.");
      settingsService.setCredentials("6fyJ9o47mIbuyryVSMB8EKsGVnsL08G4","https://community.researchspace.com/api/v1/");
      settingsService.setAPI("RSpace");
      settingsService.saveSettings();
      AppConfig.rootUrl = currentSettings.rootURL;
      Get.offAndToNamed(Routes.HOME);
    }
  }
  @override
  void onReady() {}

  @override
  void onClose() {}

  void increment() => count.value++;
}
