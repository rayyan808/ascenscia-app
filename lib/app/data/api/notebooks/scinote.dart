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
import 'package:ascenscia/app/services/timeline_service.dart';
import 'package:flutter/foundation.dart';

class SciNote implements NotebookInterface {
  @override
  late int currentPage;
  Map<dynamic, String> teamRegister = {};
  Map<dynamic, String> projectRegister = {};
  Map<dynamic, String> sciNoteExperimentRegister = {};

  dynamic currentTeam; //Stringed Int
  dynamic currentProject; //Stringed Int
  dynamic currentSciNoteExperiment;

  @override
  late ElementaService elementaService;

  @override
  ExperimentCollection? experimentCollection;

  @override
  late String experimentQuery;

  @override
  late NetworkService networkService;

  @override
  late NotesService notesService;

  @override
  late TimelineService timelineService;

  @override
  var token;
  late String rootUrl;

  @override
  Future<bool> authenticate() async{
   try {
      var authed = await getTeams();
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
    var teams = await networkService.get(AppConfig.rootUrl + SciNoteApi.teams);
    if (teams.statusCode == 401) {
      reportEvent("AUTHORIZATION FAILED", {'api': 'SciNote'});
      return false;
    }
    for (var g in teams.data['data']) {
      teamRegister.addAll({g['id']: g['attributes']['name']});
    }
    experimentCollection!.teams = teamRegister;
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
    var query = AppConfig.rootUrl;
    if (currentTeam != null) {
      query += "teams/$currentTeam/";
    }
    var projects =
        (await networkService.get(query + SciNoteApi.projects));
    projectRegister = {};
    for (var p in projects.data['data']) {
      print(p);
      projectRegister.addAll({p['id']: p['attributes']['name']});
    }
    experimentCollection!.projects = projectRegister;
    return projectRegister.entries.length > 0;
  }

    // @TODO: FIND SUITABLE NAME FOR THIS
  Future<bool> getSciNoteExperiments() async {
    var query = AppConfig.rootUrl;
    if (currentProject != null && currentTeam != null) {
      query += "teams/$currentTeam/project/$currentProject/";
    }
    var res = (await networkService.get(query + SciNoteApi.experiments));
    print(res.statusCode);
    var sciNoteExperiments = res.data;
    debugPrint("Refreshing tasks using project $currentProject");
    print(query);
    sciNoteExperimentRegister = {};
    for (var p in sciNoteExperiments['data']) {
      sciNoteExperimentRegister.addAll({p['id']: p['attributes']['name']});
    }
    experimentCollection!.sciNoteExperiments = sciNoteExperimentRegister;
    return sciNoteExperimentRegister.entries.length > 0;
  }

 // IN SCINOTE, EXPERIMENTS -> TASKS (AND EXPERIMENTS ARE WHAT STUDIES ARE IN ELAB)
  @override
  Future<ExperimentCollection> getExperiments() {
     debugPrint("Getting Experiments (tasks) from SCINOTE");
    Map<String, dynamic> collectionResponse;
    List<ExperimentModel> experimentList = [];
    buildQuery();
    
    
    throw UnimplementedError();
  }

  void buildQuery() {
    experimentQuery = AppConfig.rootUrl;
     if (currentTeam != null) {
      experimentQuery += "team/$currentTeam/";
    }
    if (currentProject != null) {
      experimentQuery += "project/$currentProject/";
    }
    if (currentSciNoteExperiment != null) {
      experimentQuery += "experiment/$currentSciNoteExperiment/";
    } else {
      // TAKE THE FIRST EXPERIMENT
      experimentQuery += "experiment/${sciNoteExperimentRegister.keys.toList().first}/";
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
  Future<List<ProtocolModel>> getProtocols(ExperimentModel model) {
    // TODO: implement getProtocols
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
