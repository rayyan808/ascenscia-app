import 'package:ascenscia/app/data/models/table_model.dart';
import 'package:ascenscia/app/modules/table/controllers/table_controller.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/platform_service.dart';
import 'package:ascenscia/app/services/service_helpers.dart/table_helper.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/utilities/regex_parsers.dart';
import 'package:ascenscia/main.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class TableService {
  SettingsService settingsService = getIt<SettingsService>();
  NetworkService networkService = getIt<NetworkService>();
  PlatformService platformService = getIt<PlatformService>();

  static const activityChannel = const MethodChannel('ascenscia.api/table');
  late TableController tableController;
  bool tableStarted = false;
  TableModel? currentTable;
  Future<dynamic> tableMethodCallHandler(
    MethodCall methodCall,
  ) async {
    debugPrint("TABLE METHOD CALL HANDLER CALLED...");
    print(methodCall.method);
    switch (methodCall.method) {
      case "None":
        break;
      case "predictLUIS":
        String query = methodCall.arguments as String;
        if(query.toLowerCase() == "pause" || query.toLowerCase() == "pause table" || query.toLowerCase() == "stop"){
          if (tableController.isAutoMode && !tableController.isPaused) {
            pauseTable();
          }
        } else {
          if (settingsService.getDataPrivacy()) {
          sendPromptToOpenAI(query);
          } else {
          predictLUIS(query,
              "519cf9a1-6394-40ae-aa20-a3ab11009b2d" /*settingsService.getLuisAppID()*/);
        }
        }
        break;
      case "pause":
        if (tableController.isAutoMode && !tableController.isPaused) {
          pauseTable();
        }
        break;
      case "intentFilter":
        debugPrint("intent filter triggered table mode");
        tableController.lastIntent = methodCall.arguments['lastIntent'];
        tableController.intentFilter = methodCall.arguments['intentFilter'];
        break;
      case "inputCellValue":
        debugPrint("Input cell value called");
        var inputValue = methodCall.arguments as String;
        // clean for numbers written out
        inputValue = RegexParsers.replaceWrittenNumbers(inputValue);
        var completed = await tableController.changeCellValue(inputValue);
        if (tableController.isAutoMode) {
          debugPrint("INSIDE AUTOMODE");
          var x = tableController.hasFillingTableEnded();
          if (x) {
            speakTTS(
                "Table Complete, do you want to sync this table with the ELN and go back to the protocol?");
          } else {
            debugPrint("going to next cell");
            int nextCell = await tableController.nextCell();
            tableController.selectCell(nextCell);
            if(tableController.isMutedTable){
               speakTTS("♕ ");
            } else {
               speakTTS("♕ " + tableController.currentCellStatus().toString());
            }
          }
        } else {
          debugPrint("NOT INSIDE AUTOMODE");
          var x = tableController.hasFillingTableEnded();
          if (x) {
            speakTTS(
                "Table Complete, do you want to sync this table with the ELN and go back to the protocol?");
            tableController.spinnerState = false; // stop spinner on complete
          } else {
            int nextCell = await tableController.nextCell();
            tableController.selectCell(nextCell);
            if(tableController.isMutedTable){
              speakTTS("Moving to next cell");
            } else {
               speakTTS(
                "I got $inputValue, moving to next cell ${tableController.currentCellStatus()}");
            }
           
          }

          await activityChannel.invokeMethod("startWakeword");
        }
        break;
    }
  }

  void pauseTable() {
    tableController.isPaused = true;
    tableController.isAutoMode = false;
    // tableController.update(); //Is update needed?
    speakTTS("Auto Mode Paused");
  }

  Future<T?> invokeMethod<T>(String method, [dynamic arguments]) {
    return TableService.activityChannel.invokeMethod(method, arguments);
  }

  Future<Map<K, V>?> invokeMapMethod<K, V>(String method, [dynamic arguments]) {
    return TableService.activityChannel.invokeMapMethod(method, arguments);
  }

  void speakTTS(String s) async {
    try {
      TableService.activityChannel.invokeMethod("TTS", s);
    } on PlatformException catch (e) {
      print("[TTS] ERROR INVOKING TTS CHANNEL: " + e.message.toString());
    }
  }

  /* Notifies Intent Recognizer to only accept _intent */
  void setIntentFilter(String _intent) {
    TableService.activityChannel.invokeMethod("filterIntent", _intent);
  }

  Future<dynamic> deleteFile(String audioPath) {
    return TableService.activityChannel.invokeMethod("deleteFile", audioPath);
  }

  void latchTableController(TableController tableController) {
    this.tableController = tableController;
  }

  TableService() {
    debugPrint("Table Service Spooling..");
    activityChannel.setMethodCallHandler(tableMethodCallHandler);
  }
}
