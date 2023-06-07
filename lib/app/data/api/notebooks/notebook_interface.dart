import 'dart:developer';

import 'package:elementa/app/data/models/experiment_collection.dart';
import 'package:elementa/app/data/models/protocol_model.dart';
import 'package:elementa/app/services/elementa_service.dart';
import 'package:elementa/app/services/network_service.dart';
import 'package:elementa/app/services/notes_service.dart';
import 'package:elementa/app/services/timeline_service.dart';
import 'package:get/get.dart';

import '../../models/experiment_model.dart';
import '../../models/sample_model.dart';

abstract class NotebookInterface {
  ExperimentCollection? experimentCollection;
  late TimelineService timelineService;
  late NetworkService networkService;
  late NotesService notesService;
  ElementaService elementaService = Get.find<ElementaService>();
  late String experimentQuery;
  late dynamic token;
  int currentPage = 0;
  void initialize(TimelineService t, NetworkService x, ElementaService y,
      NotesService z, String rootUrl,
      [dynamic args]);
  Future<void> setQueryParameters(Map<dynamic, String> params);
  Future<ExperimentCollection> getExperiments();
  Future<ExperimentCollection> searchExperiments(String query);
  Future<ProtocolModel> getProtocols(ExperimentModel model);
  Future<List<SampleModel>> getSamples(ExperimentModel experimentID);
  Future<List<List>> getTables(ExperimentModel experimentModel);
  Future<String> getOriginalProtocol(ExperimentModel experimentModel);
  Future<bool> sendNotesToServer(ExperimentModel experimentModel);
  Future<List<String>> getCustomSections(ExperimentModel experimentModel);
  Future<bool> authenticate();
  void reportEvent(String eventName, Map<String, dynamic> params) {
    elementaService.createEvent(eventName, params);
  }

  void resetPageData();
}
