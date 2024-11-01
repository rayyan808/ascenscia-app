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
        experimentController.update();
        // tableController.spinnerState = toggleVal;
        // tableController.update();
        break;
      case "toggleSpinnerTable":
        var toggleVal = methodCall.arguments as bool;
        tableController.spinnerState = toggleVal;
        //  tableController.update();
        break;
      case "toggleStopButton":
        var toggleVal = methodCall.arguments as bool;
        experimentState.value.stopButton = toggleVal;
        experimentController.update();
        break;
      case "updateTimer":
        experimentState.value.timerTime = methodCall.arguments as int;
        experimentState.value.timerString =
            formatMinutesSeconds(experimentState.value.timerTime);
        experimentController.update();
        break;
      case "updateTimerTwo":
        experimentState.value.timerTimeTwo = methodCall.arguments as int;
        experimentState.value.timerStringTwo =
            formatMinutesSeconds(experimentState.value.timerTimeTwo);
        experimentController.update();
        break;
      case "updateTimerThree":
        experimentState.value.timerTimeThree = methodCall.arguments as int;
        experimentState.value.timerStringThree =
            formatMinutesSeconds(experimentState.value.timerTimeThree);
        experimentController.update();
        break;
    }
  }

  Future<T?> invokeMethod<T>(String method, [dynamic arguments]) {
    return methodChannel.invokeMethod(method, arguments);
  }

  String formatMinutesSeconds(int totalSeconds) {
    final duration = Duration(seconds: totalSeconds);
    final minutes = duration.inMinutes;
    final seconds = totalSeconds % 60;

    final minutesString = '$minutes'.padLeft(2, '0');
    final secondsString = '$seconds'.padLeft(2, '0');
    return '$minutesString:$secondsString';
  }
}
