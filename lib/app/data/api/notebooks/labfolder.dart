import 'dart:convert';

import 'package:elementa/app/app_api_url.dart';
import 'package:elementa/app/data/api/notebooks/notebook_interface.dart';
import 'package:elementa/app/services/elementa_service.dart';
import 'package:elementa/app/services/network_service.dart';
import 'package:elementa/app/data/models/experiment_collection.dart';
import 'package:sprintf/sprintf.dart';

class LabFolder implements NotebookInterface {
  /*================= INTERFACE OVERRIDES ==========*/
  @override
  ExperimentCollection? experimentCollection;
  @override
  int currentPage = 0;
  @override
  late String experimentQuery;
  @override
  late ElementaService elementaService;
  @override
  late NetworkService networkService;
  /*============= ELN Specific Parameters ==========*/
  late String username;
  late String password;
  late dynamic token;
  @override
  Future<bool> authenticate() async {
    //var status = await networkService.get(sprintf(LabFolderApi.me, []));
    //if(status.statusCode == 401) return false;
    var params = {"user": username, "password": password};
    try {
      var response = await networkService.post(LabFolderApi.login,
          body: jsonEncode(params));
      if (response.data['token'] == null) {
        throw "";
      } else {
        return true;
      }
    } catch (e) {
      reportEvent("authenticaton failure", params);
      return false;
    }
  }

  @override
  Future<ExperimentCollection> getExperiments([String? identifier]) async {
    var listOfProjects = await networkService.get(sprintf(LabFolderApi.experiments, []));
    var listOfEntries = await networkService.get(sprintf(LabFolderApi.protocols, [""]));
    print(listOfEntries.runtimeType);
    if(listOfProjects.data == null || listOfEntries.data == null){
      reportEvent("empty experiments", {"projects (raw)" : listOfProjects, "entries (raw)": listOfEntries});
      return ExperimentCollection.fromExperimentList([]);
    }
    return ExperimentCollection.fromLabFolderJson(listOfProjects.data, listOfEntries.data);
  }

  @override
  void initialize(NetworkService x, ElementaService y, [args]) {
    networkService = x;
    elementaService = y;
    username = args['user']!; //Throwing null check contingency 
    password = args['password']!;
  }

  @override
  void reportEvent(String eventName, Map<String, dynamic> params) {
    params.addAll({'api':'LabFolder'});
    elementaService.createEvent(eventName, params);
  }
  
  @override
  Future<void> setQueryParameters(Map<dynamic, String> params) {
    throw("UNIMPLEMENTED");
  }
  
  @override
  void resetPageData() {
    throw("UNIMPLEMENTED");
  }
  
  
  
  
  
}