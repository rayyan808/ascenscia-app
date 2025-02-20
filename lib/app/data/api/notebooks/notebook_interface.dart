import 'package:ascenscia/app/data/models/experiment_collection.dart';
import 'package:ascenscia/app/data/models/protocol_model.dart';
import 'package:ascenscia/app/data/models/table_model.dart';
import 'package:ascenscia/app/services/elementa_service.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notes_service.dart';
import 'package:ascenscia/app/services/timeline_service.dart';
import 'package:ascenscia/main.dart';

import '../../models/experiment_model.dart';
import '../../models/sample_model.dart';

abstract class NotebookInterface {
  ExperimentCollection? experimentCollection;
  late TimelineService timelineService;
  late NetworkService networkService;
  NotesService notesService = getIt<NotesService>();
  ElementaService elementaService = getIt<ElementaService>();
  late String experimentQuery;
  late dynamic token;
  late String rootURL;
  int currentPage = 0;
  void initialize(TimelineService t, NetworkService x, ElementaService y,
      NotesService z, String rootUrl, String token,
      [dynamic args]);
  Future<void> setQueryParameters(Map<dynamic, String> params);
  Future<ExperimentCollection> getExperiments();
  Future<ExperimentCollection> searchExperiments(String query);
  Future<List<ProtocolModel>> getProtocols(ExperimentModel model);
  Future<List<SampleModel>> getSamples(ExperimentModel experimentID);
  Future<List<TableModel>> getTables(ExperimentModel experimentModel);
  Future<String> getOriginalProtocol(ExperimentModel experimentModel);
  Future<void> sendNotesToServer(ExperimentModel experimentModel);
  Future<void> syncProtocolsWithServer(ExperimentModel experimentModel);
  Future<bool> sendTableToServer(
      ExperimentModel experimentModel, TableModel tableModel);
  Future<List<String>> getCustomSections(ExperimentModel experimentModel);
  Future<bool> authenticate();
  void reportEvent(String eventName, Map<String, dynamic> params) {
    elementaService.createEvent(eventName, params);
  }

  void resetPageData();
  void refreshPageData(); 
}
