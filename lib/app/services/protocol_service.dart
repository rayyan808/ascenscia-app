import 'dart:convert';

import 'package:ascenscia/app/app_constants.dart';
import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notes_service.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/platform_service.dart';
import 'package:ascenscia/app/services/protocol_helper.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/services/timeline_service.dart';
import 'package:ascenscia/app/services/user_stats_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'dart:io' as io;

class ProtocolAPIService extends GetxService {
  SettingsService settingsService = Get.find<SettingsService>();
  PlatformService platformService = Get.find<PlatformService>();
  NetworkService networkService = Get.find<NetworkService>();
  NotificationService notificationService = Get.find<NotificationService>();
  late NotesService notesService;
  late UserStatsService userStatsService;
  late TimelineService timelineService;
  static const methodChannel = const MethodChannel('ascenscia.api/protocol');
  late ExperimentController experimentController;

  Future<T?> invokeMethod<T>(String method, [dynamic arguments]) {
    // activityChannel.invokeMap
    return ProtocolAPIService.methodChannel.invokeMethod(method, arguments);
  }

  Future<Map<K, V>?> invokeMapMethod<K, V>(String method, [dynamic arguments]) {
    return ProtocolAPIService.methodChannel.invokeMapMethod(method, arguments);
  }

  Future<dynamic> activityMethodCallHandler(
    MethodCall methodCall,
  ) async {
    switch (methodCall.method) {
      //Android only for some reason
      case "labOperatorSendNotes":
        debugPrint('sendingnotes');
        experimentController.sendToEln();
        break;
      case "startProtocol":
        return _performProtocolCommand();
      //ALSO UNUSED, REMOVE AFTER REFACTOR
      /* case "setTimer":
        return _performSetTimer(
            extractIntentValue(methodCall.arguments as String));*/

      ///SELECTED STEP IS UNUSED, REMOVE AFTER REFACTOR
      case "selectedStep":
        experimentController.selectedStep = methodCall.arguments;
        if (io.Platform.isAndroid)
          experimentController.androidState.selectedStep =
              experimentController.selectedStep;
        experimentController.saveableQueryExecuted(true);
        userStatsService.addProtocolStepCount();
        experimentController.update();
        break;
      case "sampleSearch": //iOS only
        return _performSampleSearch(methodCall.arguments as int);

      case "predictLUIS":
        var map = io.Platform.isIOS
            ? methodCall.arguments
            : (jsonDecode(methodCall.arguments)) as Map<String, dynamic>;
        return await predictLUIS(
            map["query"] as String, map["luisAppID"] as String);
      case "labOperatorCommand":
        String command = methodCall.arguments;
        return experimentController.performLabOperatorCommand(command);
      case "labOperatorWorkflowRunStatePatch":
        bool state = methodCall.arguments;
        debugPrint('This (LabOperator) workflow is now $state');
        return experimentController.setWorkflowStatus(state);
      case "finishNote":
        return experimentController.addNote();
      case "makeANote":
        return _performMakeANote();
      case "makeAStepNote":
        return _performMakeAStepNote();
      case "jump":
        return _performJump(methodCall.arguments as int);
      case "next":
        return _performNextStep();
      case "help":
        return _performHelp();
      case "previous":
        return _performPreviousStep();
      case "repeat":
        return _performRepeatStep();
      case "switchProtocol":
        io.Platform.isIOS
            ? _performSwitchProtocol(methodCall.arguments as int)
            : experimentController.switchProtocols(methodCall.arguments as int);
        break;
    }
  }

  void _performSwitchProtocol(int index) async {
    print(experimentController.protocolNamesList.length);
    if (experimentController.protocolNamesList.length <= 1) {
      speakTTS(AppConstants
          .there_are_no_other_protocols[settingsService.getTTSLanguage()]!
          .toString());
    }
    if (index > -1 && index <= experimentController.protocolNamesList.length) {
      speakTTS("Switching to ${experimentController.protocolNamesList[index]}");
      experimentController.switchProtocols(index);
    } else {
      speakTTS(AppConstants
          .invalid_protocol_number[settingsService.getTTSLanguage()]!
          .toString());
    }
  }

  Future<String> _performSetTimer(int? slotValue) async {
    if (slotValue == null) {
      return "I can't recognize this number.";
    } else {
      timelineService.timerSet("Timer set for $slotValue");
      var alarm = await countDown(slotValue);
      return alarm;
    }
  }

  Future<String> countDown(int timerSeconds) {
    // Imagine that this function is more complex and slow.
    return Future.delayed(
        Duration(minutes: timerSeconds),
        () => AppConstants.your_timer_has_ended[experimentController
                .settingsService.currentSettings.ttsLanguage]!
            .toString());
  }

  Future<String> _performSampleSearch(int index) async {
    if (experimentController.samples.length == 0) {
      return AppConstants
          .invalid_sample_number[settingsService.getTTSLanguage()]!
          .toString();
    }
    if (index > -1 && index <= experimentController.samples.length) {
      timelineService.sampleSearched(index);
      String nameString = AppConstants.your_sample_with_name[
                  experimentController
                      .settingsService.currentSettings.ttsLanguage]!
              .toString() +
          experimentController.samples[index].name +
          AppConstants.is_located_at[experimentController
                  .settingsService.currentSettings.ttsLanguage]!
              .toString();
      String locationString =
          experimentController.samples[index].location != "Location undefined"
              ? experimentController.samples[index].location
              : " ";
      String locationDrawerString =
          experimentController.samples[index].locationDrawer !=
                  "Drawer undefined"
              ? experimentController.samples[index].locationDrawer
              : " ";
      String locationBoxString =
          experimentController.samples[index].locationBox != "Box undefined"
              ? experimentController.samples[index].locationBox
              : " ";
      dynamic locationPositionString =
          experimentController.samples[index].locationPosition != -1
              ? " position " +
                  experimentController.samples[index].locationPosition
                      .toString()
              : "";
      return "$nameString $locationString $locationDrawerString $locationBoxString ${locationPositionString.toString()}";
    } else {
      return AppConstants
          .invalid_sample_number[settingsService.getTTSLanguage()]!
          .toString();
    }
  }

  // This is for the startProtocol intent (so basically starting the experiment)
  Future<String> _performProtocolCommand() async {
    experimentController.saveableQueryExecuted(true);
    experimentController.selectedStep = 0;
    if (experimentController.protocolModel.descriptions.isNotEmpty) {
      timelineService.protocolStarted();
      methodChannel.invokeMethod("protocolStarted");
      return experimentController
          .protocolModel.descriptions[experimentController.selectedStep];
    } else {
      notificationService
          .notifyClient("This experiment doesn't have a protocol.");
      return "No experiment";
    }
  }

  void speakTTS(String s) async {
    try {
      methodChannel.invokeMethod("TTS", s);
    } on PlatformException catch (e) {
      debugPrint("[Protocol Service][Speak TTS] ERROR INVOKING TTS CHANNEL: " +
          e.message.toString());
    }
  }
}
