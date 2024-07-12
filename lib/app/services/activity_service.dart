import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/modules/experiment/states/controller_state.dart';
import 'package:ascenscia/app/modules/table/controllers/table_controller.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notes_service.dart';
import 'package:ascenscia/app/services/platform_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/services/timeline_service.dart';
import 'package:ascenscia/app/services/user_stats_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import './service_helpers.dart/activity_helper.dart';

class ActivityService extends GetxService {
  SettingsService settingsService = Get.find<SettingsService>();
  PlatformService platformService = Get.find<PlatformService>();
  NetworkService networkService = Get.find<NetworkService>();
  late NotesService notesService;
  late UserStatsService userStatsService;
  late TimelineService timelineService;
  static const activityChannel = const MethodChannel('ascenscia.api/voice');
  late ExperimentController experimentController;
  late ExperimentControllerState experimentControllerState;
  late TableController tableController;

  Future<T?> invokeMethod<T>(String method, [dynamic arguments]) {
    // activityChannel.invokeMap
    return ActivityService.activityChannel.invokeMethod(method, arguments);
  }

  Future<Map<K, V>?> invokeMapMethod<K, V>(String method, [dynamic arguments]) {
    return ActivityService.activityChannel.invokeMapMethod(method, arguments);
  }

  void speakTTS(String s) async {
    try {
      ActivityService.activityChannel.invokeMethod("TTS", s);
    } on PlatformException catch (e) {
      debugPrint("[TTS] ERROR INVOKING TTS CHANNEL: " + e.message.toString());
    }
  }

  Future<dynamic> deleteFile(String audioPath) {
    return ActivityService.activityChannel
        .invokeMethod("deleteFile", audioPath);
  }

  /* Notifies Wakeword Recognizer to abort lifecycle trigger after Wakeword Recognition */
  void setWakewordCatcher(bool _val) {
    ActivityService.activityChannel.invokeMethod("catchWakeword", _val);
  }

  void latchExperimentController() {
    experimentController = Get.find<ExperimentController>();
    experimentControllerState = experimentController.state;
    timelineService = Get.find<TimelineService>();
    userStatsService = Get.find<UserStatsService>();
    notesService = Get.find<NotesService>();
  }

  void latchTableController(TableController tableController) {
    this.tableController = tableController;
  }

  @override
  void onReady() {
    debugPrint("Activity Service Spooling..");
    ActivityService.activityChannel
        .setMethodCallHandler(activityMethodCallHandler);
    super.onReady();
  }

  @override
  void onInit() {
    super.onInit();
  }

  @override
  void onClose() {
    super.onClose();
  }
}
