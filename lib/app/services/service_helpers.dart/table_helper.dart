import 'dart:convert';

import 'package:ascenscia/app/app_config.dart';
import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/services/table_service.dart';
import 'package:flutter/material.dart';
import 'package:sprintf/sprintf.dart';

extension TableHelper on TableService {
  void handleIntentResponse(String intent, int? number, int? secondNumber,
      dynamic? customEntity) async {
    if (tableController.intentFilter != "") {
      if (tableController.intentFilter != intent) {
        debugPrint("INTENT WAS NOT RECOGNIZED");
        speakTTS("Sorry, I didn't get that");
        tableController.intentFilter = "";
        return;
      } else {
        if (intent == "confirmYesNo") {
          syncTableAndExit(customEntity.toString().toLowerCase() == "yes");
          tableController.intentFilter = "";
          return;
        }
      }
    } else {
      print("No intent filter on, parsing intents for $intent");
      switch (intent) {
        case "startTable":
          if (tableController.isPaused) {
            resumeTable();
          } else {
            if (tableController.isAutoMode) {
              speakTTS("♕ " + tableController.currentCellStatus().toString());
            } else {
              speakTTS(tableController.currentCellStatus().toString());
            }
          }
          break;
        case "exitTable":
          tableController.exitTableMode();
          break;
        case "noteValue":
          if (tableController.tableMode == TableMode.readMode) {
            speakTTS("You can not change a table in read mode");
          } else {
            TableService.activityChannel.invokeMethod("recordCellValue");
          }
          break;
        case "changeValue":
          if (tableController.tableMode == TableMode.readMode) {
            speakTTS("You can not change a table in read mode");
          } else {
            if(customEntity != "empty"){
              if(customEntity != "none"){
                tableController.changeCellValue(customEntity.toString());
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
                  speakTTS("I got $customEntity, moving to next cell ${tableController.currentCellStatus()}");
              }
            }
            }
             else{
              speakTTS("Sorry, I did not get the value");
            }
            }
            else{
              speakTTS("Sorry, I did not get the value");
            }
          }
          break;
        case "check":
          debugPrint("Adding checklist value");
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
          speakTTS(await _handleNavigate(nextCell, "No cells after this one"));
          break;
        case "previousCell":
          int previousCell = tableController.previousCell();
          speakTTS(
              await _handleNavigate(previousCell, "No cells before this one"));
          break;
        case "nextColumn":
          int nextColumn = tableController.nextColumn();
          speakTTS(
              await _handleNavigate(nextColumn, "No columns after this one"));
          break;
        case "previousColumn":
          int previousColumn = tableController.previousColumn();
          speakTTS(await _handleNavigate(
              previousColumn, "No columns before this one"));
          break;
        case "nextRow":
          int nextRow = tableController.nextRow();
          speakTTS(await _handleNavigate(nextRow, "No rows after this one"));
          break;
        case "previousRow":
          int previousRow = tableController.previousRow();
          speakTTS(
              await _handleNavigate(previousRow, "No rows before this one"));
          break;
        case "repeat":
          speakTTS(tableController.currentCellStatus().toString());
          break;
        case "skipCells":
          speakTTS(await _performJump(number));
          break;
        case "resume":
          if (tableController.isPaused) {
            resumeTable();
          } else{
            speakTTS("Table was not paused");
          }
          break;
        case "syncTable":
          speakTTS("Allright, updating the ELN with your new table");
          await tableController.syncTableWithELN();
          break;
        default:
          speakTTS("Sorry, I didn't get that");
          break;
      }
    }
  }

  void syncTableAndExit(bool value) async {
    if (value) {
      if (tableController.lastIntent == "syncTable") {
        bool complete = await tableController.syncTableWithELN();
        if (complete) {
          debugPrint("exiting..");
          tableController.exitTableMode();
        }
      }
    } else {
      speakTTS("Allright, staying here");
    }
  }

  Future<String> _handleNavigate(int requestedCell, String message) async {
    if (requestedCell == -99) {
      return message;
    } else {
      tableController.selectCell(requestedCell);
      return (tableController.currentCellStatus().toString());
    }
  }

  Future<String> _performJump(int? slotValue) async {
    int len = tableController.getCellListByTableMode().length;
    int? skipCells;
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
      //  tableController.update();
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
    try {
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
      var customEntity = "empty";

      if (entities != null && entities.toString() != "{}") {
        if (entities["YesNo"] != null) {
          customEntity = entities["YesNo"][0];
        } else {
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

      handleIntentResponse(intent, number, secondNumber, customEntity);
    } catch (e) {
      print(
          "There was an error while obtaining a prediction from LUIS ${e.toString()}. Forcing intent: None");
      handleIntentResponse("None", null, null, null);
    }
  }

  Future<void> sendPromptToOpenAI(String text) async {
    int number = -1;
    var secondNumber = -1;
    var customEntity = "empty";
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
          "startTable": "start table"
          "exitTable": "exit table"
          "resume": "resume table", "continue table"
          "nextCell": "next cell"
          "nextRow": "next row"
          "nextColumn": "next column"
          "previousCell": "previous cell"
          "repeat" : "repeat cell", "repeat"
          "previousRow": "previous row"
          "previousColumn": "previous column"
          "skipCells": "skip 5 cells"
          "check": "check"
          "syncTable": "sink table", "sync table"
          "confirmYesNo": "yes", "no",
          "changeValue": "note value", "change value", "change the value to {changeValueEntity}". //IF YOU HEAR A NUMBER HERE PUT IT IN {changeValueEntity} AS WELL. (E.G. "25 ml, 20.1, 103.5") If the query contains a number followed by a written number, please correct it (e.g. 45 five -> 45.5)

          Response Format:
          {
            "command": "[COMMAND OR NONE]",
            "number": "[FIRST NUMBER OR NONE]", //IN THE CHANGEVALUE COMMAND, PUT THE NUMBER IN CUSTOM ENTITY!
            "secondNumber": "[SECOND NUMBER OR NONE]",
            "customEntity": "[YES/NO/LATER, TIMERNAME, CHANGEVALUEENTITY, OR NONE]"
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
      "max_tokens": 50
    };

    try {
      // Make the POST request
      final response = await networkService.post(
        AIConfig.endpoint,
        headers: headers,
        body: prompt,
      );

      print(response.data);

      // Check if the request was successful
      if (response.statusCode == 200) {
        final command = response.data['choices'][0]['message']['content'];
        print('Classified Command: $command');
        var jsonCommand = json.decode(command);
        if (jsonCommand['number'].toString().toLowerCase() != "none") {
          print(jsonCommand['number'].toString().toLowerCase());
          number = int.tryParse(jsonCommand['number']) ?? -1;
        }
        if (jsonCommand['secondNumber'].toString().toLowerCase() != "none") {
          print(jsonCommand['secondNumber'].toString().toLowerCase());
          secondNumber = int.parse(jsonCommand['secondNumber']);
        }
         if (jsonCommand['customEntity'].toString().toLowerCase() != "none") {
          customEntity = jsonCommand['customEntity'];
        }
        handleIntentResponse(
            jsonCommand['command'], number, secondNumber, customEntity);
      } else {
        print(
            'Failed to classify command. Status code: ${response.statusCode}');
        handleIntentResponse("None", number, secondNumber, "No");
      }
    } catch (e) {
      print('Error sending request: $e');
      handleIntentResponse("None", number, secondNumber, "No");
    }
  }
}
