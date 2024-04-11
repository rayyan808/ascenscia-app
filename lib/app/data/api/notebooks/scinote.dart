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
import 'package:flutter/foundation.dart';
import 'package:sprintf/sprintf.dart';

class   SciNote implements NotebookInterface {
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
  late SettingsService settingsService;

  @override
 ExperimentCollection? experimentCollection =
      ExperimentCollection.fromExperimentList([]);


  @override
  late String experimentQuery;

  @override
  late NetworkService networkService;

  @override
  late NotesService notesService;

  @override
  late TimelineService timelineService;

  @override
  late dynamic token;
  late String rootUrl;

  @override
  Future<bool> authenticate() async{
   try {
      var authed = await getTeams();
      debugPrint("AUTHED $authed");
      return authed ? await getProjects() && await getSciNoteExperiments() : false;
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
    var teams = await networkService.get(AppConfig.rootUrl + SciNoteApi.v1 + SciNoteApi.teams,  headers: {'Authorization': 'Bearer ' + token});
    debugPrint(teams.toString());
    if (teams.statusCode == 401) {
      debugPrint("ERROR");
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
    // SET THE FIRST TEAM AS STANDARD
    if(teamRegister.keys.toList().isNotEmpty){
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
    try{
      var projects = await networkService.get(requestUrl, headers: {'Authorization': 'Bearer ' + token});
       for (var p in projects.data['data']) {
        projectRegister.addAll({p['id']: p['attributes']['name']});
        }
        experimentCollection!.projects = projectRegister;
        if(projectRegister.keys.toList().isNotEmpty){
          currentProject = projectRegister.keys.toList().first;
          currentProjectName =  projectRegister.values.toList().first;
        }
    }catch(e){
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

    var res = await networkService.get(query + SciNoteApi.experiments,  headers: {'Authorization': 'Bearer ' + token} );
    print(res.statusCode);
    var sciNoteExperiments = res.data;
    debugPrint("Refreshing tasks using project $currentProject");
    print(query);
    for (var p in sciNoteExperiments['data']) {
      sciNoteExperimentRegister.addAll({p['id']: p['attributes']['name']});
    }
    experimentCollection!.sciNoteExperiments = sciNoteExperimentRegister;
    if(sciNoteExperimentRegister.keys.toList().isNotEmpty){
      currentSciNoteExperiment = sciNoteExperimentRegister.keys.toList().first;
      currentSciNoteExperimentName = sciNoteExperimentRegister.values.toList().first;
    }
    debugPrint("GOT ALL THE FIRSTS");
    debugPrint("CURRENT TEAM $currentTeam" );
    debugPrint("CURRENT PROJECT $currentProject");
    debugPrint("CURRENT SCINOTE EXP $currentSciNoteExperiment");
    return sciNoteExperimentRegister.entries.length > 0;
  }

 // IN SCINOTE, EXPERIMENTS -> TASKS (AND EXPERIMENTS ARE WHAT STUDIES ARE IN ELAB)
  @override
  Future<ExperimentCollection> getExperiments() async {
     debugPrint("Getting Experiments (tasks) from SCINOTE");
    buildQuery(false);
    var res = await networkService.get(experimentQuery,  headers: {'Authorization': 'Bearer ' + token} );
    print(res.data['data']);
    var test = new ExperimentCollection.fromSciNoteJson(res.data['data'], currentProjectName, currentSciNoteExperimentName);
    return test;
  }

  void buildQuery(bool useV2) {
    if(useV2){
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
      experimentQuery += "experiments/${sciNoteExperimentRegister.keys.toList().first}/";
    }
    experimentQuery += "tasks/";
    debugPrint("Using query: $experimentQuery");
  }

  @override
  Future<String> getOriginalProtocol(ExperimentModel experimentModel) {
    
    // TODO: implement getOriginalProtocol
    throw UnimplementedError();
  }

  @override
  Future<List<ProtocolModel>> getProtocols(ExperimentModel experimentModel) async {
    debugPrint("[SCINOTE] Getting all protocols for experiment ${experimentModel.experimentID}");
    //Reset the experiment models protocols and make new list
    buildQuery(true);
    experimentModel.protocols = [];
    List<ProtocolModel> protocolList = [];
    var requestUrl = experimentQuery + experimentModel.experimentID.toString() + "/" + sprintf(SciNoteApi.protocols, [experimentModel.experimentID.toString()]);
    var response = await networkService
        .get(requestUrl,  headers: {'Authorization': 'Bearer ' + token} );
    print(response.data['data']);
    
    throw UnimplementedError();
  }

  @override
  Future<List<SampleModel>> getSamples(ExperimentModel experimentID) {
    // TODO: implement getSamples
    throw UnimplementedError();
  }

  @override
  Future<List<List>> getTables(ExperimentModel experimentModel) {
    // TODO: implement getTables
    throw UnimplementedError();
  }

  @override
  void initialize(TimelineService t, NetworkService x, ElementaService y,
      NotesService z, String root,
      [args]) {
    timelineService = t;
    networkService = x;
    notesService = z;
    rootUrl = root;
    settingsService = args["settingsService"]!;
    token = settingsService.getAccessToken();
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
