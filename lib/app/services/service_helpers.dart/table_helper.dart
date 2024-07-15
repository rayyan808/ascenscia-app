import 'dart:convert';

import 'package:ascenscia/app/app_config.dart';
import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/modules/table/views/table_view.dart';
import 'package:ascenscia/app/services/table_service.dart';
import 'package:sprintf/sprintf.dart';

extension TableHelper on TableService {
  void handleLUISResponse(String intent) async {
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

    handleLUISResponse(intent);
  }
}
