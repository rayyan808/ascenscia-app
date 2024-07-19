import 'dart:convert';

import 'package:ascenscia/app/app_config.dart';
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
            int nextCell = await tableController.nextCell();
            tableController.selectCell(nextCell);
            speakTTS(tableController.currentCellStatus().toString());
          }
        } else {
          await TableService.activityChannel.invokeMethod("startWakeword");
        }
        break;
      case "nextCell":
        int nextCell = await tableController.nextCell();
        _handleNavigate(nextCell, 'I can\'t find that cell');
        break;
      case "previousCell":
        int previousCell = tableController.previousCell();
        _handleNavigate(previousCell, 'I can\'t find that cell');
        break;
      case "nextColumn":
        int nextColumn = tableController.nextColumn();
        _handleNavigate(nextColumn, 'I can\'t find that column');
        break;
      case "previousColumn":
        int previousColumn = tableController.previousColumn();
        _handleNavigate(previousColumn, 'I can\'t find that column');
        break;
      case "nextRow":
        int nextRow = tableController.nextRow();
        _handleNavigate(nextRow, 'I can\'t find that row');
        break;
      case "previousRow":
        int previousRow = tableController.previousRow();
        _handleNavigate(previousRow, 'I can\'t find that row');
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
      case "syncTable":
        speakTTS("Allright, updating the ELN with your new table");
        tableController.syncTableWithELN();
        break;
      default:
        speakTTS("Sorry, I didn't get that");
        break;
    }
  }

  void _handleNavigate(int requestedCell, String message) async {
    if (requestedCell == -99) {
      speakTTS(message);
    } else {
      tableController.selectCell(requestedCell);
      speakTTS(tableController.currentCellStatus().toString());
    }
  }

  Future<String> _performJump(int? slotValue) async {
    int len = tableController.getCellListByTableMode().length;
    int? skipCells;
    print(slotValue);
    if (slotValue == null) {
      debugPrint("SLOT VALUE WAS NULL");
      return 'No value';
    } else {
      if (slotValue > len || slotValue - 1 < 0) {
        return 'Invalid value';
      }

      skipCells = tableController.skipXCells(slotValue);
    }

    if (skipCells == -99) {
      return 'I can\'t find that cell';
    } else {
      tableController.currentCell = skipCells!;
      tableController.update();
      return 'Moving to cell ${tableController.currentCellStatus()}';
    }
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
