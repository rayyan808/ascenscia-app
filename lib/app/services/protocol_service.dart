import 'dart:convert';

import 'package:ascenscia/app/app_config.dart';
import 'package:ascenscia/app/app_constants.dart';
import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/config/protocol_config.dart';
import 'package:ascenscia/app/data/models/note_model.dart';
import 'package:ascenscia/app/data/models/protocol_model.dart';
import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/modules/experiment/controllers/timer_controller.dart';
import 'package:ascenscia/app/modules/experiment/state/experiment_state.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notes_service.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/platform_service.dart';
import 'package:ascenscia/app/services/cycle_tracker_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/app/services/timeline_service.dart';
import 'package:ascenscia/app/services/user_stats_service.dart';
import 'package:ascenscia/app/utilities/regex_parsers.dart';
import 'package:ascenscia/main.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/utils.dart';
import 'dart:io' as io;

import 'package:sprintf/sprintf.dart';

class ProtocolAPIService {
  SettingsService settingsService = getIt<SettingsService>();
  PlatformService platformService = getIt<PlatformService>();
  CycleTrackerService cycleTrackerService = getIt<CycleTrackerService>();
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
        var query = methodCall.arguments as String;
        if (settingsService.getAIMode()) {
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
      case "changeValue":
        debugPrint("CHANGE VALUE RETURNED TO FLUTTER");
        speakTTS(await changeValueFromInput(methodCall.arguments));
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
    var calculationAnswer = "empty";
    var onPremiseMode = settingsService.getOnPremiseMode();
    try {
      var url = sprintf(
          onPremiseMode
              ? AzureConfig.onPremiseLUISEndpoint
              : AzureConfig.cloudLUISEndpoint,
          [appID, query]);
      var res = await networkService.get(url, headers: {
        "Accept": "application/json",
        "Content-Type": 'application/json'
      });
      var objEncoded = json.encode(res.data);
      var obj2 = json.decode(objEncoded);
      var intent = obj2!['prediction']['topIntent'];
      var entities = obj2!['prediction']['entities'];

      if (entities != null && entities.toString() != "{}") {
        if (entities["YesNoLater"] != null) {
          customEntity = entities["YesNoLater"][0][0];
        } else {
          if (intent != "changeValue") {
            // ignore change value for numbers to avoid parsing floats
            if (entities["number"] != null) {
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
        }
        if (entities["TimerName"] != null) {
          customEntity = cleanTimerString(entities["TimerName"][0]);
        }
        if (entities["changeValueEntity"] != null) {
          customEntity = entities["changeValueEntity"][0];
        }
      }
      handleIntentResponse(
          intent, number, secondNumber, customEntity, calculationAnswer);
    } catch (e) {
      print(
          "There was an error while obtaining a prediction from LUIS ${e.toString()}. Forcing intent: None");
      handleIntentResponse("None", null, null, null, null);
    }
  }

  Future<void> sendPromptToOpenAI(String text) async {
    var number = -1;
    var secondNumber = -1;
    var customEntity = "empty";
    var calculationAnswer = "empty";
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
          "startStepTimer": "start step timer", "start timer for this step"
          "setTimer": "set a timer for 2 minutes", "start a timer for 5 minutes"
          "setTimerSeconds": "set a timer for 20 seconds"
          "setTimerSecondsWithName": "set a timer for 20 seconds named {TimerName}", "set a timer for 20 seconds called {TimerName}"
          "setTimerWithName": "set a timer for 20 minutes called {TimerName}", "set a timer for 20 minutes and 20 seconds named {TimerName}"
          "setTimerHoursWithName": "set a timer for 2 hours called {TimerName}", "set a timer for 1 hour and 20 minutes named {TimerName}"
          "setTimerHours": "set a timer for 2 hours", "set a timer for 1 hour and 20 minutes"
          "stopTimer": "stop timer 1", "cancel timer 3"
          "cancelTimerByName": "cancel timer {TimerName}". If the user says "cancel timer for step 1" also use this one and not stopTimer  
          "jump": "jump to step 4", "jump to 10"
          "confirmYesNo": "yes", "no", "later"
          "switchProtocol": "switch to protocol 3"
          "changeValue": "change the value", "change the value to {changeValueEntity}
          "syncProtocol" : "sync protocol", "sink protocol", "sync with eln"
          "protocolStepQuery":  Questions about a protocol step, such as: "How many milliliters?", "How many microgram?", "How long should i wait?". If your recognize this command put the question customEntity as {stepQuery}.
          "scientificCalculation": Requests for scientific calculations, such as "calculate the molarity of 5 grams of NaCl in 500 milliliters", "convert 5 milliliters to microliters", "prepare 200 milliliters of 1X solution from 5X stock". Calculate it, be clear with your answer. Only return the used formula and result, no extra text or explanation. Put the formula plus the result in the {customEntity} field, and put only the result in {calculationAnswer}. Do not fill anything in the {number} or {secondNubmer}! 
          "addCycle": "add a cycle", "add a cycle to the protocol", "complete a cycle"
          "openCycleTracker": "open the cycle tracker", "open the cycle tracker", "start a cycle tracker"
          "closeCycleTracker": "close the cycle tracker", "close the cycle tracker", "stop the cycle tracker"

          Response Format:
          {
            "command": "[COMMAND OR NONE]",
            "number": "[FIRST NUMBER OR NONE]",
            "secondNumber": "[SECOND NUMBER OR NONE]",
            "customEntity": "[YES/NO/LATER, TIMERNAME, CHANGEVALUEENTITY, STEPQUERY, CALCULATIONANSWER OR EMPTY]"
            "calculationAnswer": "[CALCULATIONANSWER OR NONE]"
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
      "max_tokens": 250
    };

    try {
      final response = await networkService.post(
        AIConfig.endpoint,
        headers: headers,
        body: prompt,
      );
      print("Raw API Response: ${response.data}");

      if (response.statusCode == 200) {
        final command = response.data['choices'][0]['message']['content'];
        var jsonCommand = json.decode(command);

        // get extra params if not none
        if (jsonCommand['number'].toString().toLowerCase() != "none") {
          if (jsonCommand['command'] != "scientificCalculation") {
            number = int.parse(jsonCommand['number']);
          }
        }
        if (jsonCommand['secondNumber'].toString().toLowerCase() != "none") {
          if (jsonCommand['command'] != "scientificCalculation") {
            secondNumber = int.parse(jsonCommand['secondNumber']);
          }
        }
        if (jsonCommand['customEntity'].toString().toLowerCase() != "none") {
          customEntity = jsonCommand['customEntity'];
        }
        if (jsonCommand['calculationAnswer'].toString().toLowerCase() !=
            "none") {
          calculationAnswer = jsonCommand['calculationAnswer'];
        }

        handleIntentResponse(jsonCommand['command'], number, secondNumber,
            customEntity, calculationAnswer);
      } else {
        print(
            'Failed to classify command. Status code: ${response.statusCode}');
        handleIntentResponse("None", number, secondNumber, "None", "None");
      }
    } catch (e) {
      print('Error sending request: $e');
      handleIntentResponse("None", number, secondNumber, "None", "None");
    }
  }

  Future<String> sendProtocolStepQuestionToOpenAI(
      String text, String step) async {
    String currentTTSLanguage = settingsService.getTTSLanguage();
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
            The user will send a protocolstep and a question. Your job is to return the quantities and the entities they belong to. Keep your answers short. If you find multiple return them all. If unsure return "I can't find what you are asking for".
          '''
            }
          ]
        },
        {
          "role": "user",
          "content": [
            {"type": "text", "text": "Protocolstep: $step, question: $text"}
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
        final answer = response.data['choices'][0]['message']['content'];
        return answer;
      } else {
        print('Failed to get answer. Status code: ${response.statusCode}');
        return AppConstants.sorry_i_didnt_get_that[currentTTSLanguage]!;
      }
    } catch (e) {
      print('Error sending request: $e');
      return AppConstants.sorry_i_didnt_get_that[currentTTSLanguage]!;
    }
  }

  void handleIntentResponse(String intent, int? number, int? secondNumber,
      dynamic? customEntity, dynamic? calculationAnswer) async {
    String currentTTSLanguage = settingsService.getTTSLanguage();

    if (experimentState.value.intentFilter != "") {
      if (experimentState.value.intentFilter != intent) {
        methodChannel.invokeMethod("None");
        experimentState.value.intentFilter = "";
        return;
      } else {
        debugPrint("confirm yes no intent filter");
        if (intent == "confirmYesNo") {
          if (experimentState.value.lastIntent == "openCycleTracker") {
            if (customEntity.toString().toLowerCase() == "yes") {
              speakTTS("Opening cycle tracker");
              experimentController.openCycleTrackerOverlay();
            }
          }
          if (experimentState.value.lastIntent == "startTimer") {
            if (customEntity.toString().toLowerCase() == "yes") {
              List<int>? timer = experimentState.value.protocolModel
                  .descriptions[experimentState.value.selectedStep].timer;
              String outputString = buildTimerString(timer!);
              var timerResult = timerController.setTimer(
                  timer[0],
                  timer[1],
                  timer[2],
                  'for step ${experimentState.value.selectedStep + 1}');
              timerResult
                  ? speakTTS(sprintf(
                      AppConstants.starting_timer[currentTTSLanguage]!,
                      [outputString]))
                  : speakTTS(
                      AppConstants.maximum_timers_reached[currentTTSLanguage]!);
            } else if (customEntity.toString().toLowerCase() == "later") {
              speakTTS(
                  "Allright. when you are ready, wake me up and say start step timer!");
            } else {
              speakTTS("Ok, I won't start the timer");
            }
          } else {
            await openTableAndExitProtocolMode(
                customEntity.toString().toLowerCase() == "yes");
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
        case "addCycle":
          _performAddCycle();
          break;
        case "openCycleTracker":
          speakTTS("Starting new cycle tracker");
          experimentController.openCycleTrackerOverlay();
          break;
        case "closeCycleTracker":
          speakTTS("Closing cycle tracker");
          experimentController.closeCycleTrackerOverlay();
          break;
        case "jump":
          await _performJump(number);
          break;
        case "sampleSearch":
          speakTTS(await _performSampleSearch(number!));
        case "makeANote":
          speakTTS(await _performMakeANote());
          break;
        case "changeValue":
          speakTTS(await _performChangeValue(customEntity));
          break;
        case "makeAStepNote":
          speakTTS(await _performMakeAStepNote());
          break;
        case "startStepTimer":
          if (experimentState
              .value
              .protocolModel
              .descriptions[experimentState.value.selectedStep]
              .timer!
              .isNotEmpty) {
            List<int>? timer = experimentState.value.protocolModel
                .descriptions[experimentState.value.selectedStep].timer;
            String outputString = buildTimerString(timer!);
            var timerResult = timerController.setTimer(timer[0], timer[1],
                timer[2], 'for step ${experimentState.value.selectedStep + 1}');
            timerResult
                ? speakTTS(sprintf(
                    AppConstants.starting_timer[currentTTSLanguage]!,
                    [outputString]))
                : speakTTS(
                    AppConstants.maximum_timers_reached[currentTTSLanguage]!);
          } else {
            speakTTS("This step does not have a timer");
          }
          break;
        case "setTimer":
          if (number != null && number != -1) {
            var timerResult;
            var outputString;
            if (secondNumber != null && secondNumber != -1) {
              outputString = " $number minutes and $secondNumber seconds";
              timelineService.timerSet(outputString);
              timerResult = timerController.setTimer(0, number, secondNumber);
            } else {
              outputString = " $number minutes";
              timelineService.timerSet(outputString);
              timerResult = timerController.setTimer(0, number, 0);
            }
            timerResult
                ? speakTTS(sprintf(
                    AppConstants.starting_timer[currentTTSLanguage]!,
                    [outputString]))
                : speakTTS(
                    AppConstants.maximum_timers_reached[currentTTSLanguage]!);
          } else {
            speakTTS(AppConstants.sorry_i_didnt_get_that[currentTTSLanguage]!);
          }
          break;
        case "setTimerWithName":
          if (number != null || number != -1) {
            var timerResult;
            var outputString;
            if (customEntity != "empty") {
              if (secondNumber != null && secondNumber != -1) {
                outputString = " $number minutes and $secondNumber seconds";
                timelineService.timerSet(outputString);
                timerResult = timerController.setTimer(
                    0, number, secondNumber, cleanTimerString(customEntity));
              } else {
                outputString = " $number minutes";
                timelineService.timerSet(outputString);
                timerResult = timerController.setTimer(
                    0, number, 0, cleanTimerString(customEntity));
              }
              timerResult
                  ? speakTTS(sprintf(
                      AppConstants.starting_timer[currentTTSLanguage]!,
                      [outputString]))
                  : speakTTS(
                      AppConstants.maximum_timers_reached[currentTTSLanguage]!);
            } else {
              speakTTS(AppConstants.name_not_recognized[currentTTSLanguage]!);
            }
          } else {
            speakTTS(AppConstants.sorry_i_didnt_get_that[currentTTSLanguage]!);
          }
          break;
        case "setTimerSeconds":
          if (number != null || number != -1) {
            var timerResult = timerController.setTimer(null, null, number!);
            timerResult
                ? speakTTS(sprintf(
                    AppConstants.starting_timer[currentTTSLanguage]!,
                    ["$number seconds"]))
                : speakTTS(
                    AppConstants.maximum_timers_reached[currentTTSLanguage]!);
          } else {
            speakTTS(AppConstants.sorry_i_didnt_get_that[currentTTSLanguage]!);
          }
          break;
        case "setTimerSecondsWithName":
          if (number != null || number != -1) {
            if (customEntity != "empty") {
              var timerResult = timerController.setTimer(
                  null, null, number!, cleanTimerString(customEntity));
              timerResult
                  ? speakTTS(sprintf(
                      AppConstants.starting_timer[currentTTSLanguage]!,
                      ["$number seconds"]))
                  : speakTTS(
                      AppConstants.maximum_timers_reached[currentTTSLanguage]!);
            } else {
              speakTTS(AppConstants.name_not_recognized[currentTTSLanguage]!);
            }
          } else {
            speakTTS(AppConstants.sorry_i_didnt_get_that[currentTTSLanguage]!);
          }
          break;
        case "setTimerHours":
          if (number != null && number != -1) {
            var timerResult;
            var outputString;
            if (secondNumber != null && secondNumber != -1) {
              outputString = " $number hours and $secondNumber minutes";
              timelineService.timerSet(outputString);
              timerResult = timerController.setTimer(number, secondNumber, 0);
            } else {
              outputString = " $number hours";
              timelineService.timerSet(outputString);
              timerResult = timerController.setTimer(number, null, 0);
            }
            timerResult
                ? speakTTS(sprintf(
                    AppConstants.starting_timer[currentTTSLanguage]!,
                    [outputString]))
                : speakTTS(
                    AppConstants.maximum_timers_reached[currentTTSLanguage]!);
          } else {
            speakTTS(AppConstants.sorry_i_didnt_get_that[currentTTSLanguage]!);
          }
          break;
        case "setTimerHoursWithName":
          if (number != null || number != -1) {
            var timerResult;
            var outputString;
            if (customEntity != "empty") {
              if (secondNumber != null && secondNumber != -1) {
                outputString = " $number hours and $secondNumber minutes";
                timelineService.timerSet(outputString);
                timerResult = timerController.setTimer(
                    number, secondNumber, 0, cleanTimerString(customEntity));
              } else {
                outputString = " $number hours";
                timelineService.timerSet(outputString);
                timerResult = timerController.setTimer(
                    number, null, 0, cleanTimerString(customEntity));
              }
              timerResult
                  ? speakTTS(sprintf(
                      AppConstants.starting_timer[currentTTSLanguage]!,
                      [outputString]))
                  : speakTTS(
                      AppConstants.maximum_timers_reached[currentTTSLanguage]!);
            } else {
              speakTTS(AppConstants.name_not_recognized[currentTTSLanguage]!);
            }
          } else {
            speakTTS(AppConstants.sorry_i_didnt_get_that[currentTTSLanguage]!);
          }
          break;
        case "timerUpdate":
          speakTTS(timerController.getTimerUpdates(currentTTSLanguage));
          break;
        case "stopTimer":
          var model = timerController.timerState.value.timers.firstWhereOrNull(
              (m) => m.name == number.toString() && m.active == true);
          if (model != null) {
            speakTTS(sprintf(
                AppConstants.timer_cancelled[currentTTSLanguage]!, [number]));
            timerController.cancelTimer(model);
          } else {
            speakTTS(AppConstants.invalid_timer_number[currentTTSLanguage]!);
          }
          break;
        case "cancelTimerByName":
          if (customEntity != null || customEntity != "empty") {
            var closestMatch = timerController.cancelTimerByName(
                cleanTimerString(customEntity),
                timerController.timerState.value.timers);
            debugPrint("CLOSEST MATCH $closestMatch");
            if (closestMatch != "failed") {
              var model = timerController.timerState.value.timers
                  .firstWhereOrNull(
                      (m) => m.name == closestMatch && m.active == true);
              if (model != null) {
                speakTTS(sprintf(
                    AppConstants.timer_cancelled[currentTTSLanguage]!,
                    [closestMatch]));
                timerController.cancelTimer(model);
              } else {
                speakTTS(
                    AppConstants.invalid_timer_number[currentTTSLanguage]!);
              }
            } else {
              speakTTS(AppConstants.name_not_recognized[currentTTSLanguage]!);
            }
          } else {
            speakTTS(AppConstants.name_not_recognized[currentTTSLanguage]!);
          }
          break;
        case "syncProtocol":
          if (experimentState.value.protocolSyncedState == LoadingState.error) {
            speakTTS(AppConstants.syncing_your_protocol[currentTTSLanguage]!);
            experimentController.syncProtocolsWithServer();
          } else {
            speakTTS(AppConstants.protocol_already_synced[currentTTSLanguage]!);
          }
          break;
        case "scientificCalculation":
          if (customEntity != null) {
            if (calculationAnswer != null) {
              speakSSML(calculationAnswer);
            }
            //speakSSML(customEntity);
            // Open overlay in experimentController
            NoteModel calculationNote =
                new NoteModel.fromText("CALCULATION NOTE: $customEntity");
            calculationNote.protocolNumber =
                experimentState.value.protocolIndex;
            calculationNote.protocolName = experimentState.value.experimentModel
                .protocols[experimentState.value.protocolIndex].name;
            if (experimentState.value.selectedStep > -1) {
              calculationNote.isStepNote = true;
              calculationNote.stepNumber = experimentState.value.selectedStep;
            }
            notesService.addNote(calculationNote);
            experimentController.openCalculationOverlay(customEntity);
          } else {
            debugPrint('something went wrong');
            speakTTS(AppConstants.sorry_i_didnt_get_that[currentTTSLanguage]!);
          }
          break;
        case "protocolStepQuery":
          if (customEntity != null) {
            if (experimentState.value.selectedStep < 0) {
              speakTTS(AppConstants
                  .you_did_not_start_the_protocol[currentTTSLanguage]!
                  .toString());
              return;
            } else {
              speakSSML(await sendProtocolStepQuestionToOpenAI(
                  customEntity,
                  experimentState
                      .value
                      .protocolModel
                      .descriptions[experimentState.value.selectedStep]
                      .textContent));
            }
          } else {
            speakTTS(AppConstants.sorry_i_didnt_get_that[currentTTSLanguage]!);
          }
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

  Future<String> _performChangeValue(String changeValueEntity) async {
    // check if the step contains a change value
    if (experimentState.value.selectedStep >= 0) {
      if (experimentState.value.protocolModel
              .descriptions[experimentState.value.selectedStep].changeValue !=
          null) {
        if (customEntityIsValid(changeValueEntity)) {
          changeValueEntity =
              RegexParsers.replaceWrittenNumbers(changeValueEntity);
          return (changeValueFromInput(changeValueEntity));
        } else {
          return (AppConstants
              .what_is_the_new_value[settingsService.getTTSLanguage()]!);
        }
      } else {
        return ("this step does not contain a changeable value");
      }
    } else {
      return ("this step does not contain a changeable value");
    }
  }

  Future<String> changeValueFromInput(String input,
      [int? protocolStepIndex]) async {
    // Cleaning
    String cleanedInput = notesService.cleanInputLocally(input);
    if (cleanedInput.endsWith(".") || cleanedInput.endsWith("?")) {
      cleanedInput = cleanedInput.substring(0, cleanedInput.length - 1);
    }

    int stepNumber = experimentState.value.selectedStep;
    // Used if people edit value whilst not in that step
    if (protocolStepIndex != null) {
      stepNumber = protocolStepIndex - 1;
    }

    // Scan old step with regex, replace the value between <in> and </in> with new input
    String oldStep = experimentState
        .value.protocolModel.descriptions[stepNumber].textContent;
    String oldValue = experimentState
        .value.protocolModel.descriptions[stepNumber].changeValue!;

    // Regex to find the first <in>...</in> and replace the content inside
    String newStep = oldStep.replaceFirstMapped(
      RegExp(r'<in>(.*?)<\/in>'),
      (match) => '<in>$cleanedInput</in>',
    );

    experimentState.value.protocolModel.descriptions[stepNumber].textContent =
        newStep;
    experimentState.value.protocolModel.descriptions[stepNumber].changeValue =
        cleanedInput;
    timelineService.changedValue(experimentState.value.protocolModel.name,
        stepNumber, oldValue, cleanedInput);
    experimentState.value.protocolSyncedState = LoadingState.error;
    // experimentController.syncProtocolsWithServer();
    return "Your new value was changed to $input";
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
      timelineService.switchProtocol(protocols[index].name);
      speakTTS("Switching to ${protocols[index].name}");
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
      timelineService.protocolStarted(experimentState.value.experimentModel
          .protocols[experimentState.value.protocolIndex].name);
      var speakText = experimentState.value.protocolModel
          .descriptions[experimentState.value.selectedStep].textContent;
      speakText = handleStepActions(speakText);
      if (!settingsService.muteProtocolSteps()) {
        speakSSML(ignoreInputTags(speakText));
      } else {
        speakSSML(".");
      }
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
      return;
    } else {
      if (slotValue > len || slotValue - 1 < 0) {
        speakTTS(
            AppConstants.invalid_step_number[currentTTSLanguage]!.toString());
        return;
      } else if (experimentState.value.selectedStep < 0) {
        speakTTS(AppConstants
            .you_did_not_start_the_protocol[currentTTSLanguage]!
            .toString());
        return;
      }
      experimentState.value.selectedStep = slotValue - 1;
      userStatsService.incrementProtocolStepsTaken();
      var protocolName = experimentState.value.experimentModel
          .protocols[experimentState.value.protocolIndex].name;
      timelineService.stepComplete(
          old + 1, experimentState.value.selectedStep + 1, protocolName);
      if (experimentState.value.isMultiView == true) {
        experimentController.scrollToStep();
      }

      var speakText = experimentState.value.protocolModel
          .descriptions[experimentState.value.selectedStep].textContent;
      speakText = handleStepActions(speakText);
      if (!settingsService.muteProtocolSteps()) {
        speakSSML(ignoreInputTags(speakText));
      } else {
        speakSSML(".");
      }
    }
  }

  /*======= NAVIGATE TO NEXT STEP IN PROTOCOL iOS ONLY =============*/
  _performNextStep() async {
    String currentTTSLanguage = settingsService.getTTSLanguage();
    if (experimentState.value.selectedStep < 0) {
      debugPrint("Returning you did not start protocol");
      speakTTS(AppConstants.you_did_not_start_the_protocol[currentTTSLanguage]!
          .toString());
      return;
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
      return;
    } else {
      var protocolName = experimentState.value.experimentModel
          .protocols[experimentState.value.protocolIndex].name;
      timelineService.stepComplete(experimentState.value.selectedStep,
          experimentState.value.selectedStep + 1, protocolName);
      if (experimentState.value.isMultiView == true) {
        experimentController.scrollToStep();
      }

      var speakText = experimentState.value.protocolModel
          .descriptions[experimentState.value.selectedStep].textContent;
      speakText = handleStepActions(speakText);
      if (!settingsService.muteProtocolSteps()) {
        speakSSML(ignoreInputTags(speakText));
      } else {
        speakSSML(".");
      }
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
      var protocolName = experimentState.value.experimentModel
          .protocols[experimentState.value.protocolIndex].name;
      timelineService.stepComplete((experimentState.value.selectedStep + 1) + 1,
          experimentState.value.selectedStep + 1, protocolName);
      if (experimentState.value.isMultiView == true) {
        experimentController.scrollToStep();
      }
      speakText = experimentState.value.protocolModel
          .descriptions[experimentState.value.selectedStep].textContent;
      speakText = handleStepActions(speakText);
    }
    if (!settingsService.muteProtocolSteps()) {
      speakSSML(ignoreInputTags(speakText));
    } else {
      speakSSML(".");
    }
  }

  /*======= REPEAT STEP IN PROTOCOL =============*/
  _performRepeatStep() async {
    String currentTTSLanguage = settingsService.getTTSLanguage();
    if (experimentState.value.selectedStep < 0) {
      speakTTS(AppConstants.you_did_not_start_the_protocol[currentTTSLanguage]!
          .toString());
      return;
    }
    var speakText = experimentState.value.protocolModel
        .descriptions[experimentState.value.selectedStep].textContent;
    speakText = handleStepActions(speakText);
    if (!settingsService.muteProtocolSteps()) {
      speakSSML(ignoreInputTags(speakText));
    } else {
      speakSSML(".");
    }
  }

  /*======= HELP COMMAND =============*/
  Future<String> _performHelp() async {
    return "I can help you in a lot of ways.. First you have to start your experiment by saying Start Protocol.. Navigate your protocol with the commands Next Previous and Repeat.. You can also jump to a step by saying Jump to.. followed by the step you want to navigate to.. Make notes by saying Make a note... or Make a note on a certain step by saying make a step note..   You can always check the help section, which is on the top right of this screen. I hope you have a wonderful experiment!";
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

  void _performAddCycle() {
    if (cycleTrackerService.overlayOpen) {
      cycleTrackerService.increment();
      speakTTS("Cycle added");
    } else {
      speakTTS(
          "There is no cycle tracker active, do you want me to open one now?");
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

  String handleStepActions(String speakText) {
    if (settingsService.smartProtocolStepsEnabled()) {
      List<int> timer = experimentState.value.protocolModel
          .descriptions[experimentState.value.selectedStep].timer!;
      if (timer != null && timer.isNotEmpty) {
        speakText +=
            "... This step contains a timer, do you want to start it now?";
        return speakText;
      }
      var hasTable = checkForProtocolStepTable();
      if (hasTable) {
        speakText +=
            "... This step contains a table, do you want to open it in table mode?";
        return speakText;
      }
      return speakText;
    }
    return speakText;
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

  String cleanTimerString(String input) {
    String rawString = input;
    if (rawString.endsWith(".") || rawString.endsWith("?")) {
      rawString = rawString.substring(0, rawString.length - 1);
    }
    if (rawString.startsWith(" ")) {
      rawString = rawString.substring(1, rawString.length);
    }
    if (rawString.contains(".")) {
      rawString = rawString.replaceAll(".", " ");
    }
    return rawString.toLowerCase();
  }

  String buildTimerString(List<int> timer) {
    List<String> parts = [];

    if (timer[0] != 0) {
      parts.add("${timer[0]} hours");
    }
    if (timer[1] != 0) {
      parts.add("${timer[1]} minutes");
    }
    if (timer[2] != 0) {
      parts.add("${timer[2]} seconds");
    }

    return parts.join(', ');
  }

  String ignoreInputTags(String text) {
    return text.replaceAll("<in>", "").replaceAll("</in>", "");
  }

  bool customEntityIsValid(String entity) {
    entity = entity.toLowerCase().removeAllWhitespace;
    if (entity != "empty") {
      if (entity != "") {
        if (entity != ".") {
          return true;
        } else {
          return false;
        }
      } else {
        return false;
      }
    } else {
      return false;
    }
  }

  /* Notifies Intent Recognizer to only accept _intent */
  void setIntentFilter(String _intent) {
    methodChannel.invokeMethod("filterIntent", _intent);
  }
}
