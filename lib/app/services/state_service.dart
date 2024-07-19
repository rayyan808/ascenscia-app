import 'package:ascenscia/app/app_constants.dart';
import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/modules/home/controllers/home_controller.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class StateService extends GetxService {
  static const stateChannel = const MethodChannel('ascenscia.api/state');
  final box = GetStorage();
  late HomeController homeController;
  ExperimentController? experimentController;

  StateService(HomeController controller) {
    this.homeController = controller;
  }

  void onReady() {
    super.onReady();
    stateChannel.setMethodCallHandler(stateMethodCallHandler);
  }

  Future<dynamic> stateMethodCallHandler(MethodCall methodCall) async {
    switch (methodCall.method) {
      case "OS_LIFECYCLE_PAUSE":
        print("[Platform Service] OS Process Paused");
        saveManagedStates();
        break;
      case "OS_LIFECYCLE_RESUME":
        print("[Platform Service] OS Process Resumed");
        box.write(AppConstants.improperExitState, false);
        break;
      case "OS_LIFECYCLE_DESTROYED":
        print("[Platform Service] OS Process Destroyed");
        saveManagedStates();
        break;
      case "OS_LIFECYCLE_CREATED":
        var improperExitState = getExitState();
        if (improperExitState) {
          print("[Platform Service] App Exited with Improper Exit State...");
          homeController.loadState();
        }
        break;
    }
  }

  void saveManagedStates() {
    box.write(AppConstants.improperExitState, true);
    homeController?.saveState();
    experimentController?.saveState();
  }

  bool getExitState() {
    return box.read(AppConstants.improperExitState);
  }
}
