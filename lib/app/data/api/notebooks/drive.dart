import 'package:elementa/app/data/api/notebooks/notebook_interface.dart';
import 'package:elementa/app/services/elementa_service.dart';
import 'package:elementa/app/services/google_service.dart';
import 'package:elementa/app/services/network_service.dart';
import 'package:elementa/app/data/models/experiment_collection.dart';

class Drive implements NotebookInterface {
  /*=================== NOTEBOOK OVERRIDES =================*/
  @override
  late dynamic token;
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
    try {
    return googleService.signInWithGoogle();
    } catch (e) {
      reportEvent("authentication failure (google)", {});
      return false;
    }
  }

  @override
  Future<ExperimentCollection> getExperiments([String? identifier]) async {
    experimentCollection = ExperimentCollection.fromExperimentList(await googleService.getExperiments());
    return experimentCollection!;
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
  Future<void> setQueryParameters(Map<dynamic, String> params) {
    throw("UNIMPLEMENTED");
  }
  
  @override
  void resetPageData() {
    // TODO: implement resetPageData
  }
  
  

  
  
}