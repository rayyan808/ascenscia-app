import 'dart:convert';

import 'package:ascenscia/app/app_config.dart';
import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/services/table_service.dart';
import 'package:flutter/material.dart';
import 'package:sprintf/sprintf.dart';

extension TableHelper on TableService {
  void handleIntentResponse(String intent, int? number, int? secondNumber,
      dynamic customEntity) async {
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
            if (customEntity != "empty") {
              if (customEntity != "none") {
                tableController.changeCellValue(customEntity.toString());
                var x = tableController.hasFillingTableEnded();
                if (x) {
                  speakTTS(
                      "Table Complete, do you want to sync this table with the ELN and go back to the protocol?");
                  tableController.spinnerState =
                      false; // stop spinner on complete
                } else {
                  int nextCell = await tableController.nextCell();
                  tableController.selectCell(nextCell);
                  if (tableController.isMutedTable) {
                    speakTTS("Moving to next cell");
                  } else {
                    speakTTS(
                        "I got $customEntity, moving to next cell ${tableController.currentCellStatus()}");
                  }
                }
              } else {
                speakTTS("Sorry, I did not get the value");
              }
            } else {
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
          } else {
            speakTTS("Table was not paused");
          }
          break;
        case "syncTable":
          speakTTS("Allright, updating the ELN with your new table");
          await tableController.syncTableWithELN();
          break;
        case "smartChangeValue":
          await handleSmartTableChange(customEntity.toString());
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

  Future<void> handleSmartTableChange(String changeCommand) async {
    if (tableController.tableMode == TableMode.readMode) {
      speakTTS("You can not change a table in read mode");
      return;
    }

    try {
      // Parse the change command using AI
      var parsedCommand = await parseTableChangeCommand(changeCommand);

      if (parsedCommand == null) {
        speakTTS("Sorry, I couldn't understand that table change command");
        return;
      }

      // Find the target cell
      int? targetCellIndex = await findTargetCell(parsedCommand);

      if (targetCellIndex == null) {
        speakTTS(
            "Sorry, I couldn't find a match for row '${parsedCommand['row']}' and column '${parsedCommand['column']}'. Please check the spelling or try a different description.");
        return;
      }

      // Move to the target cell and change the value
      bool changed = await moveToCellAndChangeValue(
          targetCellIndex, parsedCommand['newValue']!);
      if (changed) {
        speakTTS(
            "Changed ${parsedCommand['column']} of ${parsedCommand['row']} to ${parsedCommand['newValue']}");
      }
    } catch (e) {
      print("Error in smart table change: $e");
      speakTTS("Sorry, there was an error processing that command");
    }
  }

  Future<Map<String, String>?> parseTableChangeCommand(String command) async {
    final headers = {
      'Content-Type': 'application/json',
      "api-key": "${EnvironmentVariables.azureOpenAIKey}",
    };

    var prompt = {
      "messages": [
        {
          "role": "system",
          "content": [
            {
              "type": "text",
              "text": '''
You are a table command parser. I will give you a natural language command to change a table value, and you should extract the row identifier, column name, and new value.

Examples:
- "Change the quantity of excipient 3 to 80 mg" -> row: "excipient 3", column: "quantity", newValue: "80 mg"
- "Update the concentration of sample A to 25 μM" -> row: "sample A", column: "concentration", newValue: "25 μM"
- "Set the temperature of reaction 1 to 37°C" -> row: "reaction 1", column: "temperature", newValue: "37°C"
- "Change the volume of buffer 2 to 100 ml" -> row: "buffer 2", column: "volume", newValue: "100 ml"
- "Change the qty of excipient 3 to 80 mg" -> row: "excipient 3", column: "qty", newValue: "80 mg"
- "Update the conc of sample A to 25 μM" -> row: "sample A", column: "conc", newValue: "25 μM"

Note: Be flexible with column names. "quantity" can match "qty", "qty/tab", "Qty/tab (mg)", etc. "concentration" can match "conc", "concn", "Concentration (μM)", etc.

Response Format (JSON only, no extra text):
{
  "row": "row identifier",
  "column": "column name", 
  "newValue": "new value with units"
}

If you cannot parse the command, return:
{
  "row": "none",
  "column": "none",
  "newValue": "none"
}
'''
            }
          ]
        },
        {
          "role": "user",
          "content": [
            {"type": "text", "text": command}
          ]
        }
      ],
      "temperature": 0.3,
      "top_p": 0.95,
      "max_tokens": 100
    };

    try {
      final response = await networkService.post(
        AIConfig.endpoint,
        headers: headers,
        body: prompt,
      );

      if (response.statusCode == 200) {
        final content = response.data['choices'][0]['message']['content'];
        var parsed = json.decode(content);

        if (parsed['row'] == 'none' ||
            parsed['column'] == 'none' ||
            parsed['newValue'] == 'none') {
          return null;
        }

        return {
          'row': parsed['row'],
          'column': parsed['column'],
          'newValue': parsed['newValue']
        };
      }
    } catch (e) {
      print("Error parsing table change command: $e");
    }

    return null;
  }

  Future<int?> findTargetCell(Map<String, String> parsedCommand) async {
    var table = tableController.tableMatrix;
    if (table.isEmpty) return null;

    // Get headers (first row)
    var headers = table[0];
    int? columnIndex = findBestColumnMatch(headers, parsedCommand['column']!);

    if (columnIndex == null) return null;

    // Find row index with fuzzy matching
    int? rowIndex = findBestRowMatch(table, parsedCommand['row']!);

    if (rowIndex == null) return null;

    // Calculate cell index based on table structure
    // rowIndex is the row index in the table matrix (1-based, since we skip header)
    // columnIndex is 0-based
    // The table matrix includes the header row, so we need to account for that
    int cellIndex = rowIndex * headers.length + columnIndex;
    return cellIndex;
  }

  int? findBestColumnMatch(List<dynamic> headers, String targetColumn) {
    String target = targetColumn.toLowerCase().trim();
    int bestMatchIndex = -1;
    double bestScore = 0.0;
    double threshold = 0.2; // Minimum similarity threshold

    for (int i = 0; i < headers.length; i++) {
      String header = headers[i].toString().toLowerCase().trim();

      // Calculate similarity score
      double score = calculateSimilarity(target, header);

      // Also check for partial matches (contains)
      if (header.contains(target) || target.contains(header)) {
        score =
            (score + 0.8).clamp(0.0, 1.0); // Boost score for partial matches
      }

      if (score > bestScore && score >= threshold) {
        bestScore = score;
        bestMatchIndex = i;
      }
    }

    return bestMatchIndex >= 0 ? bestMatchIndex : null;
  }

  int? findBestRowMatch(List<List<dynamic>> table, String targetRow) {
    String target = targetRow.toLowerCase().trim();
    int bestMatchIndex = -1;
    double bestScore = 0.0;
    double threshold = 0.3; // Minimum similarity threshold

    for (int i = 1; i < table.length; i++) {
      String firstCell = table[i][0].toString().toLowerCase().trim();

      // Calculate similarity score
      double score = calculateSimilarity(target, firstCell);

      // Also check for partial matches (contains)
      if (firstCell.contains(target) || target.contains(firstCell)) {
        score =
            (score + 0.8).clamp(0.0, 1.0); // Boost score for partial matches
      }

      if (score > bestScore && score >= threshold) {
        bestScore = score;
        bestMatchIndex = i;
      }
    }

    return bestMatchIndex >= 0 ? bestMatchIndex : null;
  }

  double calculateSimilarity(String s1, String s2) {
    // Remove common words and special characters for better matching
    String clean1 = _cleanStringForMatching(s1);
    String clean2 = _cleanStringForMatching(s2);

    // Use Levenshtein distance for similarity calculation
    int distance = _levenshteinDistance(clean1, clean2);
    int maxLength =
        [clean1.length, clean2.length].reduce((a, b) => a > b ? a : b);

    if (maxLength == 0) return 1.0;

    return 1.0 - (distance / maxLength);
  }

  String _cleanStringForMatching(String input) {
    // Remove common words, numbers in parentheses, and special characters
    return input
        .replaceAll(RegExp(r'\([^)]*\)'), '') // Remove content in parentheses
        .replaceAll(
            RegExp(r'[^\w\s]'), ' ') // Replace special chars with spaces
        .replaceAll(
            RegExp(
                r'\b(the|of|in|at|for|and|or|mg|ml|μl|μg|μM|mM|g|l|kg|°C|°F)\b'),
            ' ') // Remove common words
        .replaceAll(
            RegExp(r'\s+'), ' ') // Replace multiple spaces with single space
        .trim();
  }

  int _levenshteinDistance(String s1, String s2) {
    if (s1.isEmpty) return s2.length;
    if (s2.isEmpty) return s1.length;

    List<List<int>> matrix = List.generate(
      s1.length + 1,
      (i) => List.generate(s2.length + 1, (j) => 0),
    );

    for (int i = 0; i <= s1.length; i++) {
      matrix[i][0] = i;
    }

    for (int j = 0; j <= s2.length; j++) {
      matrix[0][j] = j;
    }

    for (int i = 1; i <= s1.length; i++) {
      for (int j = 1; j <= s2.length; j++) {
        int cost = s1[i - 1] == s2[j - 1] ? 0 : 1;
        matrix[i][j] = [
          matrix[i - 1][j] + 1, // deletion
          matrix[i][j - 1] + 1, // insertion
          matrix[i - 1][j - 1] + cost // substitution
        ].reduce((a, b) => a < b ? a : b);
      }
    }

    return matrix[s1.length][s2.length];
  }

  Future<bool> moveToCellAndChangeValue(
      int targetCellIndex, String newValue) async {
    // Check if the table is in read mode
    if (tableController.tableMode == TableMode.readMode) {
      speakTTS("Sorry, the table is in read mode. You cannot edit any cells.");
      print("DEBUG: Table is in read mode");
      return false;
    }

    // Check if the target cell is a filling cell
    if (!tableController.fillingCells.contains(targetCellIndex)) {
      speakTTS(
          "Sorry, that cell is not editable. Please select a different cell.");
      return false;
    }

    // First, move the current cell to the target location
    tableController.selectCell(targetCellIndex);

    // Add a small delay to allow the UI to update and show the cell selection
    await Future.delayed(Duration(milliseconds: 500));

    // Then change the value at the target cell
    await tableController.changeCellValue(newValue);
    return true;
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
          "smartChangeValue": "change the [column] of [row] to [value]", "update the [column] of [row] to [value]", "set the [column] of [row] to [value]", "modify the [column] of [row] to [value]". //PUT THE ENTIRE COMMAND IN {changeValueEntity} (E.G. "change the quantity of excipient 3 to 80 mg")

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
