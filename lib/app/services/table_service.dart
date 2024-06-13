import 'dart:convert';

import 'package:ascenscia/app/app_config.dart';
import 'package:ascenscia/app/data/models/table_model.dart';
import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/modules/table/controllers/table_controller.dart';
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
import 'package:sprintf/sprintf.dart';

class TableService extends GetxService {
  TableController? tableController;
  SettingsService settingsService = Get.find<SettingsService>();
  PlatformService platformService = Get.find<PlatformService>();
  NetworkService networkService = Get.find<NetworkService>();

  late NotesService notesService;
  late UserStatsService userStatsService;
  late TimelineService timelineService;
  static const activityChannel = const MethodChannel('ascenscia.api/table');
  late ExperimentController experimentController;
  bool tableStarted = false;
  TableModel? currentTable;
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
      case "inputCellValue":
        print("Input cell value called");
        // var currentCell = currentTable?.matrix[currentTable!.matrixPointer];
        var inputValue = methodCall.arguments as String;

        print("Assigning current cell value to $inputValue");

        tableController!.changeCellValue(inputValue);
        if (tableController!.isAutoMode) {
          print("INSIDE AUTOMODE");
          print(tableController!.fillingCells);
          var x = tableController!.hasFillingTableEnded();
          print(x);
          if (x) {
            speakTTS("Table Complete");
          } else {
            print("going to next cell");
            tableController!.nextCell();
            speakTTS("§" + tableController!.currentCellStatus());
          }
        } else {
          print("NOT INSIDE AUTOMODE");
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

  void predictLUIS(String query, String appID) async {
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
    handleLUISResponse(intent);
  }

  void latchControllers(TableController tableController) {
    experimentController = Get.find<ExperimentController>();
    timelineService = Get.find<TimelineService>();
    userStatsService = Get.find<UserStatsService>();
    notesService = Get.find<NotesService>();
    tableController = tableController;
  }


  @override
  void onReady() {
    debugPrint("Table Service Spooling..");
    activityChannel.setMethodCallHandler(tableMethodCallHandler);
    super.onReady();
  }
}
