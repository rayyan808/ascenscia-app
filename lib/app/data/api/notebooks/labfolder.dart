import 'package:elementa/app/app_api_url.dart';
import 'package:elementa/app/data/api/notebooks/notebook_interface.dart';
import 'package:elementa/app/services/elementa_service.dart';
import 'package:elementa/app/services/network_service.dart';
import 'package:elementa/app/data/models/experiment_collection.dart';
import 'package:sprintf/sprintf.dart';

class LabFolder implements NotebookInterface {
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
  @override
  Future<bool> authenticate() async {
    var status = await networkService.get(sprintf(LabFolderApi.me, []));
    if(status.statusCode == 401) return false;
    return true;
  }

  @override
  Future<ExperimentCollection> getExperiments([String? identifier]) async {
    var listOfProjects = await networkService.get(sprintf(LabFolderApi.experiments, []));
    var listOfEntries = await networkService.get(sprintf(LabFolderApi.protocols, [""]));
    print(listOfEntries.runtimeType);
    if(listOfProjects.data == null || listOfEntries.data == null){
      return ExperimentCollection.fromExperimentList([]);
    }
    return ExperimentCollection.fromLabFolderJson(listOfProjects.data, listOfEntries.data);
  }

  @override
  void initialize(NetworkService x, ElementaService y, [args]) {
    networkService = x;
    elementaService = y;
  }

  @override
  void reportEvent(String eventName, Map<String, dynamic> params) {
    params.addAll({'api':'LabFolder'});
    elementaService.createEvent(eventName, params);
  }
  
  @override
  void setQueryParameters(Map<dynamic, String> params) {
    // TODO: implement setQueryParameters
  }
  
  @override
  void resetPageData() {
    // TODO: implement resetPageData
  }
  
  
  
  
  
}