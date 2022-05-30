import 'package:elementa/app/data/api/notebooks/notebook_interface.dart';
import 'package:elementa/app/services/elementa_service.dart';
import 'package:elementa/app/services/google_service.dart';
import 'package:elementa/app/services/network_service.dart';
import 'package:elementa/app/data/models/experiment_collection.dart';

class Drive implements NotebookInterface {
  @override
  ExperimentCollection? experimentCollection;
  @override
  int currentPage = 0;
  @override
  String experimentQuery = "NA";
  @override
  late NetworkService networkService;
  @override
  late ElementaService elementaService;
  late GoogleService googleService;
  @override
  Future<bool> authenticate() async {
    return false;
  }

  @override
  Future<ExperimentCollection> getExperiments([String? identifier]) async {
    return ExperimentCollection.fromExperimentList(await googleService.getExperiments());
  }
  
  @override
  void initialize(NetworkService x, ElementaService y, [dynamic args]) {
    networkService = x;
    googleService = args['GoogleService'];
  }

  
  @override
  void reportEvent(String eventName, Map<String, dynamic> params) {
    params.addAll({'api':'Drive'});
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