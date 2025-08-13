import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/app_errors.dart';
import 'package:ascenscia/app/data/api/notebooks/notebook_interface.dart';
import 'package:ascenscia/app/data/api/notebooks/scinote/constants.dart';
import 'package:ascenscia/app/data/models/experiment_collection.dart';
import 'package:ascenscia/app/data/models/experiment_model.dart';
import 'package:ascenscia/app/data/models/note_model.dart';
import 'package:ascenscia/app/data/models/protocol_model.dart';
import 'package:ascenscia/app/data/models/protocol_step_model.dart';
import 'package:ascenscia/app/data/models/sample_model.dart';
import 'package:ascenscia/app/data/models/table_model.dart';
import 'package:ascenscia/app/services/elementa_service.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notes_service.dart';
import 'package:ascenscia/app/services/timeline_service.dart';
import 'package:ascenscia/app/utilities/networking/SciNoteInterceptor.dart';
import 'package:ascenscia/app/utilities/regex_parsers.dart';
import 'package:flutter/foundation.dart';
import 'package:sprintf/sprintf.dart';

class SciNote implements NotebookInterface {
  @override
  late int currentPage = 0;
  Map<dynamic, String> teamRegister = {};
  Map<dynamic, String> projectRegister = {};
  Map<dynamic, String> sciNoteExperimentRegister = {};

  dynamic currentTeam; //Stringed Int
  dynamic currentProject; //Stringed Int
  dynamic currentProjectName;
  dynamic currentSciNoteExperiment;
  dynamic currentSciNoteExperimentName;
  dynamic protocolID;
  dynamic protocolName;

  @override
  late ElementaService elementaService;

  @override
  ExperimentCollection? experimentCollection =
      ExperimentCollection.fromExperimentList([]);

  @override
  late String experimentQuery;

  @override
  late NetworkService networkService;

  @override
  late NotesService notesService;
  List<NoteModel> get notes => notesService.notes;
  StreamController<NoteModel> controller =
      StreamController<NoteModel>.broadcast();
  late SciNoteInterceptor apiService;

  @override
  late TimelineService timelineService;

  @override
  late dynamic token;
  @override
  late String rootURL;

  late dynamic _savedProjectIDForProtocols;
  late dynamic _savedExperimentIDForProtocols;

  SciNote() {
    _savedProjectIDForProtocols =
        null; // or `currentProject` if that's already set
    _savedExperimentIDForProtocols = null;
  }

  @override
  Future<bool> authenticate() async {
    try {
      var authed = await getTeams();
      print("AUTHED $authed");
      return authed
          ? await getProjects() && await getSciNoteExperiments()
          : false;
    } catch (e) {
      //Any sort of throw should cancel authentication process
      reportEvent(
          "authenticaton failure", {'token': token, 'error': e.toString()});
      return false;
    }
  }

  @override
  Future<List<String>> getCustomSections(ExperimentModel experimentModel) {
    // TODO: implement getCustomSections
    throw UnimplementedError();
  }

  Future<bool> getTeams() async {
    debugPrint('GETTING TEAMS');
    var teams = await apiService.get(rootURL + SciNoteApi.v1 + SciNoteApi.teams,
        headers: {'Api-key': token});

    if (teams.statusCode != 200) {
      debugPrint("[SCINOTE INTERFACE] FAILED TO GET TEAMS");
      reportEvent("AUTHORIZATION FAILED", {'api': 'SciNote'});
      return false;
    }
    for (var g in teams.data['data']) {
      teamRegister.addAll({g['id']: g['attributes']['name']});
    }
    experimentCollection!.teams = teamRegister;
    // SET THE FIRST TEAM AS STANDARD
    if (teamRegister.keys.toList().isNotEmpty) {
      currentTeam = experimentCollection!.teams.keys.toList().first;
    }
    return true;
  }

  Future<bool> setActiveTeam(dynamic teamId) async {
    currentTeam = teamId;
    print("ASSIGNING NEW ACTIVE TEAM AS $teamId");
    experimentCollection!.data = []; //Empty the previous search results
    await getProjects();
    return true;
  }

  Future<bool> setActiveProject(dynamic projectID) async {
    currentProject = projectID;
    print("ASSIGNING NEW ACTIVE PROJECT AS $projectID");
    await getSciNoteExperiments();
    return true;
  }

  Future<bool> setActiveSciNoteExperiment(dynamic experimentID) async {
    currentSciNoteExperiment = experimentID;
    print("ASSIGNING NEW ACTIVE EXPERIMENT AS $experimentID");
    return true;
  }

  /* Obtain and store the users available projects */
  Future<bool> getProjects() async {
    projectRegister = {};
    debugPrint("GETTING PROJECTS");
    var query = rootURL + SciNoteApi.v1;
    if (currentTeam != null) {
      query += "teams/$currentTeam/";
    }
    var requestUrl = query + SciNoteApi.projects;
    try {
      var projects =
          await apiService.get(requestUrl, headers: {'Api-key': token});
      for (var p in projects.data['data']) {
        projectRegister.addAll({p['id']: p['attributes']['name']});
      }
      experimentCollection!.projects = projectRegister;
      if (projectRegister.keys.toList().isNotEmpty) {
        currentProject = projectRegister.keys.toList().first;
        currentProjectName = projectRegister.values.toList().first;
      }
    } catch (e) {
      print("ERROR LOADING PROJECTS ${e.toString()}");
      throw Exception(e);
    }
    return projectRegister.entries.length > 0;
  }

  // @TODO: FIND SUITABLE NAME FOR THIS
  Future<bool> getSciNoteExperiments() async {
    try {
      debugPrint("GETTING SCINOTE EXPERIMENTS");
      sciNoteExperimentRegister = {};
      var query = rootURL + SciNoteApi.v1;
      if (currentProject != null && currentTeam != null) {
        query += "teams/$currentTeam/projects/$currentProject/";
      }
      var res = await apiService
          .get(query + SciNoteApi.experiments, headers: {'Api-key': token});
      var sciNoteExperiments = res.data;
      for (var p in sciNoteExperiments['data']) {
        sciNoteExperimentRegister.addAll({p['id']: p['attributes']['name']});
      }
      experimentCollection!.sciNoteExperiments = sciNoteExperimentRegister;
      if (sciNoteExperimentRegister.keys.toList().isNotEmpty) {
        currentSciNoteExperiment =
            sciNoteExperimentRegister.keys.toList().first;
        currentSciNoteExperimentName =
            sciNoteExperimentRegister.values.toList().first;
      }
    } catch (e) {
      print("ERROR LOADING EXPERIMENTS ${e.toString()}");
      throw Exception(e);
    }
    return sciNoteExperimentRegister.entries.length > 0;
  }

  // IN SCINOTE, EXPERIMENTS -> TASKS (AND EXPERIMENTS ARE WHAT STUDIES ARE IN ELAB)
  @override
  Future<ExperimentCollection> getExperiments() async {
    print("Getting Experiments (tasks) from SCINOTE");
    if (teamRegister.isEmpty) {
      await getTeams();
    }
    if (projectRegister.isEmpty) {
      await getProjects();
    }
    if (sciNoteExperimentRegister.isEmpty) {
      await getSciNoteExperiments();
    }
    buildExperimentQuery(false);
    var res = await apiService.get(
        experimentQuery + "?page[number]=$currentPage&page[size]=10",
        headers: {'Api-key': token});
    if (experimentCollection == null) {
      experimentCollection = ExperimentCollection.fromSciNoteJson(
          res.data['data'], currentProjectName, currentSciNoteExperimentName);
    } else {
      var list = ExperimentCollection.fromSciNoteJson(
          res.data['data'], currentProjectName, currentSciNoteExperimentName);
      experimentCollection!.addPage(list.data);
    }
    experimentCollection!.teams = teamRegister;
    experimentCollection!.projects = projectRegister;
    experimentCollection!.sciNoteExperiments = sciNoteExperimentRegister;
    return experimentCollection!;
  }

  String buildExperimentQuery(bool useV2) {
    if (useV2) {
      experimentQuery = rootURL + SciNoteApi.v2;
    } else {
      experimentQuery = rootURL + SciNoteApi.v1;
    }
    if (currentTeam != null) {
      experimentQuery += "teams/$currentTeam/";
    }
    if (currentProject != null) {
      experimentQuery += "projects/$currentProject/";
    }
    if (currentSciNoteExperiment != null) {
      experimentQuery += "experiments/$currentSciNoteExperiment/";
    } else {
      // TAKE THE FIRST EXPERIMENT
      experimentQuery +=
          "experiments/${sciNoteExperimentRegister.keys.toList().first}/";
    }
    experimentQuery += "tasks/";
    print("Using query: $experimentQuery");
    return experimentQuery;
  }

  Future<dynamic> getProtocolIDFromSciNote(
      ExperimentModel experimentModel) async {
    try {
      var requestUrlProtocol = buildProtocolQuery(
          false, false, false, false, false, experimentModel);
      var response = await apiService.get(
          requestUrlProtocol + SciNoteApi.protocolID,
          headers: {'Api-key': token});
      protocolID = response.data['data'][0]["id"];
      return protocolID;
    } catch (e) {
      print(e);
      return 0;
    }
  }

  String buildProtocolQuery(bool useV2, bool getProtocolID, bool stepText,
      bool checklistItems, bool usePage, ExperimentModel experimentModel,
      [dynamic protocolID, dynamic stepID, dynamic checklistID]) {
    buildExperimentQuery(useV2);

    String protocolStepsQuery = _buildBaseQuery(experimentModel);

    if (getProtocolID) {
      protocolStepsQuery += _buildProtocolQuery(usePage, protocolID);
    }

    if (stepText) {
      protocolStepsQuery += _buildStepTextQuery(stepID);
    }

    if (checklistItems) {
      protocolStepsQuery += _buildChecklistItemsQuery(checklistID);
    }

    print("Using query: $protocolStepsQuery");
    return protocolStepsQuery;
  }

  dynamic _projectIdFromModel(ExperimentModel model) {
    // if the model already stored an ID, great
    if (model.projectID is int) return model.projectID;

    // otherwise assume it's a name and look it up in your register
    return projectRegister.entries
        .firstWhere((e) => e.value == model.projectID,
            orElse: () =>
                throw Exception("Unknown project name ${model.projectID}"))
        .key;
  }

  Future<bool> resetSciNoteParams(ExperimentModel experimentModel) async {
    var currentProjectID = _projectIdFromModel(experimentModel);
    if (currentProjectID != experimentModel.groupID) {
      await setActiveProject(experimentModel.groupID);
    }
    if (currentSciNoteExperiment != experimentModel.studyID) {
      await setActiveSciNoteExperiment(experimentModel.studyID);
    }
    return true;
  }

  String _buildBaseQuery(ExperimentModel experimentModel) {
    return experimentQuery + experimentModel.experimentID.toString() + "/";
  }

  String _buildProtocolQuery(bool usePage, dynamic protocolID) {
    return sprintf(usePage ? SciNoteApi.protocolsPaged : SciNoteApi.protocols,
        [protocolID]);
  }

  String _buildStepTextQuery(dynamic stepID) {
    return "/$stepID/${SciNoteApi.stepText}";
  }

  String _buildTablesQuery(dynamic stepID) {
    return "/$stepID/${SciNoteApi.tables}";
  }

  String _buildChecklistItemsQuery(dynamic checklistID) {
    return "/$checklistID/${SciNoteApi.checklistItems}";
  }

  String buildTablesQuery(
      bool useV2, bool table, ExperimentModel experimentModel,
      [dynamic stepID, dynamic tableID]) {
    // Build basic query
    buildExperimentQuery(useV2);
    var tablesQuery = experimentQuery;
    tablesQuery += experimentModel.experimentID.toString() +
        "/" +
        sprintf(
            SciNoteApi.protocols, [experimentModel.experimentID.toString()]);

    if (table) {
      // RETURNS ALL CHECKLISTS
      tablesQuery += "/" + stepID + "/" + SciNoteApi.tables;
    }

    if (tableID != null) {
      tablesQuery += "/" + tableID;
    }
    return tablesQuery;
  }

  String buildTablesQuerySending(
      bool useV2, bool table, ExperimentModel experimentModel,
      [dynamic stepID, dynamic tableID, dynamic protocolID]) {
    // Build basic query
    buildExperimentQuery(useV2);
    var tablesQuery = experimentQuery;
    tablesQuery += experimentModel.experimentID.toString() +
        "/" +
        sprintf(SciNoteApi.protocols, [protocolID]);

    if (table) {
      // RETURNS ALL CHECKLISTS
      tablesQuery += "/" + stepID + "/" + SciNoteApi.tables;
    }

    if (tableID != null) {
      tablesQuery += "/" + tableID;
    }

    print("Using query for tables: $tablesQuery");
    return tablesQuery;
  }

  @override
  Future<String> getOriginalProtocol(ExperimentModel experimentModel) {
    // TODO: implement getOriginalProtocol
    throw UnimplementedError();
  }

  @override
  Future<List<ProtocolModel>> getProtocols(
      ExperimentModel experimentModel) async {
    print(
        "[SCINOTE] Getting all protocols for experiment ${experimentModel.experimentID}");
    //Reset the experiment models protocols and make new list
    experimentModel.protocols = [];
    List<ProtocolModel> protocolList = [];
    List<String> steps = [];
    List<dynamic> stepIDs = [];
    RegExp changableValueRegex =
        RegExp(r'<in>(.*?)<\/in>'); // find changable values

    // GET PROTOCOL ID URL
    var requestUrlProtocol =
        buildProtocolQuery(false, false, false, false, false, experimentModel);
    _savedProjectIDForProtocols = currentProject;
    _savedExperimentIDForProtocols = currentSciNoteExperiment;
    experimentModel.groupID = currentProject;
    experimentModel.studyID = currentSciNoteExperiment;
    var response = await apiService.get(
        requestUrlProtocol + SciNoteApi.protocolID,
        headers: {'Api-key': token});
    protocolID = response.data['data'][0]["id"];
    protocolName =
        response.data['data'][0]["attributes"]["name"] ?? "No protocol name";

    // TOP LEVEL, ASCENSCIA PROTOCOL (FOR SCINOTE CALLED STEPS)
    var requestUrl = buildProtocolQuery(
        true, true, false, false, true, experimentModel, protocolID);

    var protocols =
        await apiService.get(requestUrl, headers: {'Api-key': token});
    // Sort the list on position
    protocols.data['data'].sort((a, b) => (a['attributes']['position'] as int)
        .compareTo(b['attributes']['position'] as int));
    List<ProtocolStepModel> protSteps = [];
    for (var p in protocols.data['data']) {
      var stepID = p['id'];
      var protocolStepHeader = p['attributes']['name'];
      ProtocolStepModel protocolStep =
          ProtocolStepModel(textContent: "$protocolStepHeader: ");
      // check if it has a table
      var tablesData = p['relationships']?['tables']?['data'];
      if (tablesData is List && tablesData.isNotEmpty) {
        var stepID = p['id'];
        var tablesUrl = buildProtocolQuery(false, true, false, false, false,
            experimentModel, protocolID, stepID);
        tablesUrl += _buildTablesQuery(stepID);
        var tables =
            await apiService.get(tablesUrl, headers: {'Api-key': token});
        if (tables.data['data'] != []) {
          var table = tables.data['data'][0];
          List<List> tableData = [];
          var tableJson = json.decode(table['attributes']['contents']);
          tableJson['data'].forEach((row) {
            tableData.add(row.map((cell) => cell.toString()).toList());
          });
          var finalTable = TableModel(
              numberOfRows: tableData.length,
              numberOfColumns: tableData.first.length,
              matrix: tableData,
              name: "Protocol Step Table: + ${table['attributes']['name']}",
              isReadOnly: false,
              serverState: TableModelServerState.unsent,
              elnReference: table['id'],
              elnStepReference: int.parse(stepID));
          protocolStep.tableData = finalTable;
        }
      }
      requestUrl = buildProtocolQuery(
          false, true, true, false, false, experimentModel, protocolID, stepID);
      var stepTexts =
          await apiService.get(requestUrl, headers: {'Api-key': token});

      if (stepTexts.data['data'] != []) {
        try {
          var protocolStepContent = stepTexts.data['data']
                  [stepTexts.data['data'].length - 1]['attributes'][
              'text']; // TAKE THE LAST ELEMENT SINCE THAT WAS THE FIRST IN SCINOTE AND WILL IGNORE THE NOTES
          String cleanedString = protocolStepContent
              .replaceAll(RegExp(r'<[^>]*>'), '')
              .replaceAll("&lt;", "<")
              .replaceAll("&gt;", ">")
              .replaceAll("&deg;", "°")
              .replaceAll("&nbsp;", " ")
              .replaceAll("&amp;", "&")
              .replaceAll("&mu;", "μ")
              .replaceAll("&micro;", "μ");
          protocolStep.textContent = protocolStep.textContent + cleanedString;
          // CHECK FOR CHANGABLE VALUES HERE
          try {
            List<String> inValues = changableValueRegex
                .allMatches(cleanedString)
                .map((match) => match.group(1) ?? "")
                .toList();
            if (inValues.isNotEmpty) {
              protocolStep.changeValue = inValues[0];
            }
          } catch (e) {
            print(e);
          }
          // Check for timers
          var timerList = RegexParsers()
              .extractTimerStrings(protocolStep.textContent.toString());
          if (timerList.isNotEmpty) {
            List<int>? timerTimes =
                RegexParsers().parseTimeStringToList(timerList[0]);
            protocolStep.timer = timerTimes;
          }
          protSteps.add(protocolStep);
          stepIDs.add(stepID);
        } catch (e) {
          steps.add("error loading step");
          stepIDs.add(stepID);
        }
      }
    }

    // FOR EACH PROTOCOL, TAKE THE ID AND GET THE CHECKLISTS OF THAT STEP ID
    var prot = ProtocolModel(descriptions: protSteps);
    prot.stepIDs = stepIDs;
    prot.id = protocolID;
    prot.name = protocolName;
    protocolList.add(prot);

    if (protocolList.isEmpty) {
      protocolList.add(new ProtocolModel(descriptions: [
        new ProtocolStepModel(textContent: "NO PROTOCOL FOUND")
      ]));
    }
    return protocolList;
  }

  @override
  Future<List<SampleModel>> getSamples(ExperimentModel experimentID) async {
    List<SampleModel> empty = [];
    return empty;
  }

  @override
  Future<List<TableModel>> getTables(ExperimentModel experimentModel) async {
    List<TableModel> tableList = [];
    return tableList;
  }

  @override
  void initialize(TimelineService t, NetworkService x, ElementaService y,
      NotesService z, String root, String accessToken,
      [args]) {
    timelineService = t;
    apiService = SciNoteInterceptor(root);
    networkService = x;
    notesService = z;
    rootURL = root;
    token = accessToken;
    elementaService = y;
  }

  @override
  void reportEvent(String eventName, Map<String, dynamic> params) {
    // TODO: implement reportEvent
  }

  @override
  void resetPageData() {
    currentPage = 1;
    experimentCollection!.projects = {};
    experimentCollection!.sciNoteExperiments = {};
    experimentCollection!.data = [];
  }

  @override
  Future<ExperimentCollection> searchExperiments(String query) {
    // TODO: implement searchExperiments
    throw UnimplementedError();
  }

  @override
  Future<bool> sendTableToServer(
      ExperimentModel experimentModel, TableModel tableModel) async {
    try {
      await resetSciNoteParams(experimentModel);
      protocolID = await getProtocolIDFromSciNote(experimentModel);
      var tablesUrl = buildProtocolQuery(
        true,
        true,
        false,
        false,
        false,
        experimentModel,
        protocolID,
        tableModel.elnStepReference.toString(),
      );
      Map<String, dynamic> body = transformTableContent(tableModel);
      var response = await apiService.patch(
          tablesUrl +
              "/${tableModel.elnStepReference}/tables/${tableModel.elnReference}",
          body: body,
          headers: {'Api-key': token});
      if (response.statusCode == 200) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      throw ELNTableSendingFailed(e.toString());
    }
  }

  Map<String, dynamic> transformTableContent(TableModel tableModel) {
    // Convert the table content into the required JSON string format
    String contents = jsonEncode({
      "data": tableModel.matrix
          .map((row) => row.map((item) => item.toString()).toList())
          .toList()
    });

    // Construct the final structure
    return {
      "data": {
        "id": tableModel.elnReference,
        "type": "tables",
        "attributes": {
          "name": tableModel.name,
          "position": 0,
          "contents": contents,
        }
      }
    };
  }

  Future<bool> syncProtocolsWithServer(ExperimentModel experimentModel) async {
    await resetSciNoteParams(
        experimentModel); // GROUP ID IS PROJECT ID, STUDY ID IS SCINOTEEXPERIMENT

    for (var protocol in experimentModel.protocols) {
      final protocolID = protocol.id;

      // And for each step that has a changeValue set...
      for (var i = 0; i < protocol.descriptions.length; i++) {
        final step = protocol.descriptions[i];
        if (step.changeValue == null) continue; // only update changed ones
        final stepID = protocol.stepIDs[i];
        await patchProtocolStep(
            experimentModel, protocolID, stepID, step.textContent);
      }
    }
    return false;
  }

  @override
  Future<void> sendNotesToServer(ExperimentModel experimentModel) async {
    await resetSciNoteParams(
        experimentModel); // GROUP ID IS PROJECT ID, STUDY ID IS SCINOTEEXPERIMENT
    // SORT ALL THE NOTES BY PROTOCOL STEP ID (SO PROTOCOL NAME + ID FOR US)
    dynamic experimentID = experimentModel.experimentID;
    DateTime currentDate = DateTime.now();
    String dayMonthYear =
        '${currentDate.year}-${currentDate.month}-${currentDate.day}';

    Map<String, String> noteCategories = {"General Ascenscia Notes": ""};
    experimentModel.protocols.forEach((element) {
      noteCategories[element.name] = "";
    });

    var photoNotes = notes
        .where((n) => n.isImage && n.serverState != NoteModelServerState.sent);
    var textNotes = notes
        .where((n) => !n.isImage && n.serverState != NoteModelServerState.sent);

    // GET ALL THE IMAGE NOTES, SEND THEM TO THE ATTACHEMENTS ENPOINT WITH THE PROTOCOL STEP ID

    for (var note in photoNotes) {
      var uploaded = await createImageNote(note, experimentModel);
      if (uploaded) {
        note.serverState = NoteModelServerState.sent;
      } else {
        note.serverState = NoteModelServerState.failed;
        controller.add(note);
      }
    }

    for (var note in textNotes) {
      if (note.isStepNote) {
        var uploaded = await createStepNote(note, experimentModel);
        if (uploaded) {
          note.serverState = NoteModelServerState.sent;
        } else {
          note.serverState = NoteModelServerState.failed;
          controller.add(note);
        }
      } else {
        var uploaded = await createNote(note, experimentModel);
        if (uploaded) {
          note.serverState = NoteModelServerState.sent;
        } else {
          note.serverState = NoteModelServerState.failed;
          controller.add(note);
        }
      }
    }
  }

  Future<bool> patchProtocolStep(ExperimentModel experimentModel,
      dynamic protocolID, dynamic stepID, String text) async {
    var statusCode;
    String postUrl = buildProtocolQuery(
        true, true, false, false, false, experimentModel, protocolID, stepID);

    String getUrl = postUrl + "/" + stepID.toString();

    var cleanedText = text
        .replaceAll("<in>", "&lt;in&gt;")
        .replaceAll("</in>", "&lt;/in&gt;")
        .replaceFirst(RegExp(r'^[^:]+:\s*'), '');
    var data = '''{"data": {
            "type": "step_texts",
              "attributes": {
                  "text": "$cleanedText"
              }
          }}''';
    try {
      var res = await apiService.get(getUrl, headers: {
        'Content-Type': 'application/vnd.api+json',
        'Api-key': token
      });

      var lastOne =
          res.data['data']['relationships']['step_texts']['data'].length - 1;
      var stepTextID = res.data['data']['relationships']['step_texts']['data']
          [lastOne]['id'];
      String requestUrl =
          postUrl + "/" + stepID.toString() + "/texts/" + stepTextID;

      var uploadStatus = await apiService.patch(requestUrl,
          body: data,
          headers: {
            'Content-Type': 'application/vnd.api+json',
            'Api-key': token
          });
      statusCode = uploadStatus.statusCode;
    } catch (e) {
      print(e.toString());
    }
    return statusCode == 201;
  }

  Future<bool> createStepNote(
      NoteModel note, ExperimentModel experimentModel) async {
    var statusCode;
    String postUrl = buildProtocolQuery(
        false,
        true,
        false,
        false,
        false,
        experimentModel,
        experimentModel.protocols[0].id,
        note.protocolID); // WE NEED TO QUERY TO A SPECIFIC STEP TO SEND THE STEPNOTE COMMENT

    String requestUrl = postUrl +
        "/" +
        experimentModel.protocols[0].stepIDs[note.stepNumber] +
        "/" +
        SciNoteApi.stepNote;
    var data = '''{"data": {
            "type": "step_texts",
              "attributes": {
                  "text": "${note.htmlSciNoteFormatting()}"
              }
          }}''';
    try {
      var uploadStatus = await apiService.post(requestUrl,
          body: data,
          headers: {
            'Content-Type': 'application/vnd.api+json',
            'Api-key': token
          });
      statusCode = uploadStatus.statusCode;
    } catch (e) {
      print(e.toString());
    }
    return statusCode == 201;
  }

  Future<bool> createNote(
      NoteModel note, ExperimentModel experimentModel) async {
    var statusCode;
    String postUrl = buildExperimentQuery(true);
    String requestUrl = postUrl +
        experimentModel.experimentID.toString() +
        "/" +
        SciNoteApi.results;
    var resultData = '''{
          "data": {
              "type": "results",
              "attributes": {
                  "name": "Ascenscia Note"
              }
          }
      }''';
    var resultTextData = '''{"data": {
              "type": "result_texts",
              "attributes": {
                  "text": "${note.htmlFormatting("scinote").replaceAll("\n", " ")}"
              }
          }}''';
    try {
      var response = await apiService.post(requestUrl,
          body: resultData,
          headers: {
            'Content-Type': 'application/vnd.api+json',
            'Api-key': token
          });
      var resultID = response.data['data']['id'];
      // TAKE RESULT ID AND USE IT TO POST THE NOTE
      var uploadStatus = await apiService.post(
          postUrl +
              experimentModel.experimentID.toString() +
              "/" +
              SciNoteApi.results +
              "/" +
              resultID +
              "/" +
              SciNoteApi.resultText,
          body: resultTextData,
          headers: {
            'Content-Type': 'application/vnd.api+json',
            'Api-key': token
          });
      statusCode = uploadStatus.statusCode;
    } catch (e) {
      print(e.toString());
    }
    return statusCode == 201;
  }

  Future<bool> createImageNote(
      NoteModel note, ExperimentModel experimentModel) async {
    var statusCode;
    String postUrl = buildProtocolQuery(
        true,
        true,
        false,
        false,
        false,
        experimentModel,
        experimentModel.protocols[0].id,
        note.stepNumber); // WE NEED TO QUERY TO A SPECIFIC STEP TO SEND THE IMAGE TO
    List<int> postData = File(note.audioFile).readAsBytesSync();
    print("POSTING AT " +
        postUrl +
        "/" +
        experimentModel.protocols[0].stepIDs[0] +
        "/" +
        SciNoteApi.images);
    var encoded = base64.encode(postData);
    var data = '''{"data": {
            "attributes": {
              "file_name": "Ascenscia Photo Note (${note.imageCaption})",
              "file_type": "image/jpg",
              "file_data": "$encoded"
            },
            "type": "attachments"
          }}''';
    try {
      String stepToSendTo =
          experimentModel.protocols[0].stepIDs[0]; // SEND TO THE FIRST STEP
      var uploadStatus = await apiService.post(
          postUrl + "/" + stepToSendTo.toString() + "/" + SciNoteApi.images,
          body: data,
          headers: {'Content-Type': 'application/json', 'Api-key': token});
      statusCode = uploadStatus.statusCode;
    } catch (e) {
      print(e.toString());
    }
    return statusCode == 201;
  }

  @override
  Future<void> setQueryParameters(Map<dynamic, String> params) async {
    if (params['team'] != null && params['team'] != currentTeam) {
      currentTeam = params['team'];
      dynamic newTeamID = teamRegister.entries
          .firstWhere((element) => element.value == currentTeam)
          .key;
      setActiveTeam(newTeamID);
    }

    if (params['project'] != null && params['project'] != currentProject) {
      currentProject = projectRegister.entries
          .firstWhere((element) => element.value == params['project'],
              orElse: null)
          .key;
      await setActiveProject(currentProject);
    }

    if (params['experiment'] != null &&
        params['experiment'] != currentSciNoteExperiment) {
      currentSciNoteExperiment = sciNoteExperimentRegister.entries
          .firstWhere((element) => element.value == params['experiment'],
              orElse: null)
          .key;
      currentSciNoteExperimentName = sciNoteExperimentRegister.entries
          .firstWhere((element) => element.value == params['experiment'],
              orElse: null)
          .value;
      await setActiveSciNoteExperiment(currentSciNoteExperiment);
    }
  }

  @override
  void refreshPageData() {
    return;
  }
}
