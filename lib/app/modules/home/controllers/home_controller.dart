import 'dart:convert';
import 'dart:io' as io;
import 'package:elementa/app/app_config.dart';
import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/data/api/expierment_api.dart';
import 'package:elementa/app/data/models/auth_model.dart';
import 'package:elementa/app/data/models/experiment_collection.dart';
import 'package:elementa/app/data/models/experiment_model.dart';
import 'package:elementa/app/data/models/user_stats_model.dart';
import 'package:elementa/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:elementa/app/routes/app_pages.dart';
import 'package:elementa/app/services/bluetooth_service.dart';
import 'package:elementa/app/services/platform_service.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:elementa/app/services/user_stats_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:googleapis/versionhistory/v1.dart';

class HomeController extends GetxController {
  SettingsService settingsService = Get.find();
  BluetoothService bluetoothService = Get.find();
  PlatformService platformService = Get.put(PlatformService());
  ExpiermentApi expiermentApi = Get.put(ExpiermentApi());
  ExperimentCollection finalExperimentCollection = ExperimentCollection.fromExperimentList([]);
  late ExperimentCollection filteredCollection;
  int selectedIndex = 0;
  int languageIndex = 0;
  LoadingState loadingState = LoadingState.waiting;

  AuthModel currrentUser() => settingsService.currentUser;
  String filter = "";
  String language = "English";


  @override
  void onReady() {
    super.onReady();
    AppConfig.researchField = settingsService.getResearchField();
    getSettings();
    getExperiments();
    bluetoothService.init();
  }

  void getSettings() async{
    var lan = await settingsService.getLanguage();
    print('the language in the home controller was loaded as $lan');
    if(lan == "English"){
      print('it was english!');
      language = "English";
    }
    else if(lan == "French"){
      print('it was french!');
      language = "French";
    }
    else if(lan == "German"){
      print('it was german!');
      language = "German";
    }
    else{
    print('it was japanese!');
    language = "Japanese";
    }
  }

  void setSelectedIndex(int index) {
    print("[HOME CONTROLLER] Selected index: $index");
    this.selectedIndex = index;
    update();
  }


  void setSilenceWindow(double val) {
    print("[Flutter] Silence Slider $val");
    platformService.setSilenceWindow(val);
  }

  void setLowPass(double val) {
    print("[Flutter] Low Pass $val");
    platformService.setLowPass(val * 0.01);
  }

  void getExperiments() async {
    print("[HOME CONTROLLER] Getting experiments from Experiment API");
    loadingState = LoadingState.waiting;
    //Check for valid internet connection
    var str = await platformService.isInternetAvailable() ? "YES": "NO";
    print("[HOME CONTROLLER] isInternetAvailable: $str");
    try {
      Future<ExperimentCollection> experimentCollection = expiermentApi.getAll();
      filteredCollection = await experimentCollection;
      experimentCollection
          .then((collection) => {
                print(
                    "[HOME CONTROLLER] Experiment API created collection: ${experimentCollection}"),
                finalExperimentCollection = collection,
                if ((collection.data.length) > 0)
                  {
                    print(
                        "[HOME CONTROLLER] Experiment API has formulated ${collection.totalRecords} experiments Loading State: done"),
                    loadingState = LoadingState.done
                  }
                else
                  {
                    print(
                        "[HOME CONTROLLER] Experiment API returned no data object. Loading State: empty"),
                    loadingState = LoadingState.empty,
                  }
              });
    }
     catch (e) {
      print("Error during Experiment Collection retrieval. $e");
      loadingState = LoadingState.error;
      ErrorConfig.errorMessage = e.toString();
    } finally{
      update();
    }
  }

  void filterExperiments() async {
    // If the user types in 3 characters, start filtering
    print(filter);
    //if(filter.length > 2){
      // Go over each experiment and compare the name with the filter. If its a match add it to the list
      finalExperimentCollection.data.forEach((experimentModel) {
        //print(value['name']);
        if(!experimentModel.name.toLowerCase().contains(filter)){
          experimentModel.visible = false;
        }
          else{
            experimentModel.visible = true;
        }
      });
    update();
    //}
  }

  onExperimentTap(ExperimentModel experimentModel) {
    print("Clicked on ${experimentModel.name}, deleting Experiment Controller.");
    Get.delete<ExperimentController>().whenComplete(() => Get.toNamed(Routes.EXPERIMENT, arguments: experimentModel));
    
  }

  logOut() async {
    print("logging out..");
    settingsService.setCredentials("empty", "empty");
    settingsService.setAPI("empty");
    settingsService.saveSettings();
    print(
        "the root url is now gone: ${settingsService.currentSettings.rootURL}");
    await FirebaseAuth.instance.signOut();
    Get.offAndToNamed(Routes.ELEMENTALOGIN);
  }
}
