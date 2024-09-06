import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/modules/experiment/states/controller_state.dart';
import 'package:ascenscia/app/modules/table/controllers/table_controller.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/platform_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/services/timeline_service.dart';
import 'package:ascenscia/app/services/user_stats_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class FlutterUIService extends GetxService {
  SettingsService settingsService = Get.find<SettingsService>();
  PlatformService platformService = Get.find<PlatformService>();
  NetworkService networkService = Get.find<NetworkService>();
  NotificationService notificationService = Get.find<NotificationService>();
  late UserStatsService userStatsService;
  late TimelineService timelineService;
  static const methodChannel = const MethodChannel('ascenscia.api/UI');
  late ExperimentController experimentController;
  late ExperimentControllerState experimentControllerState;
  late TableController tableController;

  @override
  void onReady() {
    debugPrint("Flutter UI Service Spooling..");
    methodChannel.setMethodCallHandler(methodCallHandler);
    super.onReady();
  }

  void latchExperimentController(ExperimentController experimentController) {
    this.experimentController = experimentController;
  }

  void latchTableController(TableController tableController) {
    this.tableController = tableController;
  }

  Future<dynamic> methodCallHandler(
    MethodCall methodCall,
  ) async {
    switch (methodCall.method) {
      case "notifyClient":
        notificationService.notifyClient(methodCall.arguments.toString());
        break;
      case "toggleSpinner":
        var toggleVal = methodCall.arguments as bool;
        experimentControllerState.spinnerState = toggleVal;
        experimentController.update();
        // tableController.spinnerState = toggleVal;
        // tableController.update();
        break;
      case "toggleSpinnerTable":
        var toggleVal = methodCall.arguments as bool;
        tableController.spinnerState = toggleVal;
        tableController.update();
        break;
      case "toggleStopButton":
        var toggleVal = methodCall.arguments as bool;
        experimentControllerState.stopButton = toggleVal;
        experimentController.update();
        break;
      case "updateTimer":
        experimentControllerState.timerTime = methodCall.arguments as int;
        experimentControllerState.timerString =
            formatMinutesSeconds(experimentControllerState.timerTime);
        experimentController.update();
        break;
      case "updateTimerTwo":
        experimentControllerState.timerTimeTwo = methodCall.arguments as int;
        experimentControllerState.timerStringTwo =
            formatMinutesSeconds(experimentControllerState.timerTimeTwo);
        experimentController.update();
        break;
      case "updateTimerThree":
        experimentControllerState.timerTimeThree = methodCall.arguments as int;
        experimentControllerState.timerStringThree =
            formatMinutesSeconds(experimentControllerState.timerTimeThree);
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
