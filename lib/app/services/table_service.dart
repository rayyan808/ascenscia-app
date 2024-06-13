import 'dart:convert';

import 'package:ascenscia/app/app_config.dart';
import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/modules/table/views/table_view.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notes_service.dart';
import 'package:ascenscia/app/services/platform_service.dart';
import 'package:ascenscia/app/services/service_helpers.dart/table_helper.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/services/timeline_service.dart';
import 'package:ascenscia/app/services/user_stats_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class TableService extends GetxService {
  SettingsService settingsService = Get.find<SettingsService>();
  NetworkService networkService = Get.find<NetworkService>();

  static const activityChannel = const MethodChannel('ascenscia.api/table');

  Future<dynamic> tableMethodCallHandler(
    MethodCall methodCall,
  ) async {
    print("TABLE METHOD CALL HANDLER CALLED...");
    print(methodCall.method);
    switch (methodCall.method) {
      case "None":
        break;
      case "predictLUISTable":
        predictLUIS(methodCall.arguments as String,
            "519cf9a1-6394-40ae-aa20-a3ab11009b2d" /*settingsService.getLuisAppID()*/);
        break;
      case "pause":
        tableController.isAutoMode = false;
        tableController.update(); //Is update needed?
        speakTTS("Auto Mode Paused");
        break;
      case "inputCellValue":
        print("Input cell value called");
        // var currentCell = currentTable?.matrix[currentTable!.matrixPointer];
        var inputValue = methodCall.arguments as String;

        print("Assigning current cell value to $inputValue");
        if (tableController.tableMode == TableMode.checkMode) {
          tableController.changeCellValue("X");
        } else {
          tableController.changeCellValue(inputValue);
        }
        if (tableController.isAutoMode) {
          print("INSIDE AUTOMODE");
          print(tableController.fillingCells);
          var x = tableController.hasFillingTableEnded();
          print(x);
          if (x) {
            speakTTS("Table Complete");
          } else {
            print("going to next cell");
            tableController.nextCell();
            speakTTS("♕ " + tableController.currentCellStatus());
          }
        } else {
          print("NOT INSIDE AUTOMODE");
          tableController.nextCell();
          await activityChannel.invokeMethod("startWakeword");
        }
        break;
    }
  }

  Future<T?> invokeMethod<T>(String method, [dynamic arguments]) {
    // activityChannel.invokeMap
    return TableService.activityChannel.invokeMethod(method, arguments);
  }

  Future<Map<K, V>?> invokeMapMethod<K, V>(String method, [dynamic arguments]) {
    return TableService.activityChannel.invokeMapMethod(method, arguments);
  }

  void speakTTS(String s) async {
    try {
      TableService.activityChannel.invokeMethod("TTS", s);
    } on PlatformException catch (e) {
      debugPrint("[TTS] ERROR INVOKING TTS CHANNEL: " + e.message.toString());
    }
  }

  /* Notifies Intent Recognizer to only accept _intent */
  void setIntentFilter(String _intent) {
    TableService.activityChannel.invokeMethod("filterIntent", _intent);
  }

  Future<dynamic> deleteFile(String audioPath) {
    return TableService.activityChannel.invokeMethod("deleteFile", audioPath);
  }

  @override
  void onReady() {
    debugPrint("Table Service Spooling..");
    activityChannel.setMethodCallHandler(tableMethodCallHandler);
    super.onReady();
  }
}
