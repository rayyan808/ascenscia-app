import 'dart:async';
import 'dart:io';

import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/app_errors.dart';
import 'package:ascenscia/app/data/api/notebooks/notebook_interface.dart';
import 'package:ascenscia/app/data/models/experiment_collection.dart';
import 'package:ascenscia/app/data/models/experiment_model.dart';
import 'package:ascenscia/app/data/models/note_model.dart';
import 'package:ascenscia/app/services/elementa_service.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notes_service.dart';
import 'package:ascenscia/app/services/timeline_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:html/parser.dart';
import 'package:sprintf/sprintf.dart';

import '/app/app_api_url.dart';
import '/app/app_config.dart';
import '../../models/protocol_model.dart';
import '../../models/sample_model.dart';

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
  String experimentQuery = AppApiUrl.experiments;
  String searchQuery = AppApiUrl.search;
  late String rootUrl;
  @override
  void initialize(TimelineService t, NetworkService x, ElementaService y,
      NotesService z, String root,
      [args]) {
    timelineService = t;
    networkService = x;
    notesService = z;
    rootUrl = root;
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
          "authenticaton failure", {'token': token, 'error': e.toString()});
      return false;
    }
  }

  /* Obtain and store the users available studies */
  Future<bool> getStudies() async {
    var query = AppApiUrl.studies;
    if (currentProject != null) {
      query += sprintf("?projectID=%s", [currentProject]);
    }
    var res = (await networkService.get(query));
    print(res.statusCode);
    var studies = res.data;
    debugPrint("Refreshing studies using projectID $currentProject");
    print(query);
    studyRegister = {};
    for (var p in studies['data']) {
      studyRegister.addAll({p['studyID']: p['name']});
    }
    debugPrint("New study Register \n $studyRegister");
    experimentCollection!.studies = studyRegister;
    print(experimentCollection!.studies);
    return studyRegister.entries.length > 0;
  }

  /* Obtain and store the users available projects */
  Future<bool> getProjects() async {
    //var query = AppApiUrl.projects;
    //if(currentStudy != null) query += sprintf("&projectID=%s",[currentStudy]);
    var projects =
        (await networkService.get(sprintf(AppApiUrl.projects, []))).data;
    projectRegister = {};
    for (var p in projects['data']) {
      projectRegister.addAll({p['projectID']: p['longName']});
    }
    experimentCollection!.projects = projectRegister;
    return projectRegister.entries.length > 0;
  }

  /* Obtain and Store the users available groups post-authentication */
  Future<bool> getGroups() async {
    var groups = await networkService.get(sprintf(AppApiUrl.groups, []));
    if (groups.statusCode == 401) {
      reportEvent("AUTHORIZATION FAILED", {'api': 'ElabJournal'});
      return false;
    }
    for (var g in groups.data['data']) {
      groupRegister.addAll({g['groupID']: g['name']});
    }
    experimentCollection!.groups = groupRegister;
    return true;
  }

  /* Use experiment projectID to obtain project name */
  Future<dynamic> getProjectName(dynamic x) async {
    var projectResponse =
        await networkService.get(sprintf(AppApiUrl.project, [x]));
    return projectResponse.data['data'][0]['longName'];
  }

  Future<dynamic> getActiveGroup() async {
    var activeResponse =
        (await networkService.get(sprintf(AppApiUrl.activeGroups, []))).data;
    return activeResponse['groupID'];
  }

  Future<bool> setActiveGroup(dynamic groupID) async {
    MapEntry<dynamic, String> group = groupID;
    debugPrint("ASSIGNING NEW ACTIVE GROUP AS ${group.key}");
    var activationResponse = (await networkService
        .put(sprintf(AppApiUrl.activeGroups, []), body: group.key));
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
    debugPrint("Getting Experiments from ELABJOURNAL");
    Map<String, dynamic> collectionResponse;
    List<ExperimentModel> experimentList = [];
    buildQuery();
    var res1 =
        await networkService.get(sprintf(experimentQuery, [currentPage]));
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
        var groupID = v['groupID'];
        v['studyID'] = studyRegister[v[
            'studyID']]; //Assign the study ID's name from register ///getGroupName(v['studyID']);
        ExperimentModel m = ExperimentModel.fromJson(v);
        m.groupName = groupRegister[m.groupID]!;
        experimentList.add(m);
        // debugPrint("Added Experiment with ${experimentList.last.projectID} and  ${experimentList.last.studyID} inside Group ${m.groupName}");
      }
      //  debugPrint('the experiment with name ${v['name']} has the projectname ${projectResponse.data['data'][0]['longName']} and the study name ${studyResponse.data['data'][0]['name']} ');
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
    var res1 =
        await networkService.get(sprintf(searchQuery, [currentPage, query]));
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
        var groupID = v['groupID'];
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
        "[PROTOCOL API] Getting all protocols for experiment ${experimentModel.experimentID}");
    //Reset the experiment models protocols and make new list
    experimentModel.protocols = [];
    List<ProtocolModel> protocolList = [];
    var response = await networkService
        .get(sprintf(AppApiUrl.sections, [experimentModel.experimentID]));
    var sections = response.data["data"] as List;
    var protocolSections =
        sections.where((element) => element['sectionType'] == "PROCEDURE");
    var listedProcs = protocolSections.toList();
    // sort protocols based on elab order
    listedProcs.sort((a, b) => (a['order'] as int).compareTo(b['order'] as int));


    // IF THERE ARE NO PROCEDURE SECTIONS

    if (listedProcs.length == 0) {
      ProtocolModel y = ProtocolModel(descriptions: ["NO PROTOCOL FOUND"]);
      protocolList.add(y);
      return protocolList;
    }
    for (var element in listedProcs) {
      // var element = listedProcs[i];
      var expJournalID = element["expJournalID"];
      var response = await networkService
          .get(sprintf(AppApiUrl.sectionContent, [expJournalID]));
      // CHECK FOR CALULATED VALUES AND GET ORIGINAL PROTOCOL FOR VALUES

      var checkIfContainsCalculatedValues =
          response.data.toString().contains('protVar');
      if (checkIfContainsCalculatedValues) {
        print(
            'THIS EXPERIMENT HAS CALCULATED VALUES ${checkIfContainsCalculatedValues}');
        var protVersionID = response.data["meta"][0]['val'];
        debugPrint('prot version ID = $protVersionID');
        await getCalculatedValuesProtocol(protVersionID);
      }

      // PARSING TEXT PROTOCOL FOR VOICE ASSISTANT

      if (response.data["contents"] != null) {
        debugPrint("PARSING PROTOCOL");
        List<String> steps = await convert(response.data["contents"]);
        ProtocolModel y = ProtocolModel(descriptions: steps);
        y.name = element['sectionHeader'];
        y.expJournalID = element['expJournalID'].toString();
        debugPrint('adding protocol');
        protocolList.add(y);
      }
    }
    return protocolList;
  }

  @override
  Future<List<SampleModel>> getSamples(ExperimentModel model) async {
    var experimentID = model.experimentID;
    var response =
        await networkService.get(sprintf(AppApiUrl.sections, [experimentID]));

    var sections = response.data["data"] as List;
    var section = sections.firstWhere(
        (element) => element["sectionType"] == "SAMPLESIN",
        orElse: () => null);
    if (section == null) return [];
    var expJournalID = section["expJournalID"];
    response =
        await networkService.get(sprintf(AppApiUrl.samples, [expJournalID]));
    List<SampleModel> samples = [];
    if (response.data != null) {
      var sample = List<dynamic>.from(response.data['data']);
      for (var i = 0; i < sample.length; i++) {
        var sample = response.data['data'][i];
        //USE BARCODE TO GENERATE MODEL
        var sampleResponse = await networkService
            .get(sprintf(AppApiUrl.samplesFromBarcodes, [sample['barcode']]));
        SampleModel sampleModel =
            SampleModel.fromJson(sampleResponse.data['data'][0]);
        samples.add(sampleModel);
        print(sampleModel.toJson());
      }
      print("Samples length at ELab: ${samples}");
      return samples;
    }
    debugPrint('No samples found for this experiment!');
    return [];
  }

  @override
  Future<String> getOriginalProtocol(ExperimentModel model) async {
    print(
        "[PROTOCOL API] Getting origina protocol for experiment ${model.experimentID}");
    //Reset the experiment models protocols
    String url = "";
    var response = await networkService
        .get(sprintf(AppApiUrl.sections, [model.experimentID]));
    var sections = response.data["data"] as List;
    var protocolSections =
        sections.where((element) => element['sectionType'] == "PROCEDURE");
    var listedProcs = protocolSections.toList();
    if (listedProcs.length == 0) return "";
    for (int i = 0; i < protocolSections.length; i++) {
      var element = listedProcs[i];
      var expJournalID = element["expJournalID"];
      var response = await networkService
          .get(sprintf(AppApiUrl.sectionContent, [expJournalID]));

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
  Future<List<List>> getTables(ExperimentModel model) async {
    var experimentID = model.experimentID;
    var response =
        await networkService.get(sprintf(AppApiUrl.sections, [experimentID]));

    var sections = response.data["data"] as List;
    var section = sections.firstWhere(
        (element) => element["sectionType"] == "DATATABLE",
        orElse: () => null);
    if (section == null) return [];
    var expJournalID = section["expJournalID"];
    response =
        await networkService.get(sprintf(AppApiUrl.tables, [expJournalID]));
    if (response.data != null) {
      List<List> table = [];
      debugPrint('${response.data}');
      response.data.forEach((row) => {print(row), table.add(row.toList())});
      return table;
    }
    debugPrint('No table found for this experiment!');
    return [];
  }

  // @override
  // Future<Image> getExcel(ExperimentModel model) async {
  //   var experimentID = model.experimentID;
  //   var response =
  //       await networkService.get(sprintf(AppApiUrl.sections, [experimentID]));
  //   var sections = response.data["data"] as List;
  //   var section = sections.firstWhere(
  //       (element) => element["sectionType"] == "CUSTOM",
  //       orElse: () => null);
  //   if (section == null) return [];
  //   var expJournalID = section["expJournalID"];
  //   response = await networkService
  //       .get(sprintf(AppApiUrl.excelPreview, [expJournalID]));
  //   if (response.data != null) {
  //     return response.data;
  //   }
  //   debugPrint('No excel found for this experiment!');
  //   return;
  // }

  @override
  Future<List<String>> getCustomSections(ExperimentModel model) async {
    var experimentID = model.experimentID;
    List<String> expJournalIDList = [];
    var response =
        await networkService.get(sprintf(AppApiUrl.sections, [experimentID]));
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

  Future<bool> sendNotesToServer(ExperimentModel experimentModel) async {
    dynamic experimentID = experimentModel.experimentID;
    // Sending notes count is used to check if it is the last note
    int sendingNotesCount = 0;
    int notesLen = checkLengthNotesElab();
    DateTime currentDate = DateTime.now();
    String onlyDate = '${currentDate.year}-${currentDate.month}-${currentDate.day}';

    // SETUP CATEGORIES FOR PROTOOCOLS IN EXPERIMENT
    List<Map<String,String>> noteCategories = [{"General Ascenscia Notes" : ""}];
      
    experimentModel.protocols.forEach((element) {
        noteCategories.add({element.name: ""});
      });
      print(noteCategories);

    /// FIRST SEND THE IMAGE NOTES
    try {
      for (var note in notes) {
        if (note.serverState == NoteModelServerState.sent) {
          debugPrint('note that was sent found!');
        } else {
          if (note.isImage == true) {
            debugPrint("Image note found, throwing through notes api..");
            await createImageNote(note, experimentID).then((value) {
              note.serverState = NoteModelServerState.sent;
              controller.add(note);
            }).catchError((onError) {
              note.serverState = NoteModelServerState.failed;
              controller.add(note);
              throw new Exception();
            });
          }
        }
      }
    } on PlatformException catch (ex) {
      print(ex.message);
    }

    // FOR THE REMAINING TEXT NOTES, SORT STEPNOTES BY PROTOCOL NAME, AND ADD GENERAL NOTES TOGETHER
    try {      
      for (var note in notes) {
        if (note.serverState == NoteModelServerState.sent ||
            note.serverState == NoteModelServerState.editedSent) {
          debugPrint('note that was sent found!');
        } else {
          if(!note.isStepNote) {
                noteCategories[0]['General Ascenscia Notes'] = noteCategories[0]['General Ascenscia Notes']! + note.elabFormatting();
          }
          // IF STEPNOTE, MATCH TO PROTOCOL NAME IN MAPPING AND COMBINE TEXT ELSE PUT IN GENERAL
          noteCategories.forEach((protocolNameMap) {
              print(protocolNameMap.keys);
              print(note.protocolName);
              if(protocolNameMap.keys.contains(note.protocolName)){
                print('got a match! ${note.protocolName} + ${protocolNameMap.keys}');
                protocolNameMap[note.protocolName] = protocolNameMap[note.protocolName]! + note.elabFormatting();
              }
           });
        
          sendingNotesCount++;
          if (sendingNotesCount == notesLen) {
            noteCategories.forEach((element) async {
            var cleanedValue = element.values.toString().substring(1, element.values.toString().length - 1);
            var cleanedKey =  element.keys.toString().substring(1, element.keys.toString().length - 1);
            if(cleanedValue != ""){
              print("ELEMENT CALLED");
            await createNote(experimentID, cleanedValue, "Ascenscia Notes for $cleanedKey at ${onlyDate}")
                .then((value) {}).catchError((onError) {
              note.serverState = NoteModelServerState.failed;
              controller.add(note);
              throw new Exception();
            });
            }});
          }
        var setToSent = await setNotesToSent(notes);
        }
        timelineService.noteSent(note.audioLength);
      }
      elementaService.createEvent('send_to_eln', {});
      return true;
    } on PlatformException catch (ex) {
      print(ex.message);
      return false;
    }
  }

  Future<bool> createNote(experimentID, descriptions, String sectionHeader) async {
    debugPrint('the descriptions are' + descriptions);
    var response = await networkService.post(
        sprintf(AppApiUrl.sections, [experimentID]),
        body: {"sectionType": "PARAGRAPH", "sectionHeader": sectionHeader});
    var expJournalID = response.data;
    response = await networkService.put(
        sprintf(AppApiUrl.sectionContent, [expJournalID]),
        body: {"contents": descriptions.toString()});
    return true;
  }

  @override
  void reportEvent(String eventName, Map<String, dynamic> params) {
    params.addAll({'api': 'ElabJournal'});
    elementaService.createEvent(eventName, params);
  }

  Future<bool> createImageNote(NoteModel note, experimentID) async {
    List<int> postData = File(note.audioFile).readAsBytesSync();
    var response2 = await networkService
        .post(sprintf(AppApiUrl.sections, [experimentID]), body: {
      "sectionType": "IMAGE",
      "sectionHeader": "Ascenscia Photo Note"
    }, headers: {
      "contentType": 'application/json'
    }).then((response) => {
              debugPrint('first response: $response'),
              networkService
                  .postImg(
                    sprintf(AppApiUrl.images, [
                      response.data,
                      note.audioFile
                          .substring(note.audioFile.lastIndexOf('/') + 1),
                      note.imageCaption
                    ]),
                    body: Stream.fromIterable(
                        postData.map((e) => [e])),                   //create a Stream<List<int>>
                    headers: {'Content-Type': 'image/jpeg'}
                  )
                  .then((value) => {
                        debugPrint('the reponse after image upload was: $value')
                      })
                  .whenComplete(() => {debugPrint("FINALLY.")})
            });

    return true;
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
      getStudies();
    } else if (params['project'] != null && params['project'] != currentProject)
      currentProject = projectRegister.entries
          .firstWhere((element) => element.value == params['project'],
              orElse: null)
          .key;
    await getStudies();
    if (params['study'] == 'Any') {
      currentStudy = null;
    }
    if (params['study'] != null && params['study'] != currentStudy)
      currentStudy = studyRegister.entries
          .firstWhere((element) => element.value == params['study'],
              orElse: null)
          .key;
    //  experimentQuery = sprintf(experimentQuery, [currentPage, currentProject, currentStudy]);
  }

  void buildQuery() {
    experimentQuery = sprintf(AppApiUrl.experiments, [currentPage]);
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

  Future<List<String>> convert(contents) async {
    var document = parse(contents);
    var steps = document.getElementsByClassName("step");
    List<String> protocols = [];
    steps.forEach((element) {
      // IF THE STEP IS AN ATTACHMENT, IT DOES NOT HAVE A STEP TITLE
      var checkIfNotAttachement =
          element.getElementsByClassName('stepTitle').length > 0;
      if (checkIfNotAttachement == true) {
        var string = element.getElementsByClassName("stepTitle")[0].innerHtml;
        var stepName = element.getElementsByClassName("stepName")[0].innerHtml;
        // if (stepName.toString().contains('Step')) {
        string +=
            " " + element.getElementsByClassName("stepContents")[0].innerHtml;
        string = string.replaceAll(RegExp("\<(.*?)\>"), "");
        string = string.replaceAll("\n", " ");
        string = string.replaceAll("&nbsp;", " ");
        string = string.replaceAll("&amp;", "&");
        string = string.replaceAll("&gt;", ">");
        string = string.replaceAll("&lt;", "<");
        protocols.add(string);
        // }
      }
    });
    return protocols;
  }

  int checkLengthNotesElab() {
    var count = 0;
    for (var note in notes) {
      if (note.isImage == false &&
          note.serverState != NoteModelServerState.sent) {
        count++;
      }
    }
    debugPrint('the count is $count');
    return count;
  }

  Future<bool> setNotesToSent(notes) async {
      for (var note in notes) {
        if (note.serverState == NoteModelServerState.editedNotSent) {
                  print('found one');
                  note.serverState = NoteModelServerState.editedSent;
                  controller.add(note);
          } else if(note.serverState == NoteModelServerState.unsent) {
                  print('found unsent');
                  note.serverState = NoteModelServerState.sent;
                  controller.add(note);
                } else {
                  debugPrint('FOUND CORRPUTED NOTE');
                }
      }
    return true;
  }

  Future<String> getCalculatedValuesProtocol(protVersion) async {
    var response = await networkService
        .get(sprintf(AppApiUrl.protocolVersion, [protVersion]));
    debugPrint('RESPONSE FROM PROTVERSION: ${response.data["appViewURL"]}');

    if (response.data != null) {
      return response.data["appViewURL"];
    } else {
      return "";
    }
  }
}


