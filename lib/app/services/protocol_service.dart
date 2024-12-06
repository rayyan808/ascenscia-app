import 'dart:convert';

import 'package:ascenscia/app/app_config.dart';
import 'package:ascenscia/app/app_constants.dart';
import 'package:ascenscia/app/config/protocol_config.dart';
import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/modules/experiment/controllers/timer_controller.dart';
import 'package:ascenscia/app/modules/experiment/state/experiment_state.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notes_service.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/platform_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/services/timeline_service.dart';
import 'package:ascenscia/app/services/user_stats_service.dart';
import 'package:ascenscia/main.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/utils.dart';
import 'dart:io' as io;

import 'package:sprintf/sprintf.dart';

class ProtocolAPIService {
  SettingsService settingsService = getIt<SettingsService>();
  PlatformService platformService = getIt<PlatformService>();
  NetworkService networkService = getIt<NetworkService>();
  NotificationService notificationService = getIt<NotificationService>();
  ProtocolModeConfig protocolModeConfig = ProtocolModeConfig();
  late NotesService notesService;
  late UserStatsService userStatsService;
  late TimelineService timelineService;
  static const methodChannel = const MethodChannel('ascenscia.api/protocol');
  late ExperimentController experimentController;
  late RestorableExperimentState experimentState;

  late TimerController timerController;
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
        experimentState.value.lastIntent = methodCall.arguments['lastIntent'];
        experimentState.value.intentFilter =
            methodCall.arguments['intentFilter'];
        break;
      case "labOperatorSendNotes":
        debugPrint('sendingnotes');
        experimentController.sendToEln();
        break;

      ///SELECTED STEP IS UNUSED, REMOVE AFTER REFACTOR
      case "selectedStep":
        experimentState.value.selectedStep = methodCall.arguments;
        experimentController.saveableQueryExecuted(true);
        userStatsService.incrementProtocolStepsTaken();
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
        if (entities["ConcentrationUnit"] != null){
            customEntity = entities["ConcentrationUnit"][0][0];
        }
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
    String currentTTSLanguage = settingsService.getTTSLanguage();

    if (experimentState.value.intentFilter != "") {
      if (experimentState.value.intentFilter != intent) {
        methodChannel.invokeMethod("None");
        experimentState.value.intentFilter = "";
        return;
      } else {
        if (intent == "confirmYesNo") {
          debugPrint("confirm yes no intent filter");
          await openTableAndExitProtocolMode(
              customEntity.toString().toLowerCase() == "yes");
          experimentState.value.intentFilter = "";
          return;
        }
        if (intent == "getNumberAndUnit") {
          debugPrint("getNumberAndUnitFilter");
          print(experimentState.value.lastIntent.toString());
          if(experimentState.value.lastIntent.toString() == "makeDillutionStart"){
            if(number == -1 || customEntity == "empty"){
              speakSSML("Oops, i did not get that completely, what is the stock concentration?");
            } else {
               experimentState.value.calculationValues['stock concentration']['number'] = number;
               experimentState.value.calculationValues['stock concentration']['unit'] = customEntity;
               speakSSML("I got the stock solution of $number $customEntity, what is the desired concentration?");
            }
          }
          if(experimentState.value.lastIntent.toString() == "stockConcentration"){
            if(number == -1 || customEntity == "empty"){
              speakSSML("Oops, i did not get that completely, what is the desired concentration?");
            } else {
              experimentState.value.calculationValues['desired concentration']['number'] = number;
              experimentState.value.calculationValues['desired concentration']['unit'] = customEntity;
              speakSSML("I got the desired concentration $number $customEntity, what is the final volume?");
            }
          }
          if(experimentState.value.lastIntent.toString() == "desiredConcentration"){
            if(number == -1 || customEntity == "empty"){
              speakSSML("Oops, i did not get that completely, what is the final volume?");
            } else {
              experimentState.value.calculationValues['final volume']['number'] = number;
              experimentState.value.calculationValues['final volume']['unit'] = customEntity;
              String result = performDilutionCalculation(experimentState.value.calculationValues);
              speakSSML(result);
            }
          }
          experimentState.value.intentFilter = "";
          return;
        }
      }
    } else {
      print("No intent filter on, parsing intents for $intent");
      switch (intent) {
        case "startProtocol":
          await _performStartProtocol();
          break;
        case "switchProtocol":
          if (number != null) {
            if (number != -1) {
              _performSwitchProtocol(number);
            } else {
              speakTTS(protocolModeConfig
                  .INVALID_SAMPLE_NUMBER[currentTTSLanguage]!);
            }
          } else {
            speakTTS(
                protocolModeConfig.INVALID_SAMPLE_NUMBER[currentTTSLanguage]!);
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
          var timerResult;
          var outputString;
          if (secondNumber != null && secondNumber != -1) {
            outputString = " $number minutes and $secondNumber seconds";
            timelineService.timerSet(outputString);
            timerResult = timerController.setTimer(number, secondNumber);
          } else {
            outputString = " $number minutes";
            timelineService.timerSet(outputString);
            timerResult = timerController.setTimer(number, 0);
          }
          timerResult
              ? speakTTS(sprintf(
                  AppConstants.starting_timer[currentTTSLanguage]!,
                  [outputString]))
              : speakTTS(
                  AppConstants.maximum_timers_reached[currentTTSLanguage]!);
          break;
        case "setTimerSeconds":
          var timerResult = timerController.setTimer(null, number!);
          timerResult
              ? speakTTS(sprintf(
                  AppConstants.starting_timer[currentTTSLanguage]!,
                  ["$number seconds"]))
              : speakTTS(
                  AppConstants.maximum_timers_reached[currentTTSLanguage]!);
          break;
        case "timerUpdate":
          speakTTS(timerController.getTimerUpdates(currentTTSLanguage));
          break;
        case "stopTimer":
          var model = timerController.timerState.value.timers
              .firstWhereOrNull((m) => m.index == number);
          if (model != null) {
            speakTTS(sprintf(
                AppConstants.timer_cancelled[currentTTSLanguage]!, [number]));
            timerController.cancelTimer(model);
          } else {
            speakTTS(AppConstants.invalid_timer_number[currentTTSLanguage]!);
          }
          break;
        case "makeDillutionStart":
          speakTTS(await _performMakeDillutionStart());
          break;
        case "getNumberAndUnit":
          
          print(customEntity);
          print(number);
          
          speakTTS(_performGetNumberAndUnit(customEntity, number.toString()));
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
    var protocols = experimentState.value.experimentModel.protocols;
    if (protocols.length <= 1) {
      speakTTS(AppConstants
          .there_are_no_other_protocols[settingsService.getTTSLanguage()]!
          .toString());
      return;
    }
    if (index > -1 && index <= protocols.length) {
      speakTTS("Switching to ${protocols[index]}");
      experimentController.switchProtocols(index);
    } else {
      speakTTS(AppConstants
          .invalid_protocol_number[settingsService.getTTSLanguage()]!
          .toString());
    }
  }

  openTableAndExitProtocolMode(bool value) async {
    if (value) {
      if (experimentState.value.lastIntent == "openTable") {
        experimentController.openProtocolStepTable();
      }
    } else {
      speakTTS("Allright, staying here");
    }
  }

  Future<String> _performSampleSearch(int index) async {
    String currentTTSLanguage = settingsService.getTTSLanguage();
    if (experimentState.value.samples.length == 0) {
      return AppConstants.invalid_sample_number[currentTTSLanguage]!.toString();
    }
    if (index > 0 && index <= experimentState.value.samples.length) {
      index = index - 1;
      timelineService.sampleSearched(index);
      String nameString =
          AppConstants.your_sample_with_name[currentTTSLanguage]!.toString() +
              experimentState.value.samples[index].name +
              AppConstants.is_located_at[currentTTSLanguage]!.toString();
      String locationString =
          experimentState.value.samples[index].location != "Location undefined"
              ? experimentState.value.samples[index].location
              : " ";
      String locationDrawerString =
          experimentState.value.samples[index].locationDrawer !=
                  "Drawer undefined"
              ? experimentState.value.samples[index].locationDrawer
              : " ";
      String locationBoxString =
          experimentState.value.samples[index].locationBox != "Box undefined"
              ? experimentState.value.samples[index].locationBox
              : " ";
      dynamic locationPositionString =
          experimentState.value.samples[index].locationPosition != -1
              ? " position " +
                  experimentState.value.samples[index].locationPosition
                      .toString()
              : "";
      return "$nameString $locationString $locationDrawerString $locationBoxString ${locationPositionString.toString()}";
    } else {
      return AppConstants.invalid_sample_number[currentTTSLanguage]!.toString();
    }
  }

  // This is for the startProtocol intent (so basically starting the experiment)
  _performStartProtocol() async {
    experimentController.saveableQueryExecuted(true);
    experimentState.value.selectedStep = 0;

    if (experimentState.value.protocolModel.descriptions.isNotEmpty) {
      timelineService.protocolStarted();
      var speakText = experimentState.value.protocolModel
          .descriptions[experimentState.value.selectedStep].textContent;
      var hasTable = checkForProtocolStepTable();
      if (hasTable) {
        speakText +=
            ("... This step contains a table, do you want to open it in table mode?");
      }
      speakSSML(speakText);
    } else {
      // REFACTOR TO CONTROLLER
      print("Something wrong");
      // notificationService
      //     .notifyClient("This experiment doesn't have a protocol.");
    }
  }

  _performJump(int? slotValue) async {
    String currentTTSLanguage = settingsService.getTTSLanguage();
    experimentController.saveableQueryExecuted(true);
    var old = experimentState.value.selectedStep;
    int len = experimentState.value.protocolModel.descriptions.length;
    if (slotValue == null) {
      debugPrint("SLOT VALUE WAS NULL");
      speakTTS(
          AppConstants.invalid_step_number[currentTTSLanguage]!.toString());
    } else {
      if (slotValue > len || slotValue - 1 < 0) {
        speakTTS(
            AppConstants.invalid_step_number[currentTTSLanguage]!.toString());
      } else if (experimentState.value.selectedStep < 0) {
        speakTTS(AppConstants
            .you_did_not_start_the_protocol[currentTTSLanguage]!
            .toString());
      }
      experimentState.value.selectedStep = slotValue - 1;
      userStatsService.incrementProtocolStepsTaken();
      timelineService.stepComplete(
          old + 1, experimentState.value.selectedStep + 1);
      if (experimentState.value.isMultiView == true) {
        experimentController.scrollToStep();
      }

      var speakText = experimentState.value.protocolModel
          .descriptions[experimentState.value.selectedStep].textContent;
      var hasTable = checkForProtocolStepTable();
      if (hasTable) {
        speakText +=
            ("... This step contains a table, do you want to open it in table mode?");
      }
      speakSSML(speakText);
    }
  }

  /*======= NAVIGATE TO NEXT STEP IN PROTOCOL iOS ONLY =============*/
  _performNextStep() async {
    String currentTTSLanguage = settingsService.getTTSLanguage();
    if (experimentState.value.selectedStep < 0) {
      debugPrint("Returning you did not start protocol");
      speakTTS(AppConstants.you_did_not_start_the_protocol[currentTTSLanguage]!
          .toString());
    }
    experimentController.saveableQueryExecuted(true);
    experimentState.value.selectedStep++;
    experimentController.userStatsService.incrementProtocolStepsTaken();

    if (experimentState.value.selectedStep >=
        experimentState.value.protocolModel.descriptions.length) {
      experimentState.value.selectedStep =
          experimentState.value.protocolModel.descriptions.length - 1;
      speakTTS(AppConstants.there_are_no_steps_after[currentTTSLanguage]!
          .toString());
    } else {
      timelineService.stepComplete(experimentState.value.selectedStep,
          experimentState.value.selectedStep + 1);
      if (experimentState.value.isMultiView == true) {
        experimentController.scrollToStep();
      }

      var speakText = experimentState.value.protocolModel
          .descriptions[experimentState.value.selectedStep].textContent;
      var hasTable = checkForProtocolStepTable();
      if (hasTable) {
        speakText +=
            ("... This step contains a table, do you want to open it in table mode?");
      }
      speakSSML(speakText);
    }
  }

  /*======= NAVIGATE TO PREVIOUS STEP IN PROTOCOL iOS ONLY =============*/
  _performPreviousStep() async {
    String currentTTSLanguage = settingsService.getTTSLanguage();
    if (experimentState.value.selectedStep < 0) {
      speakTTS(AppConstants.you_did_not_start_the_protocol[currentTTSLanguage]!
          .toString());
      return;
    }
    experimentController.saveableQueryExecuted(true);
    var speakText = "";
    if (experimentState.value.selectedStep == 0) {
      speakTTS(AppConstants.there_are_no_steps_before[currentTTSLanguage]!
          .toString());
      return;
    } else {
      experimentState.value.selectedStep--;
      userStatsService.incrementProtocolStepsTaken();
      timelineService.stepComplete((experimentState.value.selectedStep + 1) + 1,
          experimentState.value.selectedStep + 1);
      if (experimentState.value.isMultiView == true) {
        experimentController.scrollToStep();
      }

      speakText = experimentState.value.protocolModel
          .descriptions[experimentState.value.selectedStep].textContent;
      var hasTable = checkForProtocolStepTable();
      if (hasTable) {
        speakText +=
            ("... This step contains a table, do you want to open it in table mode?");
      }
    }
    speakSSML(speakText);
  }

  /*======= REPEAT STEP IN PROTOCOL =============*/
  _performRepeatStep() async {
    String currentTTSLanguage = settingsService.getTTSLanguage();
    if (experimentState.value.selectedStep < 0) {
      speakTTS(AppConstants.you_did_not_start_the_protocol[currentTTSLanguage]!
          .toString());
    }
    var speakText = experimentState.value.protocolModel
        .descriptions[experimentState.value.selectedStep].textContent;
    var hasTable = checkForProtocolStepTable();
    if (hasTable) {
      speakText +=
          ("... This step contains a table, do you want to open it in table mode?");
    }
    speakSSML(speakText);
  }

  /*======= HELP COMMAND =============*/
  Future<String> _performHelp() async {
    return "I can help you in a lot of ways.. First you have to start your experiment by saying Start Protocol.. Navigate your protocol with the commands Next Previous and Repeat.. You can also jump to a step by saying Jump to.. followed by the step you want to navigate to.. Make notes by saying Make a note... or Make a note on a certain step by saying make a step note..   You can always check the help section, which is on the top right of this screen. I hope you have a wonderful experiment!";
  }

    /*======= HELP COMMAND =============*/
  Future<String> _performMakeDillutionStart() async {
    return "What is the stock concentration?";
  }

   /*======= HELP COMMAND =============*/
  String _performGetNumberAndUnit(dynamic customEntity, String number) {
    return "Ahmed is a little biatch, also i heard $number $customEntity";
  }


  // Function to perform the dilution calculation
String performDilutionCalculation(Map<String, dynamic> calculationValues) {
  print("got in here");
  // Extract values from the Map
  double stockConcentrationValue = calculationValues["stock concentration"]["number"].toDouble();
  String stockConcentrationUnit = calculationValues["stock concentration"]["unit"];

  double desiredConcentrationValue = calculationValues["desired concentration"]["number"].toDouble();
  String desiredConcentrationUnit = calculationValues["desired concentration"]["unit"];

  double finalVolumeValue = calculationValues["final volume"]["number"].toDouble();
  String finalVolumeUnit = calculationValues["final volume"]["unit"];

  // Convert concentrations to a base unit (e.g., micrograms per milliliter, µg/mL)
  double stockConcentrationInUgPerMl = convertConcentrationToUgPerMl(stockConcentrationValue, stockConcentrationUnit);
  double desiredConcentrationInUgPerMl = convertConcentrationToUgPerMl(desiredConcentrationValue, desiredConcentrationUnit);

  // Convert final volume to milliliters (mL)
  double finalVolumeInMl = convertVolumeToMl(finalVolumeValue, finalVolumeUnit);

  // Perform the dilution calculation: V1 = (C2 * V2) / C1
  double volumeOfStockSolutionInMl = (desiredConcentrationInUgPerMl * finalVolumeInMl) / stockConcentrationInUgPerMl;

  // Calculate the volume of diluent needed
  double volumeOfDiluentInMl = finalVolumeInMl - volumeOfStockSolutionInMl;

  // Build the response string
  String response =
      "You need to use ${volumeOfStockSolutionInMl.toStringAsFixed(2)} mL of the stock solution and add ${volumeOfDiluentInMl.toStringAsFixed(2)} mL of diluent to reach a final volume of ${finalVolumeInMl.toStringAsFixed(2)} mL at the desired concentration.";

  return response;
}

// Function to convert concentration units to micrograms per milliliter (µg/mL)
double convertConcentrationToUgPerMl(double value, String unit) {
  unit = unit.toLowerCase();

  if (unit.contains("mg/ml") || unit.contains("milligrams per milliliter") || unit.contains("mg per ml")) {
    return value * 1000; // Convert mg/mL to µg/mL
  } else if (unit.contains("µg/ml") || unit.contains("ug/ml") || unit.contains("micrograms per milliliter") || unit.contains("mcg/ml")) {
    return value; // Already in µg/mL
  } else if (unit.contains("ng/ml") || unit.contains("nanograms per milliliter") || unit.contains("ng per ml")) {
    return value / 1000; // Convert ng/mL to µg/mL
  } else if (unit.contains("g/l") || unit.contains("grams per liter") || unit.contains("g per l")) {
    return value * 1000; // Convert g/L to µg/mL
  } else {
    throw Exception("Unsupported concentration unit: $unit");
  }
}

// Function to convert volume units to milliliters (mL)
double convertVolumeToMl(double value, String unit) {
  unit = unit.toLowerCase();

  if (unit.contains("liter") && !unit.contains("milliliter")) {
    return value * 1000; // Convert liters to mL
  } else if (unit.contains("ml") || unit.contains("milliliters") || unit.contains("millilitres")) {
    return value; // Already in mL
  } else if (unit.contains("µl") || unit.contains("ul") || unit.contains("microliters") || unit.contains("microlitres")) {
    return value / 1000; // Convert µL to mL
  } else {
    throw Exception("Unsupported volume unit: $unit");
  }
}

  Future<String> _performMakeAStepNote() async {
    String currentTTSLanguage = settingsService.getTTSLanguage();
    if (experimentState.value.selectedStep < 0 ||
        !experimentState.value.protocolModel.hasCorrectProtocolStructure) {
      return AppConstants.you_cant_make_a_step_note[currentTTSLanguage]
          .toString();
    }
    experimentState.value.wasStepNote = true;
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

  ProtocolAPIService() {
    print("Protocol Service Spooling..");
    methodChannel.setMethodCallHandler(methodCallHandler);
  }

  void latchExperimentController(ExperimentController experimentController) {
    this.experimentController = experimentController;
    this.experimentState = experimentController.experimentState;
    timelineService = getIt<TimelineService>();
    userStatsService = getIt<UserStatsService>();
    notesService = getIt<NotesService>();
  }

  void latchTimerController(TimerController _timerController) {
    this.timerController = _timerController;
  }

  bool checkForProtocolStepTable() {
    if (experimentState.value.protocolModel
            .descriptions[experimentState.value.selectedStep].tableData !=
        null) {
      if (experimentState.value.protocolModel
          .descriptions[experimentState.value.selectedStep].tableData!.name
          .contains("Protocol Step Table")) {
        return true;
      }
    }
    return false;
  }

  /* Notifies Intent Recognizer to only accept _intent */
  void setIntentFilter(String _intent) {
    methodChannel.invokeMethod("filterIntent", _intent);
  }
}
