import 'dart:convert';

import 'package:ascenscia/app/app_config.dart';
import 'package:ascenscia/app/app_constants.dart';
import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notes_service.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/platform_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/services/timeline_service.dart';
import 'package:ascenscia/app/services/user_stats_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'dart:io' as io;

import 'package:sprintf/sprintf.dart';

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
    return methodChannel.invokeMethod(method, arguments);
  }

  Future<dynamic> methodCallHandler(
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
        print("predict luis on flutter");
        var query = methodCall.arguments as String;
        print("Got call from native");
        return await predictLUIS(query);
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
        print("Flutter next api call...");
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

  Future<Map<String, dynamic>> predictLUIS(String query) async {
    String appID = settingsService.getLuisAppID();
    var number = -1;
    var secondNumber = -1;
    var onPremiseMode = settingsService.getOnPremiseMode();
    var url = sprintf(
        onPremiseMode
            ? AzureConfig.onPremiseLUISEndpoint
            : AzureConfig.cloudLUISEndpoint,
        [appID, query]);
    print("URL: " + url);
    var res = await networkService.get(url, headers: {
      "Accept": "application/json",
      "Content-Type": 'application/json'
    });
    var objEncoded = json.encode(res.data);
    var obj2 = json.decode(objEncoded);
    var intent = obj2!['prediction']['topIntent'];
    var entities = obj2!['prediction']['entities'];

    if (entities != null && entities.toString() != "{}") {
      if (entities["number"].length == 1) {
        number =
            entities == null || entities.isEmpty ? {} : entities["number"][0];
      }
      if (entities["number"].length == 2) {
        number =
            entities == null || entities.isEmpty ? {} : entities["number"][0];
        secondNumber =
            entities == null || entities.isEmpty ? {} : entities["number"][1];
      }
    }
    return {"intent": intent, "number": number, "secondNumber": secondNumber};
  }

  Future<String> _performMakeANote() async {
    return AppConstants.what_is_your_note[settingsService.getTTSLanguage()]!
        .toString();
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

  Future<String> _performJump(int? slotValue) async {
    experimentController.saveableQueryExecuted(true);
    var old = experimentController.selectedStep;
    int len = experimentController.protocolModel.descriptions.length;
    if (slotValue == null) {
      debugPrint("SLOT VALUE WAS NULL");
      return AppConstants.invalid_step_number[settingsService.getTTSLanguage()]!
          .toString();
    } else {
      if (slotValue > len || slotValue - 1 < 0) {
        return AppConstants.invalid_step_number[experimentController
                .settingsService.currentSettings.ttsLanguage]!
            .toString();
      } else if (experimentController.selectedStep < 0) {
        return AppConstants.you_did_not_start_the_protocol[experimentController
                .settingsService.currentSettings.ttsLanguage]!
            .toString();
      }
      experimentController.selectedStep = slotValue - 1;
      userStatsService.addProtocolStepCount();
      io.Platform.isIOS
          ? timelineService.stepComplete(
              old + 1, experimentController.selectedStep + 1)
          : timelineService.stepComplete(
              old, experimentController.selectedStep);
      if (experimentController.isMultiView == true) {
        experimentController.scrollToStep();
      }
      experimentController.update();
      return experimentController
          .protocolModel.descriptions[experimentController.selectedStep];
    }
  }

  /*======= NAVIGATE TO NEXT STEP IN PROTOCOL iOS ONLY =============*/
  Future<String> _performNextStep() async {
    if (experimentController.selectedStep < 0) {
      return AppConstants
          .you_did_not_start_the_protocol[settingsService.getTTSLanguage()]!
          .toString();
    }
    experimentController.saveableQueryExecuted(true);
    experimentController.selectedStep++;
    experimentController.userStatsService.addProtocolStepCount();
    experimentController.update();
    if (experimentController.selectedStep >=
        experimentController.protocolModel.descriptions.length) {
      experimentController.selectedStep =
          experimentController.protocolModel.descriptions.length - 1;
      return AppConstants
          .there_are_no_steps_after[settingsService.getTTSLanguage()]!
          .toString();
    } else {
      io.Platform.isIOS
          ? timelineService.stepComplete(
              (experimentController.selectedStep + 1) - 1,
              experimentController.selectedStep + 1)
          : timelineService.stepComplete(experimentController.selectedStep - 1,
              experimentController.selectedStep);
      if (experimentController.isMultiView == true) {
        experimentController.scrollToStep();
      }
      experimentController.update();
      return experimentController
          .protocolModel.descriptions[experimentController.selectedStep];
    }
  }

  /*======= NAVIGATE TO PREVIOUS STEP IN PROTOCOL iOS ONLY =============*/
  Future<String> _performPreviousStep() async {
    if (experimentController.selectedStep < 0) {
      return AppConstants
          .you_did_not_start_the_protocol[settingsService.getTTSLanguage()]!
          .toString();
    }
    experimentController.saveableQueryExecuted(true);
    var returnVal = "";
    if (experimentController.selectedStep == 0) {
      returnVal = AppConstants
          .there_are_no_steps_before[settingsService.getTTSLanguage()]!
          .toString();
    } else {
      experimentController.selectedStep--;
      userStatsService.addProtocolStepCount();
      io.Platform.isIOS
          ? timelineService.stepComplete(
              (experimentController.selectedStep + 1) + 1,
              experimentController.selectedStep + 1)
          : timelineService.stepComplete(experimentController.selectedStep + 1,
              experimentController.selectedStep);
      if (experimentController.isMultiView == true) {
        experimentController.scrollToStep();
      }
      experimentController.update();
      returnVal = experimentController
          .protocolModel.descriptions[experimentController.selectedStep];
    }
    return returnVal;
  }

  /*======= REPEAT STEP IN PROTOCOL =============*/
  Future<String> _performRepeatStep() async {
    if (experimentController.selectedStep < 0) {
      return AppConstants
          .you_did_not_start_the_protocol[settingsService.getTTSLanguage()]!
          .toString();
    }
    return experimentController
        .protocolModel.descriptions[experimentController.selectedStep];
  }

  /*======= HELP COMMAND =============*/
  Future<String> _performHelp() async {
    return "I can help you in a lot of ways.. First you have to start your experiment by saying Start Protocol.. Navigate your protocol with the commands Next Previous and Repeat.. You can also jump to a step by saying Jump to.. followed by the step you want to navigate to.. Make notes by saying Make a note... or Make a note on a certain step by saying make a step note..   You can always check the help section, which is on the top right of this screen. I hope you have a wonderful experiment!";
  }

  Future<String> _performMakeAStepNote() async {
    if (experimentController.selectedStep < 0) {
      return AppConstants
          .you_cant_make_a_step_note[settingsService.getTTSLanguage()]
          .toString();
    }
    experimentController.wasStepNote = true;
    return AppConstants
        .what_is_your_step_note[settingsService.getTTSLanguage()]!
        .toString();
  }

  void speakTTS(String s) async {
    try {
      methodChannel.invokeMethod("TTS", s);
    } on PlatformException catch (e) {
      debugPrint("[Protocol Service][Speak TTS] ERROR INVOKING TTS CHANNEL: " +
          e.message.toString());
    }
  }

  @override
  void onReady() {
    debugPrint("Protocol Service Spooling..");
    methodChannel.setMethodCallHandler(methodCallHandler);
    super.onReady();
  }
}
