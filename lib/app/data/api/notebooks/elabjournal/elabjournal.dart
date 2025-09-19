import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/app_errors.dart';
import 'package:ascenscia/app/data/api/notebooks/elabjournal/constants.dart';
import 'package:ascenscia/app/data/api/notebooks/notebook_interface.dart';
import 'package:ascenscia/app/data/models/experiment_collection.dart';
import 'package:ascenscia/app/data/models/experiment_model.dart';
import 'package:ascenscia/app/data/models/note_model.dart';
import 'package:ascenscia/app/data/models/protocol_step_model.dart';
import 'package:ascenscia/app/data/models/table_model.dart';
import 'package:ascenscia/app/services/elementa_service.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notes_service.dart';
import 'package:ascenscia/app/services/timeline_service.dart';
import 'package:ascenscia/app/utilities/regex_parsers.dart';
import 'package:dio/dio.dart';
import 'package:excel/excel.dart';
import 'package:ascenscia/app/utilities/excel_formula_evaluator.dart';
import 'package:html/dom.dart';
import 'package:html/parser.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:sprintf/sprintf.dart';

import '../../../models/protocol_model.dart';
import '../../../models/sample_model.dart';
import '/app/app_config.dart';

class ElabJournal implements NotebookInterface {
  /*=================== NOTEBOOK OVERRIDES =================*/
  @override
  late dynamic token;
  @override
  ExperimentCollection? experimentCollection =
      ExperimentCollection.fromExperimentList([]);
  @override
  late TimelineService timelineService;
  @override
  late NetworkService networkService;
  @override
  late ElementaService elementaService;
  /*======== NOTE MANAGEMENT ======*/
  @override
  late NotesService notesService;
  List<NoteModel> get notes => notesService.notes;
  StreamController<NoteModel> controller =
      StreamController<NoteModel>.broadcast();
  /*==============================*/
  /*============ ELN Specific ============*/
  int currentPage = 0;
  Map<dynamic, String> groupRegister = {};
  Map<dynamic, String> projectRegister = {};
  Map<dynamic, String> studyRegister = {};
  dynamic currentProject; //Stringed Int
  dynamic currentGroup; //Stringed Int
  dynamic currentStudy;
  late String experimentQuery;
  @override
  late String rootURL;
  @override
  void initialize(TimelineService t, NetworkService x, ElementaService y,
      NotesService z, String root, String accessToken,
      [args]) {
    timelineService = t;
    networkService = x;
    notesService = z;
    rootURL = root;
    token = accessToken;
    elementaService = y;
  }

  /* ElabJournal provides no API status checking mechanism, so we use getGroups to validify */
  Future<bool> authenticate() async {
    int attempts = 0;
    while (attempts < 3) {
      try {
        var authed =
            await getGroups(); //ElabJournal provides no API status checking mechanism, so we use getGroups to validify
        return authed ? await getProjects() && await getStudies() : false;
      } catch (e) {
        attempts++;
        if (attempts >= 3) {
          //Any sort of throw after 3 attempts should cancel authentication process
          print(
              "Failed to authenticate after $attempts attempts. Logging event");
          print(e.toString());
          reportEvent("authentication_failure", {
            'token': "token",
            'error': e.toString(),
            'attempts': attempts,
          });
          return false;
        }
      }
    }
    return false;
  }

  /* Obtain and store the users available studies */
  Future<bool> getStudies() async {
    var query = rootURL + ElabJournalAPI.studies;

    if (currentProject != null) {
      query += sprintf("?projectID=%s", [currentProject]);
    }

    var res =
        (await networkService.get(query, headers: {'Authorization': token}));

    var studies = res.data;
    print("Refreshing studies using projectID $currentProject");
    print(query);
    studyRegister = {};
    for (var p in studies['data']) {
      studyRegister.addAll({p['studyID']: p['name']});
    }
    experimentCollection!.studies = studyRegister;
    return studyRegister.entries.length > 0;
  }

  /* Obtain and store the users available projects */
  Future<bool> getProjects() async {
    var projects = (await networkService.get(
            sprintf(rootURL + ElabJournalAPI.projects, []),
            headers: {'Authorization': token}))
        .data;
    projectRegister = {};
    for (var p in projects['data']) {
      projectRegister.addAll({p['projectID']: p['longName']});
    }
    experimentCollection!.projects = projectRegister;
    return projectRegister.entries.length > 0;
  }

  /* Obtain and Store the users available groups post-authentication */
  Future<bool> getGroups() async {
    var groups = await networkService.get(
        sprintf(rootURL + ElabJournalAPI.groups, []),
        headers: {'Authorization': token});
    if (groups.statusCode == 401) {
      reportEvent("AUTHORIZATION FAILED", {'api': 'ElabJournal'});
      return false;
    }
    groupRegister = {};
    for (var g in groups.data['data']) {
      groupRegister.addAll({g['groupID']: g['name']});
    }
    experimentCollection!.groups = groupRegister;
    return true;
  }

  /* Use experiment projectID to obtain project name */
  Future<dynamic> getProjectName(dynamic x) async {
    var projectResponse = await networkService.get(
        sprintf(rootURL + ElabJournalAPI.project, [x]),
        headers: {'Authorization': token});
    return projectResponse.data['data'][0]['longName'];
  }

  Future<dynamic> getActiveGroup() async {
    var activeResponse = (await networkService.get(
            sprintf(rootURL + ElabJournalAPI.activeGroups, []),
            headers: {'Authorization': token}))
        .data;
    return activeResponse['groupID'];
  }

  Future<bool> setActiveGroup(dynamic groupID) async {
    MapEntry<dynamic, String> group = groupID;
    print("ASSIGNING NEW ACTIVE GROUP AS ${group.key}");
    var activationResponse = (await networkService.put(
        sprintf(rootURL + ElabJournalAPI.activeGroups, []),
        body: group.key.toString(),
        headers: {'Authorization': token}));
    if (activationResponse.statusCode == 204) {
      print(
          "Assigned new group ID $groupID with response ${activationResponse.statusCode}");
      experimentCollection!.data = []; //Empty the previous search results
      await getProjects();
      await getStudies();
      return true;
    }
    return false;
  }

  /* Called by Home Controller when ElabJorunal API is active */
  Future<ExperimentCollection> getExperiments() async {
    Map<String, dynamic> collectionResponse;
    List<ExperimentModel> experimentList = [];
    buildQuery();
    var res1 = await networkService.get(sprintf(experimentQuery, [currentPage]),
        headers: {'Authorization': token});
    if (res1.statusCode == 401) {
      return (await authenticate()
          ? getExperiments()
          : throw ELNSessionExpired());
    }
    collectionResponse = res1.data;
    for (var v in collectionResponse['data']) {
      if (!experimentList
          .any((element) => element.experimentID == v['experimentID'])) {
        LoadingConfig.msg = "Experiment ${v['name']}";
        v['projectID'] = projectRegister[v['projectID']];
        v['studyID'] = studyRegister[v[
            'studyID']]; //Assign the study ID's name from register ///getGroupName(v['studyID']);
        ExperimentModel m = ExperimentModel.fromJson(v);
        if (groupRegister[m.groupID] == null) {
          // something wrong with experiment, ignoring that one
          continue;
        }
        m.groupName = groupRegister[m.groupID]!;
        experimentList.add(m);
      }
    }
    if (experimentCollection == null) {
      //First Page = 0
      experimentCollection =
          ExperimentCollection.fromExperimentList(experimentList);
    } else {
      print("Adding Page $currentPage to pre-existing Experiment Collection");
      experimentCollection!.addPage(
          ExperimentCollection.fromExperimentList(experimentList).data);
    }
    experimentCollection!.groups = groupRegister;
    experimentCollection!.projects = projectRegister;
    experimentCollection!.studies = studyRegister;
    return experimentCollection!;
  }

  /* DOESNT WORK, TODO */
  Future<ExperimentCollection> searchExperiments(String query) async {
    Map<String, dynamic> collectionResponse;
    List<ExperimentModel> experimentList = [];
    buildQuery();
    var res1 = await networkService.get(
        sprintf(rootURL + ElabJournalAPI.search, [currentPage, query]),
        headers: {'Authorization': token});
    if (res1.statusCode == 401) {
      return (await authenticate()
          ? getExperiments()
          : throw ELNSessionExpired());
    }
    collectionResponse = res1.data;
    for (var v in collectionResponse['data']) {
      if (!experimentList
          .any((element) => element.experimentID == v['experimentID'])) {
        LoadingConfig.msg = "Experiment ${v['name']}";
        v['projectID'] = projectRegister[v['projectID']];
        v['studyID'] = studyRegister[v[
            'studyID']]; //Assign the study ID's name from register ///getGroupName(v['studyID']);
        ExperimentModel m = ExperimentModel.fromJson(v);
        m.groupName = groupRegister[m.groupID]!;
        experimentList.add(m);
      }
    }

    experimentCollection =
        ExperimentCollection.fromExperimentList(experimentList);

    experimentCollection!.groups = groupRegister;
    experimentCollection!.projects = projectRegister;
    experimentCollection!.studies = studyRegister;
    return experimentCollection!;
  }

  @override
  Future<List<ProtocolModel>> getProtocols(
      ExperimentModel experimentModel) async {
    print(
        "[ELABJOURNAL] Getting all protocols for experiment ${experimentModel.experimentID}");
    //Reset the experiment models protocols and make new list
    experimentModel.protocols = [];
    List<ProtocolModel> protocolList = [];
    var response = await networkService.get(
        sprintf(
            rootURL + ElabJournalAPI.sections, [experimentModel.experimentID]),
        headers: {'Authorization': token});
    var sections = response.data["data"] as List;
    var protocolSections = sections.where((element) =>
        element['sectionType'] == "PROCEDURE" ||
        element['sectionHeader'].toString().startsWith("Ascenscia Protocol"));
    var listedProcs = protocolSections.toList();
    // sort protocols based on elab order
    listedProcs
        .sort((a, b) => (a['order'] as int).compareTo(b['order'] as int));

    // IF THERE ARE NO PROCEDURE OR ASCENSCIA PROTOCOL SECTIONS
    if (listedProcs.length == 0) {
      ProtocolModel y = ProtocolModel(
          descriptions: [ProtocolStepModel(textContent: "NO PROTOCOL FOUND")]);
      protocolList.add(y);
      return protocolList;
    }

    for (int index = 0; index < listedProcs.length; index++) {
      var element = listedProcs[index];
      var expJournalID = element["expJournalID"];
      var response = await networkService.get(
          sprintf(rootURL + ElabJournalAPI.sectionContent, [expJournalID]),
          headers: {'Authorization': token});

      if (response.data["contents"] != null) {
        // CHECK IF THE NAME WAS "ASCENSCIA PROTOCOL" -> ARROW SYSTEM
        if (element["sectionHeader"]
            .toString()
            .startsWith("Ascenscia Protocol")) {
          var contents = response.data["contents"]
              .replaceAll(
                  '&#9658;', '►') // Decode black right-pointing triangle
              .replaceAll('&#9830;', '♦')
              .replaceAll('&diams;', '♦'); // Decode black diamond
          List<ProtocolStepModel> protocolStepList =
              convertForArrows(contents, true, index);
          ProtocolModel y = ProtocolModel(descriptions: protocolStepList);
          var expName = element['sectionHeader'].toString().split("-");
          y.name = expName[1];
          y.containerID = response.data["contents"]; // ORIGINAL PROTOCOL HTML
          y.expJournalID = element['expJournalID'].toString();
          protocolList.add(y);
        } else {
          List<ProtocolStepModel> protocolStepList =
              await convert(response.data["contents"]);
          ProtocolModel y = ProtocolModel(descriptions: protocolStepList);
          y.name = element['sectionHeader'];
          y.expJournalID = element['expJournalID'].toString();
          protocolList.add(y);
        }
      }
    }
    return protocolList;
  }

  @override
  Future<List<SampleModel>> getSamples(ExperimentModel model) async {
    List<SampleModel> samples = [];
    try {
      var experimentID = model.experimentID;
      var response = await networkService.get(
          sprintf(rootURL + ElabJournalAPI.sections, [experimentID]),
          headers: {'Authorization': token});

      var sections = response.data["data"] as List;
      var sampleSections = sections
          .where((section) => section["sectionType"] == "SAMPLESIN")
          .toList();

      if (sampleSections.isEmpty) {
        return samples;
      }
      for (var section in sampleSections) {
        var expJournalID = section["expJournalID"];
        response = await networkService.get(
            sprintf(rootURL + ElabJournalAPI.samples, [expJournalID]),
            headers: {'Authorization': token});
        if (response.data != null) {
          var sampleData = List<dynamic>.from(response.data['data']);
          for (var data in sampleData) {
            try {
              var sampleResponse = await networkService.get(
                  sprintf(rootURL + ElabJournalAPI.samplesFromBarcodes,
                      [data['barcode']]),
                  headers: {'Authorization': token});
              if (sampleResponse.data != null &&
                  sampleResponse.data['data'] != null &&
                  sampleResponse.data['data'].isNotEmpty) {
                SampleModel sampleModel = SampleModel.fromElabJournalJSON(
                    sampleResponse.data['data'][0]);
                samples.add(sampleModel);
              }
            } catch (e) {
              print("Error fetching sample: $e");
            }
          }
        }
      }
    } catch (e) {
      throw ELNSamplesException(e.toString());
    }
    return samples;
  }

  @override
  Future<String> getOriginalProtocol(ExperimentModel model) async {
    print(
        "[ELAB JOURNAL] Getting original protocol for experiment ${model.experimentID}");
    //Reset the experiment models protocols
    String url = "";
    var response = await networkService.get(
        sprintf(rootURL + ElabJournalAPI.sections, [model.experimentID]),
        headers: {'Authorization': token});
    var sections = response.data["data"] as List;
    var protocolSections =
        sections.where((element) => element['sectionType'] == "PROCEDURE");
    var listedProcs = protocolSections.toList();
    if (listedProcs.length == 0) return "";
    for (int i = 0; i < protocolSections.length; i++) {
      var element = listedProcs[i];
      var expJournalID = element["expJournalID"];
      var response = await networkService.get(
          sprintf(rootURL + ElabJournalAPI.sectionContent, [expJournalID]),
          headers: {'Authorization': token});

      // CHECK FOR CALULATED VALUES AND GET ORIGINAL PROTOCOL FOR VALUES
      var checkIfContainsCalculatedValues = true;
      //response.data.toString().contains('protVar');
      if (checkIfContainsCalculatedValues) {
        print(
            'THIS EXPERIMENT HAS CALCULATED VALUES ${checkIfContainsCalculatedValues}');
        var protVersionID = response.data["meta"][0]['val'];
        print('prot version ID = $protVersionID');
        url = await getCalculatedValuesProtocol(protVersionID);
        return url;
      }
    }
    print('No calculated protocol found!');
    return "";
  }

  bool tableExistsCheck(String controlledName, List<dynamic> nameList) {
    final prefix = 'Ascenscia Excel: ';
    return nameList.any((nameEntry) =>
        nameEntry['sectionHeader'].toString().startsWith(prefix) &&
        nameEntry['sectionHeader'].toString().substring(prefix.length) ==
            controlledName);
  }

  Future<bool> _handCustomSections(List<dynamic> customSections,
      List<dynamic> excelSections, ExperimentModel experimentModel) async {
    for (var customSection in customSections) {
      try {
        var expJournalID = customSection['expJournalID'];
        var response = await networkService.get(
            sprintf(rootURL + ElabJournalAPI.getFiles, [expJournalID]),
            headers: {'Authorization': token});

        var files = response.data;

        if ((files['data'][0]['realName'] as String).endsWith('.xlsx')) {
          final request = http.Request(
              'GET',
              Uri.parse(sprintf(
                  rootURL + ElabJournalAPI.excelDownload, [expJournalID])));
          request.headers.addAll({
            'Authorization': token,
            'Accept':
                'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
          });

          final http.StreamedResponse response = await request.send();

          if (response.statusCode == 200) {
            // Save the file locally
            final directory = await getApplicationDocumentsDirectory();
            final filePath =
                '${directory.path}/${customSection['sectionHeader']}.xlsx';
            final file = File(filePath);

            // Save the response stream as a file
            final bytes = await response.stream.toBytes();
            await file.writeAsBytes(bytes, flush: true);

            bool tableExists = tableExistsCheck(
                customSection['sectionHeader'] as String, excelSections);

            if (!tableExists) {
              await createExcelofCustomSection(
                  experimentModel, customSection['sectionHeader'], file);
            }
          }
        }
      } catch (e) {
        print('Error: $e');
      }
    }
    return true;
  }

  Future<List<TableModel>> _handleExcelSections(
      List<dynamic> excelSections) async {
    List<TableModel> tableList = [];
    try {
      for (var excelSection in excelSections) {
        final request = http.Request(
            'GET',
            Uri.parse(sprintf(rootURL + ElabJournalAPI.excelDownload,
                [excelSection['expJournalID']])));
        request.headers.addAll({
          'Authorization': token,
          'Accept':
              'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        });

        final http.StreamedResponse response = await request.send();

        if (response.statusCode == 200) {
          // Save the file locally
          final directory = await getApplicationDocumentsDirectory();
          final filePath =
              '${directory.path}/${excelSection['sectionHeader']}.xlsx';
          final file = File(filePath);

          // Save the response stream as a file
          final bytes = await response.stream.toBytes();
          await file.writeAsBytes(bytes, flush: true);

          // Parse the Excel file
          final Uint8List excelBytes = await file.readAsBytes();
          final Excel excel = Excel.decodeBytes(excelBytes);
          final Sheet? sheet = excel.tables[excel.tables.keys.first];

          if (sheet != null) {
            final List<List<String>> rowedMatrix = [];
            final List<List<String>> cellTypeMatrix = []; // Stores cell types
            final List<List<String>> displayMatrix =
                []; // Stores display values

            for (var row in sheet.rows) {
              List<String> rowValues = [];
              List<String> rowTypes = []; // Store data types
              List<String> displayValues = []; // Store display values

              for (var cell in row) {
                final value = cell!.value;
                switch (value) {
                  case null:
                    rowValues.add('');
                    rowTypes.add('empty');
                    displayValues.add('');
                  case TextCellValue():
                    rowValues.add(value.value.toString());
                    rowTypes.add('text');
                    displayValues.add(value.value.toString());
                  case FormulaCellValue():
                    print('DEBUG: FormulaCellValue: ${value.formula}');
                    print('DEBUG: FormulaCellValue: ${value.toString()}');
                    rowValues.add(value.formula); // Keep original formula
                    rowTypes.add('formula');
                    // For now, add formula to display values - will be evaluated later
                    displayValues.add(value.formula);
                  case IntCellValue():
                    rowValues.add(value.value.toString());
                    rowTypes.add('int');
                    displayValues.add(value.value.toString());
                  case BoolCellValue():
                    rowValues.add(value.value ? 'true' : 'false');
                    rowTypes.add('bool');
                    displayValues.add(value.value ? 'true' : 'false');
                  case DoubleCellValue():
                    rowValues.add(value.value.toString());
                    rowTypes.add('double');
                    displayValues.add(value.value.toString());
                  case DateCellValue():
                    rowValues.add(value.asDateTimeLocal().toIso8601String());
                    rowTypes.add('date');
                    displayValues
                        .add(value.asDateTimeLocal().toIso8601String());
                  case TimeCellValue():
                    rowValues.add(value.asDuration().toString());
                    rowTypes.add('time');
                    displayValues.add(value.asDuration().toString());
                  case DateTimeCellValue():
                    rowValues.add(value.asDateTimeLocal().toIso8601String());
                    rowTypes.add('datetime');
                    displayValues
                        .add(value.asDateTimeLocal().toIso8601String());
                }
              }

              rowedMatrix.add(rowValues);
              cellTypeMatrix.add(rowTypes);
              displayMatrix.add(displayValues);
            }

            // Now evaluate formulas in the display matrix
            print('DEBUG: Starting formula evaluation in Excel loading');
            for (int i = 0; i < displayMatrix.length; i++) {
              for (int j = 0; j < displayMatrix[i].length; j++) {
                if (cellTypeMatrix[i][j] == 'formula') {
                  String originalFormula = displayMatrix[i][j];
                  print(
                      'DEBUG: Evaluating formula at [$i][$j]: $originalFormula');
                  String? calculatedValue =
                      ExcelFormulaEvaluator.evaluateFormula(
                          originalFormula, rowedMatrix);
                  print('DEBUG: Calculated value: $calculatedValue');
                  if (calculatedValue != null &&
                      calculatedValue != originalFormula) {
                    displayMatrix[i][j] = calculatedValue;
                    print(
                        'DEBUG: Updated displayMatrix[$i][$j] from $originalFormula to $calculatedValue');
                  } else {
                    print(
                        'DEBUG: Formula $originalFormula could not be evaluated or returned same value');
                  }
                }
              }
            }

            var numberOfColumns =
                rowedMatrix.isNotEmpty ? rowedMatrix[0].length : 0;
            var numberOfRows = rowedMatrix.length;

            print(
                'DEBUG: Creating TableModel with displayMatrix length: ${displayMatrix.length}');
            print(
                'DEBUG: First few rows of displayMatrix: ${displayMatrix.take(3).toList()}');
            print('DEBUG: CellTypes length: ${cellTypeMatrix.length}');
            print(
                'DEBUG: First few rows of cellTypes: ${cellTypeMatrix.take(3).toList()}');
            print(
                'DEBUG: Number of formulas found: ${cellTypeMatrix.expand((row) => row).where((type) => type == 'formula').length}');

            var table = TableModel(
              name: excelSection['sectionHeader'],
              elnReference: excelSection['expJournalID'],
              isReadOnly: false,
              matrix: rowedMatrix,
              cellTypes: cellTypeMatrix, // Store type information
              displayMatrix: displayMatrix, // Store display values
              numberOfColumns: numberOfColumns,
              numberOfRows: numberOfRows,
              serverState: TableModelServerState.unsent,
              isExcel: true,
            );

            print(
                'DEBUG: TableModel created with displayMatrix: ${table.displayMatrix != null}');
            tableList.add(table);
          }
        }
      }
    } catch (e) {
      print('Error: $e');
    }

    return tableList;
  }

  Future<List<TableModel>> _handleTableSections(
      List<dynamic> tableSections) async {
    List<TableModel> tableList = [];

    for (var tableSection in tableSections) {
      var expJournalID = tableSection["expJournalID"];
      var response = await networkService.get(
          sprintf(rootURL + ElabJournalAPI.tables, [expJournalID]),
          headers: {'Authorization': token});
      if (response.data != null) {
        List<dynamic> tableData = [];
        List<List<dynamic>> rowedMatrix = List.from(response.data);
        var numberOfColumns = rowedMatrix[0].length;
        var numberOfRows = rowedMatrix.length;
        response.data.forEach((row) => {tableData.add(row.toList())});
        var table = TableModel(
            elnReference: expJournalID,
            name: tableSection['sectionHeader'],
            isReadOnly: false,
            matrix: rowedMatrix,
            numberOfColumns: numberOfColumns,
            numberOfRows: numberOfRows,
            serverState: TableModelServerState.unsent);
        tableList.add(table);
      }
    }

    return tableList;
  }

  Future<List<dynamic>> _fetchSections(ExperimentModel experimentModel) async {
    var response = await networkService.get(
        sprintf(
            rootURL + ElabJournalAPI.sections, [experimentModel.experimentID]),
        headers: {'Authorization': token});
    var sections = response.data["data"] as List;

    return sections;
  }

  @override
  Future<List<TableModel>> getTables(ExperimentModel experimentModel) async {
    List<TableModel> tableList = [];
    bool hasCustomSections = false;
    //List<TableModel> customTables = [];
    try {
      var sections = await _fetchSections(experimentModel);

      var customSections = sections
          .where((section) => section["sectionType"] == "CUSTOM")
          .toList();
      var tableSections = sections
          .where((section) => section["sectionType"] == "DATATABLE")
          .toList();
      var excelSections = sections
          .where((section) => section["sectionType"] == "EXCEL")
          .toList();

      if (customSections.isEmpty &&
          tableSections.isEmpty &&
          excelSections.isEmpty) {
        return [];
      }

      if (customSections.isNotEmpty) {
        hasCustomSections = await _handCustomSections(
            customSections, excelSections, experimentModel);
      }

      if (hasCustomSections) {
        final updatedSections = await _fetchSections(experimentModel);
        // Get new sections
        tableSections = updatedSections
            .where((section) => section["sectionType"] == "DATATABLE")
            .toList();
        excelSections = updatedSections
            .where((section) => section["sectionType"] == "EXCEL")
            .toList();

        List<TableModel> excelTables =
            await _handleExcelSections(excelSections);
        tableList.addAll(excelTables);
        List<TableModel> dataTables = await _handleTableSections(tableSections);
        tableList.addAll(dataTables);
      } else {
        List<TableModel> excelTables =
            await _handleExcelSections(excelSections);
        tableList.addAll(excelTables);
        List<TableModel> dataTables = await _handleTableSections(tableSections);
        tableList.addAll(dataTables);
      }
    } catch (e) {
      throw ELNTableLoadingException(e.toString());
    }
    return tableList;
  }

  @override
  Future<List<String>> getCustomSections(ExperimentModel model) async {
    var experimentID = model.experimentID;
    List<String> expJournalIDList = [];
    var response = await networkService.get(
        sprintf(rootURL + ElabJournalAPI.sections, [experimentID]),
        headers: {'Authorization': token});
    var sections = response.data["data"] as List;
    var customSections =
        sections.where((element) => element["sectionType"] == "CUSTOM");
    var list = customSections.toList();
    if (list.length == 0) return [];
    for (int i = 0; i < list.length; i++) {
      var expID = list[i]["expJournalID"].toString();
      expJournalIDList.add(expID);
    }
    return expJournalIDList;
  }

  Future<bool> createExcelofCustomSection(
      ExperimentModel experimentModel, String name, File file) async {
    try {
      var response = await networkService.post(
          sprintf(rootURL + ElabJournalAPI.excelSection,
              [experimentModel.experimentID.toString()]),
          body: {
            "sectionType": "EXCEL",
            "sectionHeader": 'Ascenscia Excel: ${name}'
          },
          headers: {
            "Content-Type": 'application/json',
            'Authorization': token
          });

      String sectionRef = response.data.toString();
      var response2 = await networkService.putMultiPartFiles(
          sprintf(rootURL + ElabJournalAPI.excelDownload, [sectionRef]),
          file,
          token,
          headers: {
            'Authorization': token,
            'Content-Type':
                'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'
          });

      if (response2.statusCode == 204) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      throw ELNTableSendingFailed(e.toString());
    }
  }

  Future<bool> sendExcelToServer(
      ExperimentModel experimentModel, TableModel tableModel) async {
    try {
      String sectionReference = tableModel.elnReference.toString();
      final excel = Excel.createExcel();
      final sheet = excel['Sheet1'];

      for (int i = 0; i < tableModel.matrix.length; i++) {
        final row = tableModel.matrix[i];
        final rowTypes =
            tableModel.cellTypes![i]; // Get corresponding cell types

        // Convert each cell back to its original type
        final convertedRow = List<CellValue>.generate(row.length, (j) {
          final value = row[j];
          final type = rowTypes[j];

          switch (type) {
            case 'int':
              return IntCellValue(int.tryParse(value) ?? 0);
            case 'double':
              return DoubleCellValue(double.tryParse(value) ?? 0.0);
            case 'bool':
              return BoolCellValue(value.toLowerCase() == 'true');
            case 'formula':
              return FormulaCellValue(value);
            case 'date':
              return DateCellValue.fromDateTime(
                  DateTime.tryParse(value) ?? DateTime.now());
            case 'time':
              return TimeCellValue.fromDuration(Duration(
                hours: int.tryParse(value.split(":")[0]) ?? 0,
                minutes: int.tryParse(value.split(":")[1]) ?? 0,
                seconds: int.tryParse(value.split(":")[2]) ?? 0,
              ));
            case 'datetime':
              return DateTimeCellValue.fromDateTime(
                  DateTime.tryParse(value) ?? DateTime.now());
            case 'empty':
              return TextCellValue(""); // Empty cell
            default:
              return TextCellValue(value.toString());
          }
        });

        sheet.appendRow(convertedRow);
      }

      final directory = await getApplicationDocumentsDirectory();
      final filePath = '${directory.path}/${tableModel.name}.xlsx';
      final file = File(filePath);
      final bytes = excel.encode();

      if (bytes != null) {
        await file.writeAsBytes(bytes);

        var response = await networkService.putMultiPartFiles(
            sprintf(rootURL + ElabJournalAPI.excelDownload, [sectionReference]),
            file,
            token,
            headers: {
              'Authorization': token,
              'Content-Type':
                  'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'
            });

        return response.statusCode == 204;
      } else {
        return false;
      }
    } catch (e) {
      throw ELNTableSendingFailed(e.toString());
    }
  }

  Future<bool> sendTableToServer(
      ExperimentModel experimentModel, TableModel tableModel) async {
    try {
      if (tableModel.isExcel == true) {
        return sendExcelToServer(experimentModel, tableModel);
      } else if (tableModel.name.contains("Protocol Step")) {
        if (tableModel.protocolNumber != null) {
          var expjournalID = experimentModel
              .protocols[tableModel.protocolNumber!].expJournalID;
          int tableNumber = _getTableNumber(tableModel);
          // get original html steps
          var response = await networkService.get(
              sprintf(rootURL + ElabJournalAPI.sectionContent, [expjournalID]),
              headers: {'Authorization': token});
          var contents = response.data["contents"]
              .replaceAll(
                  '&#9658;', '►') // Decode black right-pointing triangle
              .replaceAll('&#9830;', '♦')
              .replaceAll('&diams;', '♦'); // Decode black diamond

          // parse and replace
          Document document = parse(contents);
          document = _updateTableInDocument(document, tableModel, tableNumber);
          String updatedHtml = document.outerHtml
              .replaceAll('►', '&#9658;')
              .replaceAll('♦', '&diams;');
          // Send updated protocol back to server
          var uploaded =
              await createArrowStepNotes(expjournalID, updatedHtml, "");
        }
        return false;
      } else {
        Response response = await networkService.put(
            sprintf(rootURL + ElabJournalAPI.tables, [tableModel.elnReference]),
            body: json.encode(tableModel.matrix),
            headers: {
              "contentType": 'application/json',
              'Authorization': token
            });
        if (response.statusCode == 204) {
          return true;
        } else {
          return false;
        }
      }
    } catch (e) {
      throw ELNTableSendingFailed(e.toString());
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
              tableModel.changedCells);
          element.replaceWith(newTable);
        }
        tableIndex++;
      }
    }
    return document;
  }

  Element generateHtmlTable(
      List<dynamic> data, int columns, List<int> highlightIndexes) {
    Element table = Element.tag('table');
    Element row = Element.tag('tr');
    for (int i = 0; i < data.length; i++) {
      Element cell;
      // Determine if the element is in the header row or data row
      if (i < columns) {
        cell = Element.tag('th')..text = data[i].toString();
      } else {
        cell = Element.tag('td')..text = data[i].toString();
      }

      // Add border styling to each cell
      cell.attributes['style'] = 'border: 1px solid black;';

      if (highlightIndexes.contains(i)) {
        cell.attributes['style'] =
            'background-color: yellow; border: 1px solid black;';
      }

      row.append(cell);
      // If the current row is complete, append it to the table and start a new row
      if ((i + 1) % columns == 0) {
        table.append(row);
        row = Element.tag('tr');
      }
    }
    // Append the last row if it's not already appended
    if (row.children.isNotEmpty) {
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

  Future<void> sendNotesToServer(ExperimentModel experimentModel) async {
    dynamic experimentID = experimentModel.experimentID;
    DateTime currentDate = DateTime.now();
    String dayMonthYear =
        '${currentDate.year}-${currentDate.month}-${currentDate.day}';

    // Map to categorize notes by protocol or general category
    Map<String, String> noteCategories = {"General Ascenscia Notes": ""};

    experimentModel.protocols.forEach((element) {
      noteCategories[element.name] = "";
    });

    // Separate notes into photo and text categories
    var photoNotes = notes
        .where((n) => n.isImage && n.serverState != NoteModelServerState.sent);
    var textNotes = notes
        .where((n) => !n.isImage && n.serverState != NoteModelServerState.sent);

    // Categorize text notes into appropriate protocol or general section
    for (var note in textNotes) {
      if (note.isStepNote) {
        noteCategories[note.protocolName] =
            noteCategories[note.protocolName]! + note.htmlFormatting();
      } else {
        noteCategories['General Ascenscia Notes'] =
            noteCategories['General Ascenscia Notes']! + note.htmlFormatting();
      }
    }

    // Handle photo notes
    var photoNotesExpJournalID = -1;
    var photoResponse = await networkService.get(
        sprintf(
            rootURL + ElabJournalAPI.sections, [experimentModel.experimentID]),
        headers: {'Authorization': token});
    var sections = photoResponse.data["data"] as List;
    // Find section with type IMAGE and header starting with "Ascenscia Photo Notes"
    var photoSection = sections.firstWhere(
      (element) =>
          element['sectionType'] == "IMAGE" &&
          element['sectionHeader']
              .toString()
              .startsWith("Ascenscia Photo Notes"),
      orElse: () => null,
    );

    if (photoSection != null) {
      photoNotesExpJournalID = photoSection['expJournalID'];
    } else {
      print("No Ascenscia Photo Notes found. Making one");
      var newPhotoSection = await networkService.post(
          sprintf(rootURL + ElabJournalAPI.sections, [experimentID]),
          body: {
            "sectionType": "IMAGE",
            "sectionHeader": "Ascenscia Photo Notes"
          },
          headers: {
            "contentType": 'application/json',
            'Authorization': token
          });
      photoNotesExpJournalID = newPhotoSection.data;
    }
    for (var note in photoNotes) {
      var uploaded =
          await createImageNote(note, experimentID, photoNotesExpJournalID);
      if (uploaded) {
        note.serverState = NoteModelServerState.sent;
      } else {
        note.serverState = NoteModelServerState.failed;
        controller.add(note);
      }
    }

    // handle general notes
    // Process and send general notes first
    var generalNotes = noteCategories['General Ascenscia Notes'];
    if (generalNotes != null && generalNotes.isNotEmpty) {
      print("Sending general notes...");
      bool generalNotesUploaded = await createNote(experimentID, generalNotes,
          "Ascenscia General Notes at $dayMonthYear");

      if (generalNotesUploaded) {
        print("General notes uploaded successfully.");
        textNotes
            .where((n) => !n.isStepNote)
            .forEach((n) => n.serverState = NoteModelServerState.sent);
      } else {
        print("Failed to upload general notes.");
        textNotes
            .where((n) => !n.isStepNote)
            .forEach((n) => n.serverState = NoteModelServerState.failed);
      }
    }

    var aggregatedNotes = noteCategories.entries.toList();
    for (var i = 0; i < aggregatedNotes.length; i++) {
      var noteValue = aggregatedNotes[i].value;
      if (noteValue.isNotEmpty) {
        var keyValue = aggregatedNotes[i].key;
        // Check if the protocol uses arrow style or another style
        for (var protocol in experimentModel.protocols) {
          if (protocol.name == keyValue) {
            if (protocol.containerID != null) {
              // Arrow-style handling
              print("Arrow-style protocol detected: ${protocol.name}");
              // get original html steps
              var response = await networkService.get(
                  sprintf(rootURL + ElabJournalAPI.sectionContent,
                      [protocol.expJournalID]),
                  headers: {'Authorization': token});
              var contents = response.data["contents"]
                  .replaceAll(
                      '&#9658;', '►') // Decode black right-pointing triangle
                  .replaceAll('&#9830;', '♦')
                  .replaceAll('&diams;', '♦'); // Decode black diamond
              List<ProtocolStepModel> protocolSteps =
                  convertForArrows(contents); // Use arrow-style parser
              // Append the notes back into the protocol steps
              for (var stepNote in textNotes.where(
                  (note) => note.isStepNote && note.protocolName == keyValue)) {
                int stepIndex = stepNote.stepNumber;
                if (stepIndex < protocolSteps.length) {
                  protocolSteps[stepIndex].textContent += stepNote
                      .htmlElabJournalArrowsFormatting(); // Add note to step
                }
              }
              // Convert steps back to string for server submission
              String updatedContent = protocolSteps
                      .map((step) => '► ${step.textContent}')
                      .join('\n') +
                  '♦';
              updatedContent = updatedContent
                  .replaceAll('►', '&#9658;')
                  .replaceAll('♦', '&diams;');

              // Send updated protocol back to server
              var uploaded = await createArrowStepNotes(protocol.expJournalID,
                  updatedContent, "Updated Protocol for $keyValue");
              textNotes.where((n) => n.protocolName == keyValue).forEach((n) {
                n.serverState = uploaded
                    ? NoteModelServerState.sent
                    : NoteModelServerState.failed;
                if (uploaded) {
                  timelineService.noteSent();
                } else {
                  controller.add(n);
                }
              });
            } else {
              // Non-arrow-style handling
              print("Non-arrow-style protocol detected: ${protocol.name}");
              var uploaded = await createNote(experimentID, noteValue,
                  "Ascenscia Notes for $keyValue at $dayMonthYear");
              textNotes.where((n) => n.protocolName == keyValue).forEach((n) {
                n.serverState = uploaded
                    ? NoteModelServerState.sent
                    : NoteModelServerState.failed;
                if (uploaded) {
                  timelineService.noteSent();
                } else {
                  controller.add(n);
                }
              });
            }
          }
        }
      }
    }

    // Send completion event
    elementaService.createEvent('send_to_eln', {});
    return;
  }

  Future<bool> createNote(
      experimentID, descriptions, String sectionHeader) async {
    var response = await networkService.post(
        sprintf(rootURL + ElabJournalAPI.sections, [experimentID]),
        body: {"sectionType": "PARAGRAPH", "sectionHeader": sectionHeader},
        headers: {'Authorization': token});
    var expJournalID = response.data;
    response = await networkService.put(
        sprintf(rootURL + ElabJournalAPI.sectionContent, [expJournalID]),
        body: {"contents": descriptions.toString()},
        headers: {'Authorization': token});
    return response.statusCode == 200 ||
        response.statusCode == 201 ||
        response.statusCode == 204;
  }

  Future<bool> createArrowStepNotes(
      expJournalID, descriptions, String sectionHeader) async {
    var response = await networkService.put(
        sprintf(rootURL + ElabJournalAPI.sectionContent, [expJournalID]),
        body: {"contents": descriptions.toString()},
        headers: {'Authorization': token});
    return response.statusCode == 200 ||
        response.statusCode == 201 ||
        response.statusCode == 204;
  }

  @override
  void reportEvent(String eventName, Map<String, dynamic> params) {
    params.addAll({'api': 'ElabJournal'});
    elementaService.createEvent(eventName, params);
  }

  Future<bool> createImageNote(
      NoteModel note, experimentID, photoNotesExpJournalID) async {
    List<int> postData = File(note.audioFile).readAsBytesSync();
    var uploadStatus = await networkService.postImg(
        sprintf(rootURL + ElabJournalAPI.images, [
          photoNotesExpJournalID,
          note.audioFile.substring(note.audioFile.lastIndexOf('/') + 1),
          note.imageCaption
        ]),
        body: Stream.fromIterable(
            postData.map((e) => [e])), //create a Stream<List<int>>
        headers: {'Content-Type': 'image/jpeg', 'Authorization': token});
    return uploadStatus.statusCode == 200;
  }

  @override
  Future<void> setQueryParameters(Map<dynamic, String?> params) async {
    if (params['group'] == 'Any') {
      currentGroup = null;
    } else if (params['group'] != null && params['group'] != currentGroup) {
      currentGroup = params['group'];
      dynamic newGroupID = groupRegister.entries
          .firstWhere((element) => element.value == currentGroup);
      await setActiveGroup(newGroupID);
    }

    if (params['project'] == 'Any') {
      currentProject = null;
    } else if (params['project'] != null &&
        params['project'] != currentProject) {
      currentProject = projectRegister.entries
          .firstWhere((element) => element.value == params['project'],
              orElse: null)
          .key;
    }

    if (params['study'] == 'Any') {
      currentStudy = null;
    } else if (params['study'] != null && params['study'] != currentStudy) {
      currentStudy = studyRegister.entries
          .firstWhere((element) => element.value == params['study'],
              orElse: null)
          .key;
    }
    await getStudies();
    await getProjects();
  }

  Future<bool> updateTable() async {
    return false;
  }

  void buildQuery() {
    experimentQuery =
        sprintf(rootURL + ElabJournalAPI.experiments, [currentPage]);
    if (currentProject != null) {
      experimentQuery += sprintf("&projectID=%s", [currentProject]);
    }
    if (currentStudy != null) {
      experimentQuery += sprintf("&studyID=%s", [currentStudy]);
    }
    print("Using query: $experimentQuery");
  }

  void resetPageData() {
    currentPage = 0;
    experimentCollection!.projects = {};
    experimentCollection!.studies = {};
    experimentCollection!.data = [];
  }

  List<ProtocolStepModel> convertForArrows(dynamic content,
      [bool? removeHTMLFormatting, int? protocolIndex]) {
    // Extract the relevant portion between the first '►' and the last '♦'
    int startIndex = content.indexOf('►');
    int endIndex = content.lastIndexOf('♦');
    RegExp tableRegex = RegExp(r'(<table.*?</table>)', dotAll: true);
    RegExp changableValueRegex =
        RegExp(r'<in>(.*?)<\/in>'); // find changable values
    int tableCount = 0;

    // Ensure the start and end markers existr
    if (startIndex == -1 || endIndex == -1 || startIndex >= endIndex) {
      // Return an empty list if the format is invalid
      return [
        ProtocolStepModel(
            textContent: "Protocol parsing failed: Missing markers.")
      ];
    }

    // Slice the content to include only the relevant portion
    String relevantContent = content.substring(startIndex, endIndex);
    String cleanedContent = "";

    // When loading in the protoocol, ignore the step notes, for sending notes do not ignore
    if (removeHTMLFormatting != null) {
      Document document = parse(relevantContent);
      document.body?.querySelectorAll('div.note').forEach((element) {
        element.remove();
      });
      cleanedContent = document.body?.innerHtml ?? "";
    } else {
      cleanedContent = relevantContent;
    }

    // Split the cleaned content by '►' to identify steps
    List<String> sections = cleanedContent.split('►');
    List<ProtocolStepModel> protocolSteps = [];

    for (var section in sections) {
      ProtocolStepModel protocolStep = ProtocolStepModel(textContent: "");
      // Check for timers
      var timerList = RegexParsers().extractTimerStrings(section.toString());
      if (timerList.isNotEmpty) {
        List<int>? timerTimes =
            RegexParsers().parseTimeStringToList(timerList[0]);
        protocolStep.timer = timerTimes;
      }

      if (removeHTMLFormatting != null) {
        // re-use this for table syncing
        try {
          var match = tableRegex.firstMatch(section);
          if (match != null) {
            String tableHtml = match.group(1)!;
            Document document = parse(tableHtml);
            Element tableElement = document.querySelector("table")!;
            var rawTableMatrix = getTableData(tableElement);
            tableCount++;
            protocolStep.tableData = TableModel(
              protocolNumber: protocolIndex,
              matrix: rawTableMatrix,
              name: 'Protocol Step Table $tableCount',
              isReadOnly: false,
              numberOfColumns: rawTableMatrix[0].length,
              numberOfRows: rawTableMatrix.length,
              serverState: TableModelServerState.unsent,
            );
            section = section.replaceAll(tableHtml, "").trim();
          }
        } catch (e) {
          print(e);
        }
        try {
          List<String> inValues = changableValueRegex
              .allMatches(
                  section.replaceAll("&lt;", "<").replaceAll("&gt;", ">"))
              .map((match) => match.group(1) ?? "")
              .toList();
          if (inValues.isNotEmpty) {
            protocolStep.changeValue = inValues[0];
            print("GOT CHANGABLE VALUE");
            print(inValues[0]);
          }
        } catch (e) {}
      }

      if (section.trim().isEmpty) continue;

      String finalText;
      if (removeHTMLFormatting == true) {
        // Preserve values inside <in>...</in>
        List<String> preserved = [];
        String tempText = section
            .replaceAll("&gt;", ">")
            .replaceAll("&lt;", "<")
            .replaceAllMapped(RegExp(r'<in>.*?<\/in>'), (match) {
          preserved.add(match.group(0)!);
          return "~PRESERVE_${preserved.length - 1}~"; // Temporary placeholder
        });

        finalText = tempText
            .replaceAll("&nbsp;", " ")
            .replaceAll("&amp;", "&")
            .replaceAll("&gt;", ">")
            .replaceAll("&lt;", "<")
            .replaceAll(RegExp(r'<[^>]*>'), '') // Remove all other HTML tags
            .trim();

        // Restore <in>...</in> values
        for (int i = 0; i < preserved.length; i++) {
          finalText = finalText.replaceAll("~PRESERVE_$i~", preserved[i]);
        }
      } else {
        // Keep the raw HTML
        finalText = section.trim();
      }
      protocolStep.textContent = finalText;
      protocolSteps.add(protocolStep);
    }

    return protocolSteps;
  }

  Future<bool> syncProtocolsWithServer(ExperimentModel experimentModel) async {
    for (var protocol in experimentModel.protocols) {
      var expjournalID = protocol.expJournalID;
      // get original html steps
      var response = await networkService.get(
          sprintf(rootURL + ElabJournalAPI.sectionContent, [expjournalID]),
          headers: {'Authorization': token});
      var contents = response.data["contents"]
          .replaceAll('&#9658;', '►') // Decode black right-pointing triangle
          .replaceAll('&#9830;', '♦')
          .replaceAll('&diams;', '♦'); // Decode black diamond

      List<ProtocolStepModel> originalProtocolSteps =
          convertForArrows(contents); // Use arrow-style parser

      for (var i = 0; i < protocol.descriptions.length; i++) {
        // check for changeable value
        if (protocol.descriptions[i].changeValue != null) {
          RegExp inTagRegex = RegExp(r'&lt;in&gt;(.*?)&lt;\/in&gt;');
          // Replace &lt;in&gt;1&lt;/in&gt
          print(protocol.descriptions[i].textContent);
          print(originalProtocolSteps[i].textContent);
          originalProtocolSteps[i].textContent =
              originalProtocolSteps[i].textContent.replaceFirstMapped(
                    inTagRegex,
                    (match) =>
                        '&lt;in&gt;${protocol.descriptions[i].changeValue}&lt;/in&gt;',
                  );
        }
        print(originalProtocolSteps[i].textContent);
        // Convert steps back to string for server submission
        String updatedContent = originalProtocolSteps
                .map((step) => '► ${step.textContent}')
                .join('\n') +
            '♦';
        updatedContent = updatedContent
            .replaceAll('►', '&#9658;')
            .replaceAll('♦', '&diams;');

        // Send updated protocol back to server
        var uploaded = await createArrowStepNotes(
            protocol.expJournalID, updatedContent, "Synced Protocol");
      }
    }
    return false;
  }

  List<List<String>> getTableData(Element element) {
    if (element.localName == 'table') {
      final rows = element.querySelectorAll('tr');
      var tableData = rows.map((row) {
        final cells = row.querySelectorAll('th, td');
        return cells.map((cell) => cell.text.trim()).toList();
      }).toList();
      return tableData;
    } else {
      return [];
    }
  }

  Future<List<ProtocolStepModel>> convert(contents) async {
    var document = parse(contents);
    var steps = document.getElementsByClassName("step");
    List<ProtocolStepModel> protocolSteps = [];
    steps.forEach((element) {
      ProtocolStepModel protocolStep = new ProtocolStepModel(textContent: "");

      try {
        // Find the table
        Element? table = document.querySelector('table');
        // Initialize the list to store table data
        List<List<String>> tableData = [];
        if (table != null) {
          // Extract rows
          List<Element> rows = table.querySelectorAll('tr');

          for (Element row in rows) {
            List<Element> cells = row.querySelectorAll('td');
            List<String> rowData =
                cells.map((cell) => cell.text.trim()).toList();
            tableData.add(rowData);
          }
          protocolStep.tableData = new TableModel(
              name: "Protocol Step Table",
              isReadOnly: false,
              matrix: tableData,
              numberOfColumns: tableData[0].length,
              numberOfRows: tableData.length,
              serverState: TableModelServerState.unsent);
        }
      } catch (e) {
        print('Error: $e');
      }

      // IF THE STEP IS AN ATTACHMENT, IT DOES NOT HAVE A STEP TITLE
      var checkIfNotAttachement =
          element.getElementsByClassName('stepTitle').length > 0;
      if (checkIfNotAttachement == true) {
        var string = element.getElementsByClassName("stepTitle")[0].innerHtml;
        // if (stepName.toString().contains('Step')) {
        string +=
            " " + element.getElementsByClassName("stepContents")[0].innerHtml;
        string = string.replaceAll(RegExp("\<(.*?)\>"), "");
        string = string.replaceAll("\n", " ");
        string = string.replaceAll("&nbsp;", " ");
        string = string.replaceAll("&amp;", "&");
        string = string.replaceAll("&gt;", ">");
        string = string.replaceAll("&lt;", "<");
        protocolStep.textContent = string;
        if (protocolStep.textContent.startsWith(" ")) {
          protocolStep.textContent = protocolStep.textContent.substring(1);
        }
        // Check for timers
        var timerList = RegexParsers().extractTimerStrings(string.toString());
        if (timerList.isNotEmpty) {
          print(timerList[0]);
          List<int>? timerTimes =
              RegexParsers().parseTimeStringToList(timerList[0]);
          protocolStep.timer = timerTimes;
        }
        protocolSteps.add(protocolStep);
        // }
      }
    });
    return protocolSteps;
  }

  Future<String> getCalculatedValuesProtocol(protVersion) async {
    var response = await networkService.get(
        sprintf(rootURL + ElabJournalAPI.protocolVersion, [protVersion]),
        headers: {'Authorization': token});

    if (response.data != null) {
      return response.data["appViewURL"];
    } else {
      return "";
    }
  }

  @override
  void refreshPageData() {
    currentGroup = null;
    currentProject = null;
    currentStudy = null;
  }
}
