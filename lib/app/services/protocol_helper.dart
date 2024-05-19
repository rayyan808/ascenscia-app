import 'dart:convert';

import 'package:ascenscia/app/app_config.dart';
import 'package:ascenscia/app/app_constants.dart';
import 'package:ascenscia/app/services/protocol_service.dart';
import 'package:flutter/foundation.dart';
import 'dart:io' as io;

import 'package:sprintf/sprintf.dart';

extension ProtocolHelper on ProtocolAPIService {
  Future<Map<String, dynamic>> predictLUIS(String query, String appID) async {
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

  /*============== MAKE A NOTE ================*/
  Future<String> _performMakeANote() async {
    return AppConstants.what_is_your_note[settingsService.getTTSLanguage()]!
        .toString();
  }

  /*============== MAKE A STEP NOTE ================*/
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

  /*================ PERFORM JUMP TO STEP ===================*/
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
}
