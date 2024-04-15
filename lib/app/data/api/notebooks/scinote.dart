import 'package:ascenscia/app/app_api_url.dart';
import 'package:ascenscia/app/app_config.dart';
import 'package:ascenscia/app/data/api/notebooks/notebook_interface.dart';
import 'package:ascenscia/app/data/models/experiment_collection.dart';
import 'package:ascenscia/app/data/models/experiment_model.dart';
import 'package:ascenscia/app/data/models/protocol_model.dart';
import 'package:ascenscia/app/data/models/sample_model.dart';
import 'package:ascenscia/app/services/elementa_service.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notes_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/services/timeline_service.dart';
import 'package:ascenscia/app/utilities/networking/SciNoteInterceptor.dart';
import 'package:flutter/foundation.dart';
import 'package:googleapis/appengine/v1.dart';
import 'package:sprintf/sprintf.dart';

class SciNote implements NotebookInterface {
  @override
  late int currentPage;
  Map<dynamic, String> teamRegister = {};
  Map<dynamic, String> projectRegister = {};
  Map<dynamic, String> sciNoteExperimentRegister = {};

  dynamic currentTeam; //Stringed Int
  dynamic currentProject; //Stringed Int
  dynamic currentProjectName;
  dynamic currentSciNoteExperiment;
  dynamic currentSciNoteExperimentName;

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
  late SciNoteInterceptor apiService;

  @override
  late TimelineService timelineService;

  @override
  late dynamic token;
  late String rootUrl;

  @override
  Future<bool> authenticate() async {
    try {
      var authed = await getTeams();
      debugPrint("AUTHED $authed");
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
    var teams = await apiService.get(
        AppConfig.rootUrl + SciNoteApi.v1 + SciNoteApi.teams,
        headers: {'Authorization': 'Bearer ' + token});

    if (teams.statusCode != 200) {
      debugPrint("[SCINOTE INTERFACE] FAILED TO GET TEAMS");
      reportEvent("AUTHORIZATION FAILED", {'api': 'SciNote'});
      return false;
    }
    for (var g in teams.data['data']) {
      print(g);
      teamRegister.addAll({g['id']: g['attributes']['name']});
      print(teamRegister);
    }
    experimentCollection!.teams = teamRegister;
    print("TEAMREGISTER $teamRegister");
    print("COLLECTION ${experimentCollection!.teams}");
    // SET THE FIRST TEAM AS STANDARD
    if (teamRegister.keys.toList().isNotEmpty) {
      currentTeam = experimentCollection!.teams.keys.toList().first;
    }
    return true;
  }

  Future<bool> setActiveTeam(dynamic teamId) async {
    currentTeam = teamId;
    debugPrint("ASSIGNING NEW ACTIVE TEAM AS $teamId");
    experimentCollection!.data = []; //Empty the previous search results
    await getProjects();
    await getSciNoteExperiments();
    return true;
  }

  Future<bool> setActiveProject(dynamic teamId) async {
    //TODO
    return true;
  }

  Future<bool> setActiveSciNoteExperiment(dynamic teamId) async {
    // TODO
    return true;
  }

  /* Obtain and store the users available projects */
  Future<bool> getProjects() async {
    projectRegister = {};
    debugPrint("GETTING PROJECTS");
    var query = AppConfig.rootUrl + SciNoteApi.v1;
    if (currentTeam != null) {
      query += "teams/$currentTeam/";
    }
    var requestUrl = query + SciNoteApi.projects;
    try {
      var projects = await apiService
          .get(requestUrl, headers: {'Authorization': 'Bearer ' + token});
      for (var p in projects.data['data']) {
        projectRegister.addAll({p['id']: p['attributes']['name']});
      }
      experimentCollection!.projects = projectRegister;
      if (projectRegister.keys.toList().isNotEmpty) {
        currentProject = projectRegister.keys.toList().first;
        currentProjectName = projectRegister.values.toList().first;
      }
    } catch (e) {
      print(e.toString());
    }
    return projectRegister.entries.length > 0;
  }

  // @TODO: FIND SUITABLE NAME FOR THIS
  Future<bool> getSciNoteExperiments() async {
    debugPrint("GETTING EXPERIMENTS");
    sciNoteExperimentRegister = {};
    var query = AppConfig.rootUrl + SciNoteApi.v1;
    if (currentProject != null && currentTeam != null) {
      query += "teams/$currentTeam/projects/$currentProject/";
    }

    var res = await apiService.get(query + SciNoteApi.experiments,
        headers: {'Authorization': 'Bearer ' + token});
    print(res.statusCode);
    var sciNoteExperiments = res.data;
    debugPrint("Refreshing tasks using project $currentProject");
    print(query);
    for (var p in sciNoteExperiments['data']) {
      sciNoteExperimentRegister.addAll({p['id']: p['attributes']['name']});
    }
    experimentCollection!.sciNoteExperiments = sciNoteExperimentRegister;
    if (sciNoteExperimentRegister.keys.toList().isNotEmpty) {
      currentSciNoteExperiment = sciNoteExperimentRegister.keys.toList().first;
      currentSciNoteExperimentName =
          sciNoteExperimentRegister.values.toList().first;
    }
    debugPrint("GOT ALL THE FIRSTS");
    debugPrint("CURRENT TEAM $currentTeam");
    debugPrint("CURRENT PROJECT $currentProject");
    debugPrint("CURRENT SCINOTE EXP $currentSciNoteExperiment");
    return sciNoteExperimentRegister.entries.length > 0;
  }

  // IN SCINOTE, EXPERIMENTS -> TASKS (AND EXPERIMENTS ARE WHAT STUDIES ARE IN ELAB)
  @override
  Future<ExperimentCollection> getExperiments() async {
    debugPrint("Getting Experiments (tasks) from SCINOTE");
    buildQuery(false);
    var res = await apiService
        .get(experimentQuery, headers: {'Authorization': 'Bearer ' + token});
    print(res.data['data']);
    experimentCollection = new ExperimentCollection.fromSciNoteJson(
        res.data['data'], currentProjectName, currentSciNoteExperimentName);
    experimentCollection!.teams = teamRegister;
    experimentCollection!.projects = projectRegister;
    experimentCollection!.sciNoteExperiments = sciNoteExperimentRegister;
    return experimentCollection!;
  }

  void buildQuery(bool useV2) {
    if (useV2) {
      experimentQuery = AppConfig.rootUrl + SciNoteApi.v2;
    } else {
      experimentQuery = AppConfig.rootUrl + SciNoteApi.v1;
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
    debugPrint("Using query: $experimentQuery");
  }

  String buildProtocolQuery(
      bool checklist, bool checklistItems, ExperimentModel experimentModel,
      [dynamic stepID, dynamic checklistID]) {
    buildQuery(true);
    var protocolStepsQuery = experimentQuery;

    protocolStepsQuery += experimentModel.experimentID.toString();
    protocolStepsQuery += "/";
    protocolStepsQuery += sprintf(
        SciNoteApi.protocols, [experimentModel.experimentID.toString()]);

    debugPrint("UNTIL PROTOCOLS");
    debugPrint(protocolStepsQuery);

    if (checklist) {
      // RETURNS ALL CHECKLISTS
      protocolStepsQuery += "/";
      protocolStepsQuery += stepID;
      protocolStepsQuery += "/";
      protocolStepsQuery += SciNoteApi.checklists;

      debugPrint("UNTIL CHECKLISTS");
      debugPrint(protocolStepsQuery);
    }
    if (checklistItems) {
      // RETURNS ALL CHECKLIST ITEMS
      protocolStepsQuery += "/";
      protocolStepsQuery += checklistID;
      protocolStepsQuery += "/";
      protocolStepsQuery += SciNoteApi.checklistItems;

      debugPrint("UNTIL CHECKLIST ITEMS");
      debugPrint(protocolStepsQuery);
    }
    return protocolStepsQuery;
  }

  @override
  Future<String> getOriginalProtocol(ExperimentModel experimentModel) {
    // TODO: implement getOriginalProtocol
    throw UnimplementedError();
  }

  @override
  Future<List<ProtocolModel>> getProtocols(
      ExperimentModel experimentModel) async {
    debugPrint(
        "[SCINOTE] Getting all protocols for experiment ${experimentModel.experimentID}");
    //Reset the experiment models protocols and make new list
    experimentModel.protocols = [];
    List<ProtocolModel> protocolList = [];

    // TOP LEVEL, ASCENSCIA PROTOCOL (FOR SCINOTE CALLED STEPS)
    var requestUrl = buildProtocolQuery(false, false, experimentModel);
    var protocols = await apiService
        .get(requestUrl, headers: {'Authorization': 'Bearer ' + token});
    print(protocols.data['data']);
    print(protocols.data['data'].length);
    for (var p in protocols.data['data']) {
      // PRINT ID
      print("ID AND NAME FOUND");
      print(p['id']);
      print(p['attributes']['name']); // THIS SHOULD BE PROTOCOL NAME
      // CHECK HERE IF WE HAVE CHECKLISTS
      if (p['relationships']['checklists']['data'].toString() != "[]") {
        // IT HAS A CHECK LIST, WHICH IS OUR PROTOCOL STEPS
        debugPrint("HAS A CHECKLIST!");
        debugPrint(p['relationships']['checklists']['data'].toString());
        var stepID = p['id'];
        requestUrl = buildProtocolQuery(true, false, experimentModel, stepID);
        var checkLists = await apiService
            .get(requestUrl, headers: {'Authorization': 'Bearer ' + token});
        print(checkLists.data['data']);
        // FOR ALL CHECKLISTS GET THE STEPS AND ADD IN DESCRIPTIONS FOR PROTOCOL MODEL
        for (var checklist in checkLists.data['data']) {
          List<String> protSteps = [];
          debugPrint("GETTING CHECKLIST STEPS!");
          var checklistID = checklist['id'];
          requestUrl = buildProtocolQuery(
              true, true, experimentModel, stepID, checklistID);
          var checkListSteps = await apiService
              .get(requestUrl, headers: {'Authorization': 'Bearer ' + token});
          for (var step in checkListSteps.data['data']) {
            // TODO ALSO ADD ID OF STEP SO WE CAN CHECK OFF THE STEPS IN THE FUTURE
            protSteps.add(step['attributes']['text'].toString());
            print("ADDED ${step['attributes']['text'].toString()}");
          }
          var prot = new ProtocolModel(descriptions: protSteps);
          prot.name = prot.name = p['attributes']['name'];
          protocolList.add(prot);
        }
      } else {
        debugPrint("NO CHECKLIST FOUND");
        var prot = new ProtocolModel(descriptions: ["NO PROTOCOL FOUND"]);
        prot.name = p['attributes']['name'];
        protocolList.add(prot);
      }
    }
    // FOR EACH PROTOCOL, TAKE THE ID AND GET THE CHECKLISTS OF THAT STEP ID

    return protocolList;
  }

  @override
  Future<List<SampleModel>> getSamples(ExperimentModel experimentID) async {
    List<SampleModel> empty = [];
    return empty;
  }

  @override
  Future<List<List>> getTables(ExperimentModel experimentModel) async {
    // TODO: implement getTables
    List<List> empty = [];
    return empty;
  }

  @override
  void initialize(TimelineService t, NetworkService x, ElementaService y,
      NotesService z, String root,
      [args]) {
    timelineService = t;
    apiService = SciNoteInterceptor();
    notesService = z;
    rootUrl = root;
    token = args['token'];
    elementaService = y;
  }

  @override
  void reportEvent(String eventName, Map<String, dynamic> params) {
    // TODO: implement reportEvent
  }

  @override
  void resetPageData() {
    // TODO: implement resetPageData
  }

  @override
  Future<ExperimentCollection> searchExperiments(String query) {
    // TODO: implement searchExperiments
    throw UnimplementedError();
  }

  @override
  Future<void> sendNotesToServer(ExperimentModel experimentModel) {
    // TODO: implement sendNotesToServer
    throw UnimplementedError();
  }

  @override
  Future<void> setQueryParameters(Map<dynamic, String> params) {
    // TODO: implement setQueryParameters
    throw UnimplementedError();
  }
}
