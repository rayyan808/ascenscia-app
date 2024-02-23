import 'dart:convert';

import 'package:ascenscia/app/app_config.dart';
import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/modules/tutorial/controllers/tutorial_controller.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notes_service.dart';
import 'package:ascenscia/app/services/platform_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/services/timeline_service.dart';
import 'package:ascenscia/app/services/user_stats_service.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sprintf/sprintf.dart';
import './service_helpers.dart/activity_helper.dart';
import 'dart:io' as io;

import 'package:flutter/foundation.dart';

class ActivityService extends GetxService {
  SettingsService settingsService = Get.find<SettingsService>();
  PlatformService platformService = Get.find<PlatformService>();
  NetworkService networkService = Get.find<NetworkService>();
  late NotesService notesService;
  late UserStatsService userStatsService;
  late TimelineService timelineService;
  static const activityChannel = const MethodChannel('elementa.api/spokestack');
  late ExperimentController experimentController;
  late TutorialController tutorialController;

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

  /* Notifies Intent Recognizer to only accept _intent */
  void setIntentFilter(String _intent) {
    ActivityService.activityChannel.invokeMethod("filterIntent", _intent);
  }

  Future<dynamic> deleteFile(String audioPath) {
    return ActivityService.activityChannel
        .invokeMethod("deleteFile", audioPath);
  }

  Future<Map<String, dynamic>> predictLUIS(String query, String appID) async {
    print("Flutter is calling DIO for LUIS query: " +
        query +
        "on APP ID: " +
        appID);
    print(LUISConfig.endpoint);
    var url = sprintf(LUISConfig.endpoint, [appID, query]);
    print("URL: " + url);
    var res = await networkService.get(url, headers: {
      "Accept": "application/json",
      "Content-Type": 'application/json'
    });
    var objEncoded = json.encode(res.data);
    var obj2 = json.decode(objEncoded);
    print("OBJ2");
    print(obj2);
    print(obj2['topScoringIntent']['intent']);
    print(obj2['entities']);
    var intent = obj2!['topScoringIntent']['intent'];
    print(intent);
    var entities = obj2!['entities'] as List;
    var entity;
    if(entities.isEmpty){
      print("entities is empty");
      entity = {'empty': 'empty'};
    } else {
      print("entities is not empty!");
      entity = entities[0];
    }
    print(entity);
    return {"intent": intent, "entity": entity};
  }

  /* Notifies Wakeword Recognizer to abort lifecycle trigger after Wakeword Recognition */
  void setWakewordCatcher(bool _val) {
    ActivityService.activityChannel.invokeMethod("catchWakeword", _val);
  }

  void latchExperimentController() {
    experimentController = Get.find<ExperimentController>();
    timelineService = Get.find<TimelineService>();
    userStatsService = Get.find<UserStatsService>();
    notesService = Get.find<NotesService>();
  }

  void latchTutorialController() {
    tutorialController = Get.find<TutorialController>();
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
    // TODO: implement onClose
    super.onClose();
  }
}
