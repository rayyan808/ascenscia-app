import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/data/api/expierment_api.dart';
import 'package:elementa/app/data/models/auth_model.dart';
import 'package:elementa/app/data/models/experiment_collection.dart';
import 'package:elementa/app/data/models/experiment_model.dart';
import 'package:elementa/app/routes/app_pages.dart';
import 'package:elementa/app/services/bluetooth_service.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:get/get.dart';

class HomeController extends GetxController {
  SettingsService settingsService = Get.find();
  BluetoothService bluetoothService = Get.find();
  ExpiermentApi expiermentApi = Get.find<ExpiermentApi>();
  int selectedIndex = 0;
  late ExperimentCollection experimentCollection;
  LoadingState loadingState = LoadingState.waiting;
  AuthModel currrentUser() => settingsService.currentUser;
  String filter = "";
  @override
  void onReady() {
    super.onReady();
    getExperiments();
    bluetoothService.init();
  }

  void setSelectedIndex(int index) {
    print("[HOME CONTROLLER] Selected index: $index");
    this.selectedIndex = index;
    update();
  }

  void getExperiments() async {
    try {
      print("[HOME CONTROLLER] Getting experiments from Experiment API");
      experimentCollection = await expiermentApi.getAll();
      print("[HOME CONTROLLER] Experiment API returned no data object.");
      if ((experimentCollection.data.length) > 0) {
        print("[HOME CONTROLLER] Experiment API returned data object with length > 0");
        loadingState = LoadingState.done;
      }else{
        print("[HOME CONTROLLER] Experiment API returned no data object.");
        loadingState = LoadingState.empty;
      }
    } catch (ex) {
      print("[HOME CONTROLLER] [ERROR] Experiment API returned an error in loadingState");
      loadingState = LoadingState.error;
    } finally {
      update();
    }
  }

  onExperimentTap(ExperimentModel experimentModel) {
    Get.toNamed(Routes.EXPERIMENT, arguments: experimentModel);
  }
}
