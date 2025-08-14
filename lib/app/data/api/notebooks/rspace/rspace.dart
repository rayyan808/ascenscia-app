import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:ascenscia/app/data/api/notebooks/rspace/helper.dart';
import 'package:ascenscia/app/utilities/regex_parsers.dart';
import 'package:ascenscia/main.dart';
import 'package:html/dom.dart';
import 'package:html/parser.dart' show parse;
import 'package:html/parser.dart';

import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/app_errors.dart';
import 'package:ascenscia/app/data/api/notebooks/notebook_interface.dart';
import 'package:ascenscia/app/data/api/notebooks/rspace/constants.dart';
import 'package:ascenscia/app/data/models/experiment_collection.dart';
import 'package:ascenscia/app/data/models/note_model.dart';
import 'package:ascenscia/app/data/models/protocol_step_model.dart';
import 'package:ascenscia/app/data/models/table_model.dart';
import 'package:ascenscia/app/services/elementa_service.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notes_service.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/timeline_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:sprintf/sprintf.dart';

import '../../../models/experiment_model.dart';
import '../../../models/protocol_model.dart';
import '../../../models/sample_model.dart';

class TableDataResult {
  final List<List<String>> data;
  final List<MergedCellInfo> mergedCells;

  TableDataResult({
    required this.data,
    required this.mergedCells,
  });
}

class RSpace implements NotebookInterface {
  NotificationService notificationService = getIt<NotificationService>();
  /*=================== NOTEBOOK OVERRIDES =================*/
  int tableCount = 0;
  List<int> photoIDs = [];
  @override
  late dynamic token;
  @override
  ExperimentCollection? experimentCollection;
  @override
  int currentPage = 0;
  @override
  late String experimentQuery = rootURL + 'documents';
  @override
  late NetworkService networkService;
  @override
  late ElementaService elementaService;
  @override
  late TimelineService timelineService;
  /*======== NOTE MANAGEMENT ======*/
  @override
  late NotesService notesService;
  List<NoteModel> get notes => notesService.notes;
  StreamController<NoteModel> controller =
      StreamController<NoteModel>.broadcast();
  /*==============================*/
  @override
  late String rootURL;

  Future<bool> authenticate() async {
    try {
      print("Requesting to ${rootURL} ${RSpaceAPI.whoAmI}");
      var statusResponse = await networkService.get(
          sprintf(rootURL + RSpaceAPI.whoAmI, []),
          headers: {'apiKey': token});
      if (statusResponse.statusCode != 200) {
        print(statusResponse.data);
        reportEvent("AUTHORIZATION FAILED", {'api': 'RSpace'});
        return false;
      }
    } catch (e) {
      return false;
    }
    return true;
  }

  @override
  Future<ExperimentCollection> getExperiments([String? identifier]) async {
    var endpoint = sprintf(rootURL + RSpaceAPI.experiments, [currentPage]);
    print("[RSpace Interface] Requesting to $endpoint");
    var response =
        await networkService.get(endpoint, headers: {'apiKey': token});
    if (response.statusCode == 401) {
      return (await authenticate()
          ? getExperiments()
          : throw ELNSessionExpired());
    }
    if (experimentCollection == null) {
      experimentCollection = ExperimentCollection.fromRSpaceJson(response.data);
    } else {
      experimentCollection!
          .addPage(ExperimentCollection.fromRSpaceJson(response.data).data);
    }
    return experimentCollection!;
  }

  @override
  Future<ExperimentCollection> searchExperiments(String query) async {
    var response = await networkService.get(
        sprintf(rootURL + RSpaceAPI.search, [query]),
        headers: {'apiKey': token});
    if (response.statusCode == 401) {
      return (await authenticate()
          ? getExperiments()
          : throw ELNSessionExpired());
    }
    experimentCollection = ExperimentCollection.fromRSpaceJson(response.data);
    return experimentCollection!;
  }

  @override
  Future<List<ProtocolModel>> getProtocols(
      ExperimentModel experimentModel) async {
    // Reset protocols
    experimentModel.protocols = [];
    dynamic experimentID = experimentModel.experimentID;
    List<ProtocolModel> protocolList = [];
    var x;
    bool containsArrows = false;
    bool containsExit = false;
    try {
      x = await networkService.get(
          sprintf(rootURL + RSpaceAPI.experiment, [experimentID]),
          headers: {'apiKey': token});
    } catch (e) {
      if (e is DioException) {
        String message = "Error getting this RSpace protocol";
        if (e.response!.data["message"] ==
            "failed to lazily initialize a collection of role: com.researchspace.model.inventory.Container.barcodes, could not initialize proxy - no Session") {
          message =
              "This error occurs when you load samples in to your experiment that are on your workbench. Currently we are working together with RSpace for a solution! In the meantime, please remove the samples from this experiment in order to load it.";
        }
        throw ELNProtocolException(message);
      } else {
        throw e;
      }
    }
    // Find the right fields that contain the 'protocol step' title, and convert them in to protocol steps
    var sections = x.data['fields'];

    if (sections[0]['name'] == 'Data') {
      //There is only one section
      // Parse the HTML content
      Document document = parse(sections[0]['content']);

      List<String> localSections = [];
      StringBuffer currentSection = StringBuffer();
      bool collecting = false;

      // Function to add the current section to the list if it's not empty
      void addCurrentSection() {
        if (currentSection.isNotEmpty) {
          localSections.add(currentSection.toString());
          currentSection = StringBuffer();
        }
      }

      // Traverse the document and process elements
      for (Element element in document.body!.children) {
        if (element.text.contains('⇒')) {
          if (collecting) {
            addCurrentSection(); // Start a new section
            containsArrows = true;
          }
          collecting = true; // Start collecting elements
        }
        if (element.text.contains('⊗')) {
          containsExit = true;
          addCurrentSection(); // End the current section
          collecting = false; // Stop collecting elements
        }
        if (collecting) {
          currentSection
              .write(element.outerHtml); // Add element to the current section
        }
      }

      List<ProtocolStepModel> protocolSteps;
      bool properlyFormatted = true;

      if (containsExit && containsArrows) {
        debugPrint("[RSPACE] Protocol properly formatted, analyzing steps");
        protocolSteps = analyzeSections(localSections);
      } else {
        debugPrint(
            "[RSPACE] Protocol not properly formatted, using entire string");
        protocolSteps = [
          ProtocolStepModel(textContent: document.body!.text.toString())
        ];
        properlyFormatted = false;
      }

      if (protocolSteps.isNotEmpty) {
        dynamic protocolMeta = {"id": sections[0]['id'], "sectionNumber": 1};
        var z = new ProtocolModel(
            name: sections[0]['name'] ?? "Untitled",
            descriptions: protocolSteps,
            containerID: protocolMeta);
        if (!properlyFormatted) {
          z.hasCorrectProtocolStructure = false;
        }
        protocolList.add(z);
      }
    } else {
      int sectionNumber = 0;
      for (var section in sections) {
        sectionNumber++;
        var localSections = sectionContainsProperlyFormattedProtocol(section);
        if (localSections.isNotEmpty) {
          dynamic protocolMeta = {
            "id": section['id'],
            "sectionNumber": sectionNumber
          };
          List<ProtocolStepModel> protocolSteps;
          protocolSteps = analyzeSections(localSections);
          if (protocolSteps.isNotEmpty) {
            var z = new ProtocolModel(
                name: section['name'],
                descriptions: protocolSteps,
                containerID: protocolMeta);
            z.hasCorrectProtocolStructure = true;
            protocolList.add(z);
          }
        }
      }
    }
    if (protocolList.isEmpty) {
      var protocolModel = new ProtocolModel(descriptions: [
        new ProtocolStepModel(textContent: "NO PROTOCOL FOUND")
      ]);
      protocolList.add(protocolModel);
    }
    for (int index = 0; index < protocolList.length; index++) {
      assignProtocolnumbersToTables(protocolList[index], index);
    }
    return protocolList;
  }

  assignProtocolnumbersToTables(ProtocolModel protocolModel, int index) {
    try {
      protocolModel.descriptions.forEach((step) {
        if (step.tableData != null) {
          // found table, assigning protocolnumber
          step.tableData!.protocolNumber = index;
        }
      });
    } catch (e) {
      print(e);
    }
  }

  List<ProtocolStepModel> analyzeSections(List<String> sections) {
    List<ProtocolStepModel> protocolSteps = [];
    int tableCount = 0; // Ensure this is initialized properly
    RegExp regex = RegExp(r'<in>(.*?)<\/in>'); // find changable values

    for (String section in sections) {
      Document sectionDocument = parse(section);
      StringBuffer stepText = StringBuffer(); // Accumulate text content
      ProtocolStepModel protocolStep = ProtocolStepModel(textContent: "");

      // Extract text content and handle tables
      for (Element element in sectionDocument.body!.children) {
        // check for input elements
        // Find all <in> elements and extract their text
        List<String> inValues = regex
            .allMatches(
                element.text.replaceAll("&lt;", "<").replaceAll("&gt;", ">"))
            .map((match) => match.group(1) ?? "")
            .toList();
        if (inValues.isNotEmpty) {
          protocolStep.changeValue = inValues[0];
        }
        if (element.localName == 'table') {
          // Handle tables
          tableCount++;
          var tableDataResult = getTableData(element);
          protocolStep.tableData = TableModel(
            matrix: tableDataResult.data,
            name: 'Protocol Step Table $tableCount',
            isReadOnly: false,
            numberOfColumns: tableDataResult.data[0].length,
            numberOfRows: tableDataResult.data.length,
            serverState: TableModelServerState.unsent,
          );

          // Store merged cell information in the table model for later reconstruction
          // We'll need to extend TableModel to store this information
          // For now, we'll store it as a custom property
          protocolStep.tableData!.mergedCells = tableDataResult.mergedCells;
        } else {
          // Skip spans with color #e03e2d (Ascenscia step notes)
          if (element.innerHtml.contains('Ascenscia step note') ||
              element.innerHtml.contains('Ascenscia General')) {
            continue;
          }

          // Continue with the rest of the text
          // If it's a paragraph or any other content, process it
          if (element.text.isNotEmpty) {
            // Clean up any unwanted symbols and trim whitespace
            String cleanedText =
                element.text.replaceAll('⇒', '').replaceAll('⊗', '').trim();
            if (cleanedText.isNotEmpty) {
              stepText.writeln(
                  cleanedText); // Append the cleaned text to the StringBuffer
            }
          }
        }
      }
      // Assign the accumulated step text to the ProtocolStepModel
      protocolStep.textContent = stepText.toString();
      // Check for timers
      var timerList = RegexParsers().extractTimerStrings(stepText.toString());
      if (timerList.isNotEmpty) {
        print(timerList[0]);
        List<int>? timerTimes =
            RegexParsers().parseTimeStringToList(timerList[0]);
        protocolStep.timer = timerTimes;
      }
      protocolSteps.add(protocolStep);
    }
    return protocolSteps;
  }

  TableDataResult getTableData(Element element) {
    if (element.localName == 'table') {
      final rows = element.querySelectorAll('tr');
      List<List<String>> tableData = [];
      List<MergedCellInfo> mergedCells = [];

      // Calculate the maximum number of columns needed
      int maxColumns = 0;
      for (final row in rows) {
        final cells = row.querySelectorAll('th, td');
        int rowColumns = 0;
        for (final cell in cells) {
          int colspan = int.tryParse(cell.attributes['colspan'] ?? '1') ?? 1;
          rowColumns += colspan;
        }
        if (rowColumns > maxColumns) {
          maxColumns = rowColumns;
        }
      }

      // Initialize table data
      for (int i = 0; i < rows.length; i++) {
        tableData.add(List.filled(maxColumns, ''));
      }

      // Track which positions are occupied by rowspan cells from previous rows
      List<List<bool>> occupiedByRowspan =
          List.generate(rows.length, (i) => List.filled(maxColumns, false));

      // Process each row
      for (int rowIndex = 0; rowIndex < rows.length; rowIndex++) {
        final row = rows[rowIndex];
        final cells = row.querySelectorAll('th, td');
        int currentCol = 0;

        for (int cellIndex = 0; cellIndex < cells.length; cellIndex++) {
          final cell = cells[cellIndex];
          final cellText = cell.text.trim();
          final isHeader = cell.localName == 'th';

          int colspan = int.tryParse(cell.attributes['colspan'] ?? '1') ?? 1;
          int rowspan = int.tryParse(cell.attributes['rowspan'] ?? '1') ?? 1;

          // Skip positions that are occupied by rowspan cells from previous rows
          while (currentCol < maxColumns &&
              occupiedByRowspan[rowIndex][currentCol]) {
            currentCol++;
          }

          if (currentCol >= maxColumns) break;

          // Store merged cell info if needed
          if (colspan > 1 || rowspan > 1) {
            mergedCells.add(MergedCellInfo(
              row: rowIndex,
              col: currentCol,
              rowspan: rowspan,
              colspan: colspan,
              value: cellText,
              isHeader: isHeader,
            ));
          }

          // Fill the cell data
          for (int r = 0; r < rowspan; r++) {
            for (int c = 0; c < colspan; c++) {
              int targetRow = rowIndex + r;
              int targetCol = currentCol + c;

              if (targetRow < rows.length && targetCol < maxColumns) {
                tableData[targetRow][targetCol] = cellText;

                // Mark positions as occupied by rowspan (except for the first row of the cell)
                if (r > 0) {
                  occupiedByRowspan[targetRow][targetCol] = true;
                }
              }
            }
          }

          currentCol += colspan;
        }
      }

      return TableDataResult(data: tableData, mergedCells: mergedCells);
    } else {
      return TableDataResult(data: [], mergedCells: []);
    }
  }

  // Categorize subprotocol stepnumbers
  List<List<String>> categorizeSteps(List<String> steps) {
    List<List<String>> subprotocolSteps = [];
    for (String step in steps) {
      RegExpMatch? match = RegExp(r"Subprotocol (\d+)").firstMatch(step);
      if (match != null && match.groupCount >= 1) {
        int subprotocolNumber = int.parse(match.group(1)!);
        if (subprotocolSteps.length < subprotocolNumber) {
          for (int i = subprotocolSteps.length; i < subprotocolNumber; i++) {
            subprotocolSteps.add([]);
          }
        }
        subprotocolSteps[subprotocolNumber - 1].add(step);
      }
    }
    return subprotocolSteps;
  }

  // Check if section is properly formatted

  @override
  Future<String> getOriginalProtocol(ExperimentModel model) async {
    return "";
  }

  @override
  Future<List<String>> getCustomSections(ExperimentModel model) async {
    return [];
  }

  @override
  Future<List<SampleModel>> getSamples(ExperimentModel model) async {
    var experimentID = model.experimentID;
    var position = "";
    var result = await networkService.get(
        sprintf(rootURL.substring(0, rootURL.length - 3) + RSpaceAPI.samples,
            [experimentID]),
        headers: {
          'apiKey': token
        }); //@TODO: LIRRY: Magic number code smell, why is this here?
    List<SampleModel> samples = [];
    // CHECK IF THERE IS NO SAMPLE SECTION
    if (result.data.toString() == '[]') {
      debugPrint('No sample section found!');
      return [];
    } else {
      // CHECK IF SAMPLE SECTION EXISTS BUT IS EMPTY
      if (result.data[0]['materials'] != null) {
        result.data[0]['materials'].forEach((sample) async {
          // CHECK IF THERE IS NESTED CONTAINERS
          if (sample['invRec']['parentContainers'][0]['parentContainers']
                  .toString() !=
              '[]') {
            debugPrint("This sample has a nested parent container");
            var name = sample['invRec']['name'];
            var location = sample['invRec']['parentContainers'][0]
                ['parentContainers'][0]['name'];
            var locationDrawer =
                sample['invRec']['parentContainers'][0]['name'];

            // CHECK IF THE CTYPE IS A GRID, SO WE CAN GET A POSITION
            if (sample['invRec']['parentContainers'][0]['cType'] == "GRID") {
              debugPrint('Found a grid in the nested container');
              var columnPosition = sample['invRec']['parentLocation']['coordX'];
              var rowPosition = sample['invRec']['parentLocation']['coordY'];
              position = "Column $columnPosition, Row $rowPosition";
            }
            SampleModel sampleModel = new SampleModel(
                name: name,
                location: location,
                locationDrawer: locationDrawer,
                locationBox: position);
            samples.add(sampleModel);
          } else {
            var name = sample['invRec']['name'];
            var location = sample['invRec']['parentContainers'][0]['name'];

            // CHECK IF THE CTYPE IS A GRID, SO WE CAN GET A POSITION
            if (sample['invRec']['parentContainers'][0]['cType'] == "GRID") {
              debugPrint('Found a grid in the single container');
              var columnPosition = sample['invRec']['parentLocation']['coordX'];
              var rowPosition = sample['invRec']['parentLocation']['coordY'];
              position = "Column $columnPosition, Row $rowPosition";
            }
            SampleModel sampleModel = new SampleModel(
                name: name, location: location, locationBox: position);
            samples.add(sampleModel);
          }
        });
        return samples;
      }
      debugPrint('No samples found in sample section!');
      return [];
    }
  }

  @override
  Future<List<TableModel>> getTables(ExperimentModel model) async {
    return [];
  }

  int checkLengthNotesRSpace() {
    var count = 0;
    if (photoIDs.isNotEmpty) {
      count = 1;
    }
    for (var note in notes) {
      if (note.isUnsentTextNote()) {
        count++;
      }
    }
    if (count == 0) debugPrint("No text notes found!");
    return count;
  }

  Future<bool> sendTableToServer(
      ExperimentModel experimentModel, TableModel tableModel) async {
    try {
      // Get the complete HTML
      var response = await networkService.get(
          sprintf(
              rootURL + RSpaceAPI.experiment, [experimentModel.experimentID]),
          headers: {'apiKey': token});
      if (response.statusCode != 200) {
        return false;
      }
      // Extract and print table number
      int tableNumber = _getTableNumber(tableModel);
      var sections = response.data['fields'];
      var id = experimentModel
          .protocols[tableModel.protocolNumber!].containerID['id'];
      var sectionNumber = experimentModel
          .protocols[tableModel.protocolNumber!].containerID['sectionNumber'];
      // Parse the HTML content
      Document document = parse(sections[sectionNumber - 1]['content']);
      document = _updateTableInDocument(document, tableModel, tableNumber);

      // Convert the updated document back to HTML
      String updatedHtml = document.outerHtml;
      // MAKE A NEW MAPPING
      var newSectionMapping = new Map();
      newSectionMapping['id'] = id.toString();
      newSectionMapping['content'] = updatedHtml;

      // Send the updated HTML back to the server
      var success =
          await uploadNotes(experimentModel.experimentID, [newSectionMapping]);
      return success;
    } catch (e) {
      print('Error: $e');
      return false;
    }
  }

  int _getTableNumber(TableModel tableModel) {
    print(tableModel.name);
    return int.parse(tableModel.name[tableModel.name.length - 1]);
  }

  Document _updateTableInDocument(
      Document document, TableModel tableModel, int tableNumber) {
    int tableIndex = 0;
    for (Element element in document.body!.children) {
      if (element.localName == 'table') {
        if (tableIndex == tableNumber - 1) {
          // Update the table as needed
          Element newTable = generateHtmlTable(
              tableModel.matrix.expand((element) => element).toList(),
              tableModel.numberOfColumns,
              tableModel.changedCells,
              tableModel.mergedCells);
          element.replaceWith(newTable);
        }
        tableIndex++;
      }
    }
    return document;
  }

  Element generateHtmlTable(List<dynamic> data, int columns,
      List<int> highlightIndexes, List<MergedCellInfo>? mergedCells) {
    Element table = Element.tag('table');

    // Create a 2D grid to track which cells are part of merged cells
    int rows = (data.length / columns).ceil();
    List<List<bool>> isMergedCell =
        List.generate(rows, (i) => List.filled(columns, false));

    // Mark cells that are part of merged cells
    if (mergedCells != null) {
      for (var mergedCell in mergedCells) {
        for (int r = mergedCell.row;
            r < mergedCell.row + mergedCell.rowspan;
            r++) {
          for (int c = mergedCell.col;
              c < mergedCell.col + mergedCell.colspan;
              c++) {
            if (r < rows && c < columns) {
              isMergedCell[r][c] = true;
            }
          }
        }
      }
    }

    // Generate the table with merged cells
    for (int rowIndex = 0; rowIndex < rows; rowIndex++) {
      Element row = Element.tag('tr');

      for (int colIndex = 0; colIndex < columns; colIndex++) {
        // Skip if this cell is part of a merged cell that starts elsewhere
        if (isMergedCell[rowIndex][colIndex]) {
          // Check if this is the starting position of a merged cell
          bool isStartOfMergedCell = false;
          MergedCellInfo? currentMergedCell;

          if (mergedCells != null) {
            for (var mergedCell in mergedCells) {
              if (mergedCell.row == rowIndex && mergedCell.col == colIndex) {
                isStartOfMergedCell = true;
                currentMergedCell = mergedCell;
                break;
              }
            }
          }

          if (!isStartOfMergedCell) {
            continue; // Skip this cell as it's part of a merged cell
          }

          // Create the merged cell
          Element cell;
          if (currentMergedCell!.isHeader) {
            cell = Element.tag('th');
          } else {
            cell = Element.tag('td');
          }

          cell.text = currentMergedCell.value;

          // Add colspan and rowspan attributes
          if (currentMergedCell.colspan > 1) {
            cell.attributes['colspan'] = currentMergedCell.colspan.toString();
          }
          if (currentMergedCell.rowspan > 1) {
            cell.attributes['rowspan'] = currentMergedCell.rowspan.toString();
          }

          // Add styling
          cell.attributes['style'] = 'border: 1px solid black;';

          // Check if this cell was changed
          int cellIndex = rowIndex * columns + colIndex;
          if (highlightIndexes.contains(cellIndex)) {
            cell.attributes['style'] =
                'background-color: yellow; border: 1px solid black;';
          }

          row.append(cell);
        } else {
          // Regular cell
          int cellIndex = rowIndex * columns + colIndex;
          if (cellIndex < data.length) {
            Element cell;
            if (rowIndex == 0) {
              cell = Element.tag('th');
            } else {
              cell = Element.tag('td');
            }

            cell.text = data[cellIndex].toString();
            cell.attributes['style'] = 'border: 1px solid black;';

            if (highlightIndexes.contains(cellIndex)) {
              cell.attributes['style'] =
                  'background-color: yellow; border: 1px solid black;';
            }

            row.append(cell);
          }
        }
      }

      table.append(row);
    }

    return table;
  }

  List<List<String>> createListOfLists(List<dynamic> singleList, int columns) {
    if (columns <= 0) {
      throw ArgumentError("Number of columns must be greater than zero");
    }
    List<List<String>> listOfLists = [];
    int rows = (singleList.length ~/ columns);

    for (int i = 0; i < rows; i++) {
      List<String> row = [];
      for (int j = 0; j < columns; j++) {
        int index = i * columns + j;
        if (index < singleList.length) {
          row.add(singleList[index].toString());
        }
      }
      listOfLists.add(row);
    }
    return listOfLists;
  }

  Future<bool> sendPhotoNotes() async {
    bool anySuccess = false; // Track if at least one upload succeeds
    try {
      var unsentPhotoNotes = notes.where((note) =>
          note.serverState != NoteModelServerState.sent && note.isImage);

      for (var note in unsentPhotoNotes) {
        try {
          int imageID = await uploadImageNote(note);
          if (imageID != -1) {
            photoIDs.add(imageID);
            anySuccess = true; // Mark that at least one upload was successful
            note.serverState = NoteModelServerState.sent;
            controller.add(note);
          } else {
            note.serverState = NoteModelServerState.failed;
          }
        } catch (e) {
          print("Error uploading note: $e");
          note.serverState = NoteModelServerState.failed;
        }
      }
    } on PlatformException catch (ex) {
      print("PlatformException: ${ex.message}");
    }

    return anySuccess; // Return true if at least one note was successfully uploaded
  }

  dynamic getOriginalSections(dynamic experimentID) async {
    try {
      return await networkService.get(
          sprintf(rootURL + RSpaceAPI.experiment, [experimentID]),
          headers: {'apiKey': token});
    } catch (e) {
      if (e is DioException) {
        String message = "Error getting this RSpace protocol";
        if (e.response!.data["message"] ==
            "failed to lazily initialize a collection of role: com.researchspace.model.inventory.Container.barcodes, could not initialize proxy - no Session") {
          message =
              "This error occurs when you load samples in to your experiment that are on your workbench. Currently we are working together with RSpace for a solution! In the meantime, please remove the samples from this experiment in order to load it.";
        }
        throw ELNProtocolException(message);
      } else {
        throw e;
      }
    }
  }

  Future<bool> syncProtocolsWithServer(ExperimentModel experimentModel) async {
    dynamic experimentID = experimentModel.experimentID;
    String finalContent = "";
    List<Map> finalList = [];
    var originalSections = await getOriginalSections(experimentID);
    for (int i = 0; i < experimentModel.protocols.length; i++) {
      bool isProtocolStructureCorrect =
          experimentModel.protocols[i].hasCorrectProtocolStructure;

      if (isProtocolStructureCorrect) {
        finalContent = getFinalContentFromExperimentModelSync(
            originalSections, experimentModel, i);
      } else {
        finalContent = getFinalContent(originalSections);
      }

      var newSectionMapping = new Map();
      newSectionMapping['id'] =
          experimentModel.protocols[i].containerID['id'].toString();
      newSectionMapping['content'] = finalContent;
      finalList.add({
        'id': newSectionMapping['id'],
        'content': newSectionMapping['content']
      });
    }
    try {
      var uploaded = await uploadNotes(experimentID, finalList);
      if (!uploaded) {
        print("[RSpace] Failed syncing protocol");
        return false;
      }
    } catch (e) {
      print("[RSpace] Failed syncing protocol");
      print(e);
      return false;
    }
    return true;
  }

  Future<bool> sendNotesToServer(ExperimentModel experimentModel) async {
    dynamic experimentID = experimentModel.experimentID;
    String finalContent = "";
    List<Map> finalList = [];

    await sendPhotoNotes();
    var originalSection = await getOriginalSections(experimentID);
    if (checkLengthNotesRSpace() == 0) return false;

    for (int i = 0; i < experimentModel.protocols.length; i++) {
      bool isProtocolStructureCorrect =
          experimentModel.protocols[i].hasCorrectProtocolStructure;

      if (isProtocolStructureCorrect) {
        finalContent = getFinalContentFromExperimentModel(
            originalSection, experimentModel, i);
      } else {
        finalContent = getFinalContent(originalSection);
      }

      var newSectionMapping = new Map();
      newSectionMapping['id'] =
          experimentModel.protocols[i].containerID['id'].toString();
      newSectionMapping['content'] = finalContent;
      finalList.add({
        'id': newSectionMapping['id'],
        'content': newSectionMapping['content']
      });
    }

    try {
      var uploaded = await uploadNotes(experimentID, finalList);
      if (!uploaded) {
        photoIDs = [];
        return false;
      }
      for (var note in notes) {
        if (note.serverState == NoteModelServerState.editedNotSent) {
          note.serverState = NoteModelServerState.editedSent;
        } else {
          if (!note.isImage) {
            note.serverState = NoteModelServerState.sent;
          }
        }
        controller.add(note);
      }
    } catch (e) {
      print("[RSpace] Failed sending notes");
      print(e);
      photoIDs = [];
      for (var note in notes) {
        if (!note.isImage) {
          note.serverState = NoteModelServerState.failed;
          controller.add(note);
        }
      }
      return false;
    }
    photoIDs = [];
    return true;
  }

  Future<bool> uploadNotes(experimentID, updateNotes) async {
    var response = await networkService.put(
        sprintf(rootURL + 'documents/%s', [experimentID]),
        body: {"fields": updateNotes},
        headers: {'apiKey': token, 'Content-type': 'application/json'});
    print(response);
    return true;
  }

  Future<int> uploadImageNote(NoteModel note) async {
    try {
      var response = await networkService.postMultiPart(
          sprintf(rootURL + RSpaceAPI.images, []),
          note.audioFile,
          note.imageCaption,
          headers: {'apiKey': token});
      if (response.statusCode == 201) {
        return response.data['id'];
      } else {
        print("UPLOAD NOTE ERROR: ${response.statusMessage}");
        return -1;
      }
    } catch (e) {
      print(e);
      return -1;
    }
  }

  @override
  void initialize(TimelineService t, NetworkService x, ElementaService y,
      NotesService z, String root, String accessToken,
      [args]) {
    timelineService = t;
    networkService = x;
    elementaService = y;
    notesService = z;
    rootURL = root;
    token = accessToken;
  }

  @override
  void reportEvent(String eventName, Map<String, dynamic> params) {
    params.addAll({'api': 'RSpace'});
    elementaService.createEvent(eventName, params);
  }

  @override
  Future<void> setQueryParameters(Map<dynamic, String> params) async {
    debugPrint("[RSPACE] setQueryParameters not implemented");
    return;
  }

  @override
  void resetPageData() {
    currentPage = 0;
    experimentCollection?.data = [];
  }

  int checkLengthGeneralNotes() {
    var count = 0;
    for (var note in notes) {
      if (note.isStepNote == false && note.isUnsentTextNote()) {
        count++;
      }
    }
    return count;
  }

  @override
  void refreshPageData() {
    return;
  }
}
