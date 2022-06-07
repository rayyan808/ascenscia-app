
import 'package:elementa/app/app_config.dart';
import 'package:elementa/app/data/api/experiment_api.dart';
import 'package:elementa/app/data/models/settings_model.dart';
import 'package:elementa/app/routes/app_pages.dart';
import 'package:elementa/app/services/google_service.dart';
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
  ExperimentAPI experimentAPI = Get.find<ExperimentAPI>();
  SettingsService settingsService = Get.find<SettingsService>();
  late SettingsModel currentSettings;
  @override
  void onInit() async {
    super.onInit();
    currentSettings = settingsService.currentSettings;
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
    print("choose");
    settingsService.loadSettings();
    switch (index) {
      case 0://ElabJournal
        loginElab();
        break;
      case 1://RSpace
        loginRSpace();
        break;
      case 2://Google Drive
        googleSignIn();
        break;
      case 3://LabFolder
        loginLabFolder();
        break;
      default:
        print("Default switch case was invoked in ELN controller!");
        return;
    }
  }
  void loginLabFolder() async {
      if(settingsService.getRootURL() == "https://eln.labfolder.com/api/v2/" && settingsService.getToken() != "empty"){
        print("Attempting to verify previous access token..");
        AppConfig.rootUrl = settingsService.getRootURL();
        var auth = await experimentAPI.loadAPI("LabFolder", {"token": settingsService.getToken()});
        if(auth){
          disposeAndTransfer();
        }
      } else { //Auto-login failure
          experimentAPI.nullifyToken(); //Safe call within a logically assured re-initilization cycle
          settingsService.setCredentials("empty", "empty", "empty");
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
  void loginElab() async {
        bool rootContainsElab = settingsService.getAPI() == "ElabJournal";
        // If the accesstoken is not empty AND the rootURL contains elab (we should make it better later), use credentials

        if(rootContainsElab && currentSettings.accessToken != "empty"){
          print("Attempting to verify previous credentials..");
          AppConfig.rootUrl = settingsService.getRootURL();
          var auth = await experimentAPI.loadAPI("ElabJournal");
          if(auth) {
            disposeAndTransfer();
            return;
          }
        } //Wasn't verified at this point
        Get.offAndToNamed(Routes.QRLOGIN);
    }

  /*============= RSPACE LOGIN ================= */
  void loginRSpace() async {
    // if in currentsettings, the API is RSPace, the token is not empty and the rooturl is correct, go straight to home
      // If user was logged in before
    if(currentSettings.rootURL == "https://community.researchspace.com/api/v1/" && currentSettings.accessToken != "empty"){
      AppConfig.rootUrl = currentSettings.rootURL;
      var auth = await experimentAPI.loadAPI("RSpace");
      if(auth) { disposeAndTransfer(); return; } 
    }
    Get.offAndToNamed(Routes.RSPACELOGIN);
    
  }

  /*=============== GOOGLE ================*/
   /*=============== GOOGLE ================*/
  Future<void> googleSignIn() async {
    try {
      settingsService.setCredentials("Google", "empty", "empty");
      settingsService.saveSettings();
      var auth = await experimentAPI.loadAPI("Google", {"GoogleService": Get.put<GoogleService>(GoogleService())});
      if(auth) { disposeAndTransfer(); return; }
    } catch (error) {
      NotificationService notificationService = Get.put(NotificationService());
      notificationService.notifyClientError("Login failed.");
      print(error);
    }
    Get.offAndToNamed(Routes.ELN); 
  }
  void disposeAndTransfer(){
    Get.offAndToNamed(Routes.HOME); 
    Get.delete<ElnController>();
  }
  @override
  void onReady() {}

  @override
  void onClose() {}

  void increment() => count.value++;
}
