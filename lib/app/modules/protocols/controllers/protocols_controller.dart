import 'package:elementa/app/app_config.dart';
import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/data/api/nested_protocols_api.dart';
import 'package:elementa/app/data/models/experiment_model.dart';
import 'package:elementa/app/data/models/nested_protocols_model.dart';
import 'package:elementa/app/modules/help/views/components/feedback_dialog.dart';
import 'package:elementa/app/routes/app_pages.dart';
import 'package:elementa/app/services/elementa_service.dart';
import 'package:get/get.dart';

class ProtocolsController extends GetxController {
  LoadingState loadingState = LoadingState.waiting;
  late ExperimentModel experimentModel;
  List<NestedProtocolsModel> nestedProtocols = [];
  ElementaService elementaService = Get.find<ElementaService>();
  NestedProtocolsApi nestedProtocolApi = Get.put(NestedProtocolsApi());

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
    nestedProtocolApi
        .getAll(experimentModel)
        .then(
            (value) => {
              print(value),
          if (value.length > 0)
            {
              loadingState = LoadingState.done,
              nestedProtocols = value,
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
