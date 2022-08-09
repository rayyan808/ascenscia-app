import 'package:elementa/app/app_config.dart';
import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/data/api/protocol_api.dart';
import 'package:elementa/app/data/models/experiment_model.dart';
import 'package:elementa/app/data/models/protocol_model.dart';
import 'package:elementa/app/routes/app_pages.dart';
import 'package:elementa/app/services/elementa_service.dart';
import 'package:get/get.dart';

class ProtocolsController extends GetxController {
  LoadingState loadingState = LoadingState.waiting;
  late ExperimentModel experimentModel;
  List<ProtocolModel> nestedProtocols = [];
  ElementaService elementaService = Get.find<ElementaService>();
  ProtocolApi protocolApi = Get.find<ProtocolApi>();

  @override
  void onInit() {
    experimentModel = Get.arguments as ExperimentModel;
    print('experiment model is: ' + experimentModel.toString());
    getProtocols();

    super.onInit();
  }

  @override
  void onReady() {
    super.onReady();
  }

  onExperimentTap(dynamic expJournalID) async {
    print(expJournalID);
    Get.toNamed(Routes.EXPERIMENT, arguments: experimentModel, parameters: {'expJournalID' : expJournalID});
  }

  void getProtocols() async {
    loadingState = LoadingState.waiting;
    update();
    print("Grabbing Protocols for ${experimentModel.name}");
    protocolApi
        .getAll(experimentModel)
        .then((_) => {
              print(experimentModel.protocols.length),
          if (experimentModel.protocols.length > 0)
            {
              loadingState = LoadingState.done,
              nestedProtocols = experimentModel.protocols,
            }
          else
            {loadingState = LoadingState.empty}
        },
        onError: (error) => {
          ErrorConfig.errorMessage = error.toString()
        })
        .whenComplete(() =>
        update());
  }

  @override
  void onClose() {}
}
