import 'package:ascenscia/app/data/api/notebook_api.dart';
import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/models/experiment_model.dart';
import 'package:ascenscia/app/data/models/protocol_model.dart';
import 'package:ascenscia/app/modules/home/controllers/home_controller.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/services/elementa_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:get/get.dart';
import 'package:flutter/foundation.dart';

class ProtocolsController extends GetxController {
  LoadingState loadingState = LoadingState.waiting;
  late ExperimentModel experimentModel;
  List<ProtocolModel> nestedProtocols = [];
  ElementaService elementaService = Get.find<ElementaService>();
  SettingsService settingsService = Get.find<SettingsService>();
  NotebookAPI notebookAPI = Get.put(NotebookAPI());

  @override
  void onInit() async {
    experimentModel = Get.arguments as ExperimentModel;
    super.onInit();
  }

  void performCheck() async {
    if (experimentModel.protocols.isNotEmpty) {
      loadingState = LoadingState.done;
      nestedProtocols = experimentModel.protocols;
      update();
    } else {
      debugPrint("Entered controller with empty protocol model list");
      await notebookAPI.notebookInterface!.getProtocols(experimentModel);
      performCheck();
    }
  }

  @override
  void onReady() {
    debugPrint('experiment model is: ' + experimentModel.toString());
    loadingState = LoadingState.done;
    nestedProtocols = experimentModel.protocols;
    if (nestedProtocols.length == 1) {
      debugPrint('only one protocol!');
      //RonProtocolTap(0);
    }
    update();
    //getProtocols();
    // performCheck();
    super.onReady();
  }

  onProtocolTap(int index) async {
    if (settingsService.getAPI() == "LabFolder") {
      experimentModel.studyID = experimentModel.protocols[index].expJournalID;
    }
    //Unload resources no longer relevant to Get.back()
    Get.delete<HomeController>();
    Get.offAndToNamed(Routes.EXPERIMENT,
        arguments: experimentModel, parameters: {'index': index.toString()});
    Get.delete<ProtocolsController>();
  }

  @override
  void onClose() {}
}
