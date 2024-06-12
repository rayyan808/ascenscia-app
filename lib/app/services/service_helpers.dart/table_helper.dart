import 'dart:convert';

import 'package:ascenscia/app/app_config.dart';
import 'package:ascenscia/app/modules/table/controllers/table_controller.dart';
import 'package:ascenscia/app/modules/table/views/table_view.dart';
import 'package:ascenscia/app/services/table_service.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sprintf/sprintf.dart';

extension TableHelper on TableService {
  void predictLUIS(String query) async {
    print("Predict Luis called for Table Mode");
    String appID = settingsService.getLuisAppID();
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

  void handleLUISResponse(String intent) async {
    print("GOT INTENT $intent");
    String currentLanguage = settingsService.getLanguage();
    switch (intent) {
      case "startTable":
        tableStarted = true;
        break;
      case "noteValue":
        TableService.activityChannel.invokeMethod("recordCellValue");
        break;
      case "check":
        print("Adding checklist value");
        tableController.changeCellValue("X");
        if (tableController.isAutoMode) {
          print(tableController.fillingCells);
          if (tableController.hasFillingTableEnded()) {
            speakTTS("Table Complete");
          } else {
            tableController.nextCell();
            speakTTS("§" + tableController.currentCellStatus());
          }
        } else {
          await TableService.activityChannel.invokeMethod("startWakeword");
        }
        break;
      case "nextCell":
        print("[TableService] Moving to next cell");
        tableController.nextCell();
        TableService.activityChannel.invokeMethod("startWakeword");
        //    currentTable?.traverseMatrix();
        //Speak "${selectedRowValue}, what is the ${selectedColumnValue}"
        break;
      case "previousCell":
        tableController.previousCell();
        TableService.activityChannel.invokeMethod("startWakeword");
        //Speak "${selectedRowValue}, what is the ${selectedColumnValue}"
        break;
    }
  }
}
