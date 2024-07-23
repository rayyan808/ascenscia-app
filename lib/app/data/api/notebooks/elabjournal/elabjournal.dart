import 'dart:async';
import 'dart:convert';
import 'dart:io';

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
import 'package:flutter/foundation.dart';
import 'package:html/dom.dart';
import 'package:html/parser.dart';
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
    try {
      var authed = await getGroups();
      return authed ? await getProjects() && await getStudies() : false;
    } catch (e) {
      //Any sort of throw should cancel authentication process
      reportEvent(
          "authenticaton failure", {'token': "token", 'error': e.toString()});
      return false;
    }
  }

  /* Obtain and store the users available studies */
  Future<bool> getStudies() async {
    var query = rootURL + ElabJournalAPI.studies;

    if (currentProject != null) {
      query += sprintf("?projectID=%s", [currentProject]);
    }

    debugPrint(query);
    var res =
        (await networkService.get(query, headers: {'Authorization': token}));
    print(res.statusCode);
    var studies = res.data;
    debugPrint("Refreshing studies using projectID $currentProject");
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
    //var query = ElabJournalAPI.projects;
    //if(currentStudy != null) query += sprintf("&projectID=%s",[currentStudy]);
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
    debugPrint("ASSIGNING NEW ACTIVE GROUP AS ${group.key}");
    var activationResponse = (await networkService.put(
        sprintf(rootURL + ElabJournalAPI.activeGroups, []),
        body: group.key,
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
        m.groupName = groupRegister[m.groupID]!;
        experimentList.add(m);
      }
    }
    if (experimentCollection == null) {
      //First Page = 0
      experimentCollection =
          ExperimentCollection.fromExperimentList(experimentList);
    } else {
      debugPrint(
          "Adding Page $currentPage to pre-existing Experiment Collection");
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
    print(collectionResponse);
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
    var protocolSections =
        sections.where((element) => element['sectionType'] == "PROCEDURE");
    var listedProcs = protocolSections.toList();
    // sort protocols based on elab order
    listedProcs
        .sort((a, b) => (a['order'] as int).compareTo(b['order'] as int));

    // IF THERE ARE NO PROCEDURE SECTIONS

    if (listedProcs.length == 0) {
      ProtocolModel y = ProtocolModel(descriptions: [ProtocolStepModel(textContent: "NO PROTOCOL FOUND")]);
      protocolList.add(y);
      return protocolList;
    }
    for (var element in listedProcs) {
      // var element = listedProcs[i];
      var expJournalID = element["expJournalID"];
      var response = await networkService.get(
          sprintf(rootURL + ElabJournalAPI.sectionContent, [expJournalID]),
          headers: {'Authorization': token});
      // CHECK FOR CALULATED VALUES AND GET ORIGINAL PROTOCOL FOR VALUES

      var checkIfContainsCalculatedValues =
          response.data.toString().contains('protVar');
      if (checkIfContainsCalculatedValues) {
        var protVersionID = response.data["meta"][0]['val'];
        await getCalculatedValuesProtocol(protVersionID);
      }

      // PARSING TEXT PROTOCOL FOR VOICE ASSISTANT

      if (response.data["contents"] != null) {
        print("LETS GO");

        List<ProtocolStepModel> protocolStepList = await convert(response.data["contents"]);
        ProtocolModel y = ProtocolModel(descriptions: protocolStepList);
        y.name = element['sectionHeader'];
        y.expJournalID = element['expJournalID'].toString();
        protocolList.add(y);
      }
    }
    return protocolList;
  }

  List<List<String>> getTableData(Element element){
     if (element.localName == 'table') {
          print("TABLE FOUND IN TABLE SECTION");
          print(element);
          final rows = element.querySelectorAll('tr');
          var tableData = rows.map((row) {
          final cells = row.querySelectorAll('th, td');
          return cells.map((cell) => cell.text).toList();
        }).toList();
        return tableData;
     } else {
        return [];
     }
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
                SampleModel sampleModel =
                    SampleModel.fromJson(sampleResponse.data['data'][0]);
                samples.add(sampleModel);
              }
            } catch (e) {
              debugPrint("Error fetching sample: $e");
              // Continue to the next sample if there is an error fetching this one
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
        debugPrint('prot version ID = $protVersionID');
        url = await getCalculatedValuesProtocol(protVersionID);
        return url;
      }
    }
    debugPrint('No calculated protocol found!');
    return "";
  }

  @override
  Future<List<TableModel>> getTables(ExperimentModel model) async {
    var experimentID = model.experimentID;
    List<TableModel> tableList = [];
    try {
      var response = await networkService.get(
          sprintf(rootURL + ElabJournalAPI.sections, [experimentID]),
          headers: {'Authorization': token});
      var sections = response.data["data"] as List;
      var tableSections = sections
          .where((section) => section["sectionType"] == "DATATABLE")
          .toList();
      if (tableSections.isEmpty) {
        return [];
      }
      for (var section in tableSections) {
        var expJournalID = section["expJournalID"];
        response = await networkService.get(
            sprintf(rootURL + ElabJournalAPI.tables, [expJournalID]),
            headers: {'Authorization': token});
        if (response.data != null) {
          List<dynamic> tableData = [];
          List<dynamic> rowedMatrix = List.from(response.data);
          var numberOfColumns = rowedMatrix[0].length;
          var numberOfRows = rowedMatrix.length;
          List<dynamic> matrix = rowedMatrix.expand((row) => row).toList();
          response.data.forEach((row) => {tableData.add(row.toList())});
          var table = TableModel(
              elnReference : expJournalID,
              name: section['sectionHeader'],
              isReadOnly: false,
              matrix: matrix,
              numberOfColumns: numberOfColumns,
              numberOfRows: numberOfRows);
          tableList.add(table);
        }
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
    //debugPrint('SECTIONS ARE');
    //print(sections);
    var customSections =
        sections.where((element) => element["sectionType"] == "CUSTOM");
    var list = customSections.toList();
    if (list.length == 0) return [];
    for (int i = 0; i < list.length; i++) {
      var expID = list[i]["expJournalID"].toString();
      expJournalIDList.add(expID);
    }
    print(customSections);
    return expJournalIDList;
  }

  Future<bool> sendTableToServer(ExperimentModel experimentModel, TableModel tableModel) async { 
    try {
      var table = createListOfLists(tableModel.matrix, tableModel.numberOfColumns);
      var response = await networkService.put(
        sprintf(rootURL + ElabJournalAPI.tables, [tableModel.elnReference]),
        body: json.encode(table),
        headers: {"contentType": 'application/json', 'Authorization': token});
      print(response.statusMessage);
      if(response.statusCode == 204){
        return true;
      } else {
        return false;
      }
    } catch (e) {
      throw ELNTableSendingFailed(e.toString());
    }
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

    Map<String, String> noteCategories = {"General Ascenscia Notes": ""};

    experimentModel.protocols.forEach((element) {
      noteCategories[element.name] = "";
    });

    var photoNotes = notes
        .where((n) => n.isImage && n.serverState != NoteModelServerState.sent);
    var textNotes = notes
        .where((n) => !n.isImage && n.serverState != NoteModelServerState.sent);

    for (var note in photoNotes) {
      var uploaded = await createImageNote(note, experimentID);
      if (uploaded) {
        note.serverState = NoteModelServerState.sent;
      } else {
        note.serverState = NoteModelServerState.failed;
        controller.add(note);
      }
    }

    for (var note in textNotes) {
      if (note.isStepNote) {
        noteCategories[note.protocolName] =
            noteCategories[note.protocolName]! + note.htmlFormatting();
      } else {
        noteCategories['General Ascenscia Notes'] =
            noteCategories['General Ascenscia Notes']! + note.htmlFormatting();
      }
    }

    var aggregatedNotes = noteCategories.entries.toList();
    for (var i = 0; i < aggregatedNotes.length; i++) {
      var noteValue = aggregatedNotes[i].value;
      if (noteValue.isNotEmpty) {
        var keyValue = aggregatedNotes[i].key;
        var uploaded = await createNote(experimentID, noteValue,
            "Ascenscia Notes for $keyValue at $dayMonthYear");
        textNotes
            .where((n) =>
                n.protocolName == keyValue ||
                keyValue == "General Ascenscia Notes")
            .forEach((n) {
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
    elementaService.createEvent('send_to_eln', {});
    return;
  }

  Future<bool> createNote(
      experimentID, descriptions, String sectionHeader) async {
    debugPrint('the descriptions are' + descriptions);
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

  @override
  void reportEvent(String eventName, Map<String, dynamic> params) {
    params.addAll({'api': 'ElabJournal'});
    elementaService.createEvent(eventName, params);
  }

  Future<bool> createImageNote(NoteModel note, experimentID) async {
    List<int> postData = File(note.audioFile).readAsBytesSync();
    var response = await networkService.post(
        sprintf(rootURL + ElabJournalAPI.sections, [experimentID]),
        body: {"sectionType": "IMAGE", "sectionHeader": "Ascenscia Photo Note"},
        headers: {"contentType": 'application/json', 'Authorization': token});

    var uploadStatus = await networkService.postImg(
        sprintf(rootURL + ElabJournalAPI.images, [
          response.data,
          note.audioFile.substring(note.audioFile.lastIndexOf('/') + 1),
          note.imageCaption
        ]),
        body: Stream.fromIterable(
            postData.map((e) => [e])), //create a Stream<List<int>>
        headers: {'Content-Type': 'image/jpeg', 'Authorization': token});
    return uploadStatus.statusCode == 200;
  }

  @override
  Future<void> setQueryParameters(Map<dynamic, String> params) async {
    //   if(params['page'] != null) { currentPage = int.parse(params['page']!); debugPrint("New Page $currentPage"); }
    if (params['group'] != null && params['group'] != currentGroup) {
      currentGroup = params['group'];
      dynamic newGroupID = groupRegister.entries
          .firstWhere((element) => element.value == currentGroup);
      setActiveGroup(newGroupID);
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
    await getStudies();
    if (params['study'] == 'Any') {
      currentStudy = null;
    }
    if (params['study'] != null && params['study'] != currentStudy)
      currentStudy = studyRegister.entries
          .firstWhere((element) => element.value == params['study'],
              orElse: null)
          .key;
    // experimentQuery =
    //   sprintf(experimentQuery, [currentPage, currentProject, currentStudy]);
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
    debugPrint("Using query: $experimentQuery");
  }

  void resetPageData() {
    currentPage = 0;
    experimentCollection!.projects = {};
    experimentCollection!.studies = {};
    experimentCollection!.data = [];
  }

  Future<List<ProtocolStepModel>> convert(contents) async {
    var document = parse(contents);
    var steps = document.getElementsByClassName("step");
    List<ProtocolStepModel> protocolSteps = [];
    steps.forEach((element) {
      ProtocolStepModel protocolStep = new ProtocolStepModel(textContent: "");
      
      try{
              // Find the table
      Element? table = document.querySelector('table');
      // Initialize the list to store table data
      List<List<String>> tableData = [];
      if (table != null) {
        // Extract rows
        List<Element> rows = table.querySelectorAll('tr');

        for (Element row in rows) {
          List<Element> cells = row.querySelectorAll('td');
          List<String> rowData = cells.map((cell) => cell.text.trim()).toList();
          tableData.add(rowData);
        }
        protocolStep.tableData = new TableModel(name: "Protocol step table", isReadOnly: false, matrix: tableData, numberOfColumns: tableData[0].length, numberOfRows: tableData.length);
        }
        }catch(e){
          print(e);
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
}
