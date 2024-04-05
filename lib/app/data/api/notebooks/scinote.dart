import 'package:ascenscia/app/data/api/notebooks/notebook_interface.dart';
import 'package:ascenscia/app/data/models/experiment_collection.dart';
import 'package:ascenscia/app/data/models/experiment_model.dart';
import 'package:ascenscia/app/data/models/protocol_model.dart';
import 'package:ascenscia/app/data/models/sample_model.dart';
import 'package:ascenscia/app/services/elementa_service.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notes_service.dart';
import 'package:ascenscia/app/services/timeline_service.dart';

class Scinote implements NotebookInterface {
  @override
  late int currentPage;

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
  Future<bool> authenticate() {
    // TODO: implement authenticate
    throw UnimplementedError();
  }

  @override
  Future<List<String>> getCustomSections(ExperimentModel experimentModel) {
    // TODO: implement getCustomSections
    throw UnimplementedError();
  }

  @override
  Future<ExperimentCollection> getExperiments() {
    // TODO: implement getExperiments
    throw UnimplementedError();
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
