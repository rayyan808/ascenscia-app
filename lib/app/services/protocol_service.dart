import 'dart:convert';

import 'package:ascenscia/app/app_config.dart';
import 'package:ascenscia/app/app_constants.dart';
import 'package:ascenscia/app/config/protocol_config.dart';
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
  ProtocolModeConfig protocolModeConfig = ProtocolModeConfig();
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
      case "predictLUIS":
        debugPrint("predict luis on flutter");
        var query = methodCall.arguments as String;
        if (settingsService.getDataPrivacy()) {
          sendPromptToOpenAI(query);
        } else {
          predictLUIS(query);
        }
        break;
      //Android only for some reason
      case "intentFilter":
        debugPrint("INTENT TRIGGER");
        experimentController.lastIntent = methodCall.arguments['lastIntent'];
        experimentController.intentFilter =
            methodCall.arguments['intentFilter'];
        break;
      case "labOperatorSendNotes":
        debugPrint('sendingnotes');
        experimentController.sendToEln();
        break;

      ///SELECTED STEP IS UNUSED, REMOVE AFTER REFACTOR
      case "selectedStep":
        experimentController.selectedStep = methodCall.arguments;
        if (io.Platform.isAndroid)
          experimentController.androidState.selectedStep =
              experimentController.selectedStep;
        experimentController.saveableQueryExecuted(true);
        userStatsService.incrementProtocolStepsTaken();
        experimentController.update();
        break;
    }
  }

  void predictLUIS(String query) async {
    String appID = settingsService.getLuisAppID();
    var number = -1;
    var secondNumber = -1;
    var customEntity = "empty";
    var onPremiseMode = settingsService.getOnPremiseMode();
    try {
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
        if (entities["YesNo"] != null) {
          customEntity = entities["YesNo"][0];
        } else {
          if (entities["number"].length == 1) {
            number = entities == null || entities.isEmpty
                ? {}
                : entities["number"][0];
          }
          if (entities["number"].length == 2) {
            number = entities == null || entities.isEmpty
                ? {}
                : entities["number"][0];
            secondNumber = entities == null || entities.isEmpty
                ? {}
                : entities["number"][1];
          }
        }
      }
      handleIntentResponse(intent, number, secondNumber, customEntity);
    } catch (e) {
      print(
          "There was an error while obtaining a prediction from LUIS ${e.toString()}. Forcing intent: None");
      handleIntentResponse("None", null, null, null);
    }
  }

  Future<void> sendPromptToOpenAI(String text) async {
    var number = -1;
    var secondNumber = -1;
    var customEntity = "empty";
    // Request headers
    final headers = {
      'Content-Type': 'application/json',
      "api-key": "${EnvironmentVariables.azureOpenAIKey}",
    };

    // Improved prompt
    var prompt = {
      "messages": [
        {
          "role": "system",
          "content": [
            {
              "type": "text",
              "text": '''
          You are a command classifier. I will give you a phrase, and you should return the corresponding command and any recognized entities.
          
          Commands and Example Phrases:

          "makeANote": "make a note"
          "makeAStepNote": "make a step note"
          "next": "next step"
          "previous": "previous step"
          "repeat": "repeat step"
          "startProtocol": "start protocol", "begin protocol"
          "timerUpdate": "how much time left"
          "sampleSearch": "find sample 1", "where is sample 5"
          "setTimer": "set a timer for 2 minutes", "start a timer for 5 minutes"
          "setTimerSeconds": "set a timer for 20 seconds"
          "stopTimer": "stop timer 1", "cancel timer 3"
          "jump": "jump to step 4", "jump to 10"
          "confirmYesNo": "yes", "no"
          "switchProtocol": "switch to protocol 3"

          Response Format:
          {
            "command": "[COMMAND OR NONE]",
            "number": "[FIRST NUMBER OR NONE]",
            "secondNumber": "[SECOND NUMBER OR NONE]",
            "confirm": "[YES/NO OR NONE]"
          }
          If unsure, return "None" as command. Support all languages.
          Respond with the JSON data only, and ensure no extra text, code blocks, or formatting characters are included.
          '''
            }
          ]
        },
        {
          "role": "user",
          "content": [
            {"type": "text", "text": "$text"}
          ]
        }
      ],
      "temperature": 0.7,
      "top_p": 0.95,
      "max_tokens": 50
    };

    try {
      final response = await networkService.post(
        AIConfig.endpoint,
        headers: headers,
        body: prompt,
      );

      if (response.statusCode == 200) {
        final command = response.data['choices'][0]['message']['content'];
        var jsonCommand = json.decode(command);

        // get extra params if not none
        if (jsonCommand['number'].toString().toLowerCase() != "none") {
          number = int.parse(jsonCommand['number']);
        }
        if (jsonCommand['secondNumber'].toString().toLowerCase() != "none") {
          secondNumber = int.parse(jsonCommand['secondNumber']);
        }
        if (jsonCommand['confirm'].toString().toLowerCase() != "none") {
          customEntity = jsonCommand['confirm'];
        }

        handleIntentResponse(
            jsonCommand['command'], number, secondNumber, customEntity);
      } else {
        print(
            'Failed to classify command. Status code: ${response.statusCode}');
        handleIntentResponse("None", number, secondNumber, "No");
      }
    } catch (e) {
      print('Error sending request: $e');
      handleIntentResponse("None", number, secondNumber, "No");
    }
  }

  void handleIntentResponse(String intent, int? number, int? secondNumber,
      dynamic? customEntity) async {
    String currentLanguage = settingsService.getVoiceInputLanguage();
    if (experimentController.intentFilter != "") {
      if (experimentController.intentFilter != intent) {
        methodChannel.invokeMethod("None");
        experimentController.intentFilter = "";
        return;
      } else {
        if (intent == "confirmYesNo") {
          debugPrint("confirm yes no intent filter");
          _perfomConfirmYesNo(customEntity.toString().toLowerCase());
          experimentController.intentFilter = "";
          return;
        }
      }
    } else {
      print("No intent filter on, parsing intents for $intent");
      switch (intent) {
        case "startProtocol":
          await _performProtocolCommand();
          break;
        case "switchProtocol":
          if (number != null) {
            if (number != -1) {
              _performSwitchProtocol(number);
            } else {
              speakTTS(
                  protocolModeConfig.INVALID_SAMPLE_NUMBER[currentLanguage]!);
            }
          } else {
            speakTTS(
                protocolModeConfig.INVALID_SAMPLE_NUMBER[currentLanguage]!);
          }
          break;
        case "help":
          speakTTS("I can help you in a lot of ways.. First you have to start your experiment by saying Start Protocol" +
              "Navigate your protocol with the commands Next Previous and Repeat..." +
              "You can also jump to a step by saying Jump to.. followed by the step you want to navigate to" +
              " Make notes by saying Make a note... or Make a note on a certain step by saying" +
              "Make a step note.. You can always check the help section, which is on the top right of this screen." +
              "I hope you have a wonderful experiment!");
          break;
        case "weiter":
          speakTTS("Wir gehen jetzt weiter in das protokoll");
          experimentController.performLabOperatorCommand("print");
          break;
        case "uberspringen":
          speakTTS("OK, ich überspringe diese sub-step");
          experimentController.performLabOperatorCommand("next");
          break;
        case "bestatigen":
          speakTTS("Bestätigen");
          experimentController.performLabOperatorCommand("print");
          break;
        case "pause":
          speakTTS("Ich pausiere diese workflow");
          experimentController.setWorkflowStatus(false);
          break;
        case "start":
          speakTTS("Ich starte diese workflow");
          experimentController.setWorkflowStatus(true);
          break;
        case "done":
          speakTTS("performing done command for this substep");
          experimentController.performLabOperatorCommand("done");
          break;
        case "eln":
          speakTTS("sending to notebook");
          experimentController.performLabOperatorCommand("eln");
          break;
        case "print":
          speakTTS("performing print command for this substep");
          experimentController.performLabOperatorCommand("print");
          break;
        case "update":
          speakTTS("syncing with laboperator");
          experimentController.performLabOperatorCommand("print");
          break;
        case "next":
          await _performNextStep();
          break;
        case "previous":
          await _performPreviousStep();
          break;
        case "repeat":
          await _performRepeatStep();
          break;
        case "jump":
          await _performJump(number);
          break;
        case "sampleSearch":
          speakTTS(await _performSampleSearch(number!));
        case "makeANote":
          speakTTS(await _performMakeANote());
          break;
        case "makeAStepNote":
          speakTTS(await _performMakeAStepNote());
          break;
        case "setTimer":
          methodChannel.invokeMethod(
              "setTimer", {"number": number, "secondNumber": secondNumber});
          break;
        case "setTimerSeconds":
          methodChannel.invokeMethod("setTimerSeconds", {"number": number});
          break;
        case "timerUpdate":
          methodChannel.invokeMethod("timerUpdate");
          break;
        case "stopTimer":
          methodChannel.invokeMethod("stopTimer", {"number": number});
          break;
        case "None":
          methodChannel.invokeMethod("None");
          break;
        default:
          methodChannel.invokeMethod("None");
          break;
      }
    }
  }

  Future<String> _performMakeANote() async {
    return AppConstants.what_is_your_note[settingsService.getTTSLanguage()]!
        .toString();
  }

  void _performSwitchProtocol(int index) async {
    index = index - 1; // FOR ZERO INDEXING
    if (experimentController.protocolNamesList.length <= 1) {
      speakTTS(AppConstants
          .there_are_no_other_protocols[settingsService.getTTSLanguage()]!
          .toString());
      return;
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

  void _perfomConfirmYesNo(String customEntity) {
    if (customEntity == "yes") {
      if (experimentController.lastIntent == "openTable") {
        experimentController.openTable(
            experimentController.protocolModel
                .descriptions[experimentController.selectedStep].tableData,
            true);
      }
      if (experimentController.lastIntent == "conferenceTableStep") {
        speakTTS("Allright, I have made a table with the calculation results.");
      }
      if(experimentController.lastIntent == "conferenceTimerStep"){
        methodChannel.invokeMethod(
                "setTimer", {"number": 30, "secondNumber": -1});
      }
    } else {
      speakTTS("Allright, staying here");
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
    String currentTTSLanguage = settingsService.getTTSLanguage();
    if (experimentController.samples.length == 0) {
      return AppConstants.invalid_sample_number[currentTTSLanguage]!.toString();
    }
    if (index > 0 && index <= experimentController.samples.length) {
      index = index - 1;
      timelineService.sampleSearched(index);
      String nameString =
          AppConstants.your_sample_with_name[currentTTSLanguage]!.toString() +
              experimentController.samples[index].name +
              AppConstants.is_located_at[currentTTSLanguage]!.toString();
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
      return AppConstants.invalid_sample_number[currentTTSLanguage]!.toString();
    }
  }

  // This is for the startProtocol intent (so basically starting the experiment)
  _performProtocolCommand() async {
    experimentController.saveableQueryExecuted(true);
    experimentController.selectedStep = 0;
    if (experimentController.protocolModel.descriptions.isNotEmpty) {
      timelineService.protocolStarted();
      var speakText = experimentController.protocolModel
          .descriptions[experimentController.selectedStep].textContent;
      if (experimentController.protocolModel
          .descriptions[experimentController.selectedStep].tableData.name
          .contains("Protocol step table")) {
        speakText +=
            ("... This step contains a table, do you want to open it in table mode?");
      }
      speakSSML(speakText);
    } else {
      notificationService
          .notifyClient("This experiment doesn't have a protocol.");
    }
  }

  _performJump(int? slotValue) async {
    String currentTTSLanguage = settingsService.getTTSLanguage();
    experimentController.saveableQueryExecuted(true);
    var old = experimentController.selectedStep;
    int len = experimentController.protocolModel.descriptions.length;
    if (slotValue == null) {
      debugPrint("SLOT VALUE WAS NULL");
      speakTTS(
          AppConstants.invalid_step_number[currentTTSLanguage]!.toString());
    } else {
      if (slotValue > len || slotValue - 1 < 0) {
        speakTTS(
            AppConstants.invalid_step_number[currentTTSLanguage]!.toString());
      } else if (experimentController.selectedStep < 0) {
        speakTTS(AppConstants
            .you_did_not_start_the_protocol[currentTTSLanguage]!
            .toString());
      }
      experimentController.selectedStep = slotValue - 1;
      userStatsService.incrementProtocolStepsTaken();
      timelineService.stepComplete(
          old + 1, experimentController.selectedStep + 1);
      if (experimentController.isMultiView == true) {
        experimentController.scrollToStep();
      }
      experimentController.update();
      var speakText = experimentController.protocolModel
          .descriptions[experimentController.selectedStep].textContent;
      if (experimentController.protocolModel
          .descriptions[experimentController.selectedStep].tableData.name
          .contains("Protocol step table")) {
        speakText +=
            ("... This step contains a table, do you want to open it in table mode?");
      }
      speakSSML(speakText);
    }
  }

  /*======= NAVIGATE TO NEXT STEP IN PROTOCOL iOS ONLY =============*/
  _performNextStep() async {
    String currentTTSLanguage = settingsService.getTTSLanguage();
    if (experimentController.selectedStep < 0) {
      debugPrint("Returning you did not start protocol");
      speakTTS(AppConstants.you_did_not_start_the_protocol[currentTTSLanguage]!
          .toString());
    }
    experimentController.saveableQueryExecuted(true);
    experimentController.selectedStep++;
    experimentController.userStatsService.incrementProtocolStepsTaken();
    experimentController.update();
    if (experimentController.selectedStep >=
        experimentController.protocolModel.descriptions.length) {
      experimentController.selectedStep =
          experimentController.protocolModel.descriptions.length - 1;
      speakTTS(AppConstants.there_are_no_steps_after[currentTTSLanguage]!
          .toString());
    } else {
      timelineService.stepComplete(experimentController.selectedStep,
          experimentController.selectedStep + 1);
      if (experimentController.isMultiView == true) {
        experimentController.scrollToStep();
      }
      experimentController.update();

      var speakText = experimentController.protocolModel
          .descriptions[experimentController.selectedStep].textContent;
      if(experimentController.protocolModel
          .descriptions[experimentController.selectedStep].textContent.contains("Perform a 1:2 serial dilution")){
            print("CONTAINED CACLUATE VALUE");
            speakText+= ("... This step contains a calculation, shall i calculate it for you?");
          }
      if(experimentController.protocolModel
          .descriptions[experimentController.selectedStep].textContent.contains("Step 4  Incubate the 96-well plate at")){
            print("Set timer");
            speakText+= ("... Do you want me to set a timer?");
          }
      if (experimentController.protocolModel
          .descriptions[experimentController.selectedStep].tableData.name
          .contains("Protocol step table")) {
        speakText +=
            ("... This step contains a table, do you want to open it in table mode?");
      }
      speakSSML(speakText);
    }
  }

  /*======= NAVIGATE TO PREVIOUS STEP IN PROTOCOL iOS ONLY =============*/
  _performPreviousStep() async {
    String currentTTSLanguage = settingsService.getTTSLanguage();
    if (experimentController.selectedStep < 0) {
      speakTTS(AppConstants.you_did_not_start_the_protocol[currentTTSLanguage]!
          .toString());
    }
    experimentController.saveableQueryExecuted(true);
    var returnVal = "";
    if (experimentController.selectedStep == 0) {
      speakTTS(AppConstants.there_are_no_steps_before[currentTTSLanguage]!
          .toString());
    } else {
      experimentController.selectedStep--;
      userStatsService.incrementProtocolStepsTaken();
      timelineService.stepComplete((experimentController.selectedStep + 1) + 1,
          experimentController.selectedStep + 1);
      if (experimentController.isMultiView == true) {
        experimentController.scrollToStep();
      }
      experimentController.update();
      returnVal = experimentController.protocolModel
          .descriptions[experimentController.selectedStep].textContent;
      if (experimentController.protocolModel
          .descriptions[experimentController.selectedStep].tableData.name
          .contains("Protocol step table")) {
        returnVal +=
            ("... This step contains a table, do you want to open it in table mode?");
      }
    }
    speakSSML(returnVal);
  }

  /*======= REPEAT STEP IN PROTOCOL =============*/
  _performRepeatStep() async {
    String currentTTSLanguage = settingsService.getTTSLanguage();
    if (experimentController.selectedStep < 0) {
      speakTTS(AppConstants.you_did_not_start_the_protocol[currentTTSLanguage]!
          .toString());
    }
    var speakText = experimentController.protocolModel
        .descriptions[experimentController.selectedStep].textContent;
    if (experimentController.protocolModel
        .descriptions[experimentController.selectedStep].tableData.name
        .contains("Protocol step table")) {
      speakText +=
          ("... This step contains a table, do you want to open it in table mode?");
    }
    speakSSML(speakText);
  }

  /*======= HELP COMMAND =============*/
  Future<String> _performHelp() async {
    return "I can help you in a lot of ways.. First you have to start your experiment by saying Start Protocol.. Navigate your protocol with the commands Next Previous and Repeat.. You can also jump to a step by saying Jump to.. followed by the step you want to navigate to.. Make notes by saying Make a note... or Make a note on a certain step by saying make a step note..   You can always check the help section, which is on the top right of this screen. I hope you have a wonderful experiment!";
  }

  Future<String> _performMakeAStepNote() async {
    String currentTTSLanguage = settingsService.getTTSLanguage();
    if (experimentController.selectedStep < 0) {
      return AppConstants.you_cant_make_a_step_note[currentTTSLanguage]
          .toString();
    }
    experimentController.wasStepNote = true;
    return AppConstants.what_is_your_step_note[currentTTSLanguage]!.toString();
  }

  void speakSSML(String s) async {
    try {
      methodChannel.invokeMethod("SSML", s);
    } on PlatformException catch (e) {
      print("[Protocol Service][Speak SSML] ERROR INVOKING SSML CHANNEL: " +
          e.message.toString());
    }
  }

  void speakTTS(String s) async {
    try {
      methodChannel.invokeMethod("TTS", s);
    } on PlatformException catch (e) {
      print("[Protocol Service][Speak TTS] ERROR INVOKING TTS CHANNEL: " +
          e.message.toString());
    }
  }

  @override
  void onReady() {
    print("Protocol Service Spooling..");
    methodChannel.setMethodCallHandler(methodCallHandler);
    super.onReady();
  }

  void latchExperimentController() {
    experimentController = Get.find<ExperimentController>();
    timelineService = Get.find<TimelineService>();
    userStatsService = Get.find<UserStatsService>();
    notesService = Get.find<NotesService>();
  }

  /* Notifies Intent Recognizer to only accept _intent */
  void setIntentFilter(String _intent) {
    methodChannel.invokeMethod("filterIntent", _intent);
  }
}
