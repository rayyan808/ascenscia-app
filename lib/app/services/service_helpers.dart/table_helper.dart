import 'dart:convert';

import 'package:ascenscia/app/app_config.dart';
import 'package:ascenscia/app/app_constants.dart';
import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/modules/table/views/table_view.dart';
import 'package:ascenscia/app/services/table_service.dart';
import 'package:flutter/material.dart';
import 'package:sprintf/sprintf.dart';

extension TableHelper on TableService {
  void handleLUISResponse(String intent, int? number, int? secondNumber) async {
    print("GOT INTENT $intent");
    switch (intent) {
      case "startTable":
        if (tableController.isPaused) {
          resumeTable();
        } else {
          speakTTS(tableController.currentCellStatus().toString());
        }
        break;
      case "noteValue":
        TableService.activityChannel.invokeMethod("recordCellValue");
        break;
      case "check":
        print("Adding checklist value");
        tableController.changeCellValue("X");
        if (tableController.isAutoMode) {
          if (tableController.hasFillingTableEnded()) {
            speakTTS("Table Complete");
            tableController.spinnerState = false; // stop spinner on complete
          } else {
            tableController.nextCell();
            speakTTS(tableController.currentCellStatus().toString());
          }
        } else {
          await TableService.activityChannel.invokeMethod("startWakeword");
        }
        break;
      case "nextCell":
        print("[TableService] Moving to next cell");
        tableController.nextCell();
        speakTTS(tableController.currentCellStatus().toString());
        break;
      case "previousCell":
        tableController.previousCell();
        speakTTS(tableController.currentCellStatus().toString());
        break;
      case "nextColumn":
        tableController.nextColumn();
        speakTTS(tableController.currentCellStatus().toString());
        break;
      case "previousColumn":
        tableController.previousColumn();
        speakTTS(tableController.currentCellStatus().toString());
        break;
      case "nextRow":
        tableController.nextRow();
        speakTTS(tableController.currentCellStatus().toString());
        break;
      case "previousRow":
        tableController.previousRow();
        speakTTS(tableController.currentCellStatus().toString());
        break;
      case "repeat":
        speakTTS(tableController.currentCellStatus().toString());
        break;
      case "skipCells":
        speakTTS(await _performJump(number));
        print('skipCells');
        break;
      case "resume":
        if (tableController.isPaused) {
          resumeTable();
        }
        break;
      default:
        speakTTS("Sorry, I didn't get that");
        break;
    }
  }


  // TODO: edit to keep tableDirection in mind
  Future<String> _performJump(int? slotValue) async {
    // experimentController.saveableQueryExecuted(true);
    var old = tableController.fillingCells.indexOf(tableController.currentCell);
    int len = tableController.getCellListByTableMode().length;
    if (slotValue == null) {
      debugPrint("SLOT VALUE WAS NULL");
      return 'No value';
    } else {
      if (slotValue > len || slotValue - 1 < 0) {
        return 'Invalid value';
      }
      print(tableController.fillingCells);
      print(old);
      print(slotValue);

      tableController.currentCell =
          tableController.fillingCells[old + slotValue];
      // tableController.currentCell = slotValue - 1;
    }

    tableController.update();
    return 'Moving to cell ${tableController.currentCellStatus()}';
  }

  void resumeTable() {
    tableController.isPaused = false;
    tableController.isAutoMode = true;
    speakTTS("Resuming table" +
        "♕ " +
        tableController.currentCellStatus().toString());
  }

  void predictLUIS(String query, String appID) async {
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
    var number = -1;
    var secondNumber = -1;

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

    handleLUISResponse(intent, number, secondNumber);
  }
}
