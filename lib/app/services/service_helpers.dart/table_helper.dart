import 'dart:convert';

import 'package:ascenscia/app/app_config.dart';
import 'package:ascenscia/app/services/table_service.dart';
import 'package:flutter/services.dart';
import 'package:sprintf/sprintf.dart';

extension TableHelper on TableService {
  Future<dynamic> tableMethodCallHandler(
    MethodCall methodCall,
  ) async {
    switch (methodCall.method) {
      case "predictLUIS":
        break;
      case "inputCellValue":
        var currentCell = currentTable?.matrix[currentTable!.matrixPointer];
        var inputValue = methodCall.arguments as String;

        print("Assigning $currentCell value to $inputValue");
        currentTable?.matrix[currentTable!.matrixPointer] =
            methodCall.arguments as String;

        //If auto-mode, invoke traverseMatrix
        //traverseMatrix will automatically update currentRowName and currentColumnName
        //Call speakTTS with currentRowName and currentColumnName
        //until the end of table
        break;
    }
  }

  void predictLUIS(String query) async {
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
    String currentLanguage = settingsService.getLanguage();
    switch (intent) {
      case "startTable":
        tableStarted = true;
        break;
      case "nextCell":
        currentTable?.traverseMatrix();
        //Speak "${selectedRowValue}, what is the ${selectedColumnValue}"
        break;
      case "previousCell":
        currentTable?.traverseBackMatrix();
        //Speak "${selectedRowValue}, what is the ${selectedColumnValue}"
        break;
    }
  }
}
