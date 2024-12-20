import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/modules/experiment/state/experiment_state.dart';
import 'package:ascenscia/app/modules/table/controllers/table_controller.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/platform_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/services/timeline_service.dart';
import 'package:ascenscia/app/services/user_stats_service.dart';
import 'package:ascenscia/main.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class FlutterUIService {
  SettingsService settingsService = getIt<SettingsService>();
  PlatformService platformService = getIt<PlatformService>();
  NetworkService networkService = getIt<NetworkService>();
  NotificationService notificationService = getIt<NotificationService>();
  late UserStatsService userStatsService;
  late TimelineService timelineService;
  static const methodChannel = const MethodChannel('ascenscia.api/UI');
  late ExperimentController experimentController;
  late RestorableExperimentState experimentState;
  late TableController tableController;

  FlutterUIService() {
    debugPrint("Flutter UI Service Spooling..");
    methodChannel.setMethodCallHandler(methodCallHandler);
  }
  void latchExperimentController(ExperimentController experimentController) {
    this.experimentController = experimentController;
    this.experimentState = experimentController.experimentState;
  }

  void latchTableController(TableController tableController) {
    this.tableController = tableController;
  }

  Future<dynamic> methodCallHandler(
    MethodCall methodCall,
  ) async {
    switch (methodCall.method) {
      // case "notifyClient":
      //   notificationService.notifyClient(methodCall.arguments.toString());
      //   break;
      case "toggleSpinner":
        var toggleVal = methodCall.arguments as bool;
        experimentState.value.spinnerState = toggleVal;

        // tableController.spinnerState = toggleVal;
        // tableController.update();
        break;
      case "connectingToBTAttempt":
        var toggleVal = methodCall.arguments as bool;
        print("SHOULD SET THE BT THING TO $toggleVal");
        experimentState.value.connectingToBTAttempt = toggleVal;
        break;
      case "toggleSpinnerTable":
        var toggleVal = methodCall.arguments as bool;
        tableController.spinnerState = toggleVal;
        break;
      case "toggleStopButton":
        var toggleVal = methodCall.arguments as bool;
        experimentState.value.stopButton = toggleVal;

        break;
    }
  }

  Future<T?> invokeMethod<T>(String method, [dynamic arguments]) {
    return methodChannel.invokeMethod(method, arguments);
  }
}
