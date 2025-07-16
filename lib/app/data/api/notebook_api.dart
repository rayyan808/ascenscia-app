import 'dart:io';

import 'package:ascenscia/app/app_errors.dart';
import 'package:ascenscia/app/data/api/notebooks/biovia/biovia.dart';
import 'package:ascenscia/app/data/api/notebooks/clickup/clickup.dart';
import 'package:ascenscia/app/data/api/notebooks/elabftw/elabftw.dart';
import 'package:ascenscia/app/data/api/notebooks/labfolder/labfolder.dart';
import 'package:ascenscia/app/data/api/notebooks/labguru/labguru.dart';
import 'package:ascenscia/app/data/api/notebooks/laboperator/laboperator.dart';
import 'package:ascenscia/app/data/api/notebooks/notebook_interface.dart';
import 'package:ascenscia/app/data/api/notebooks/rspace/rspace.dart';
import 'package:ascenscia/app/data/api/notebooks/scinote/scinote.dart';
import 'package:ascenscia/app/data/models/experiment_collection.dart';
import 'package:ascenscia/app/data/models/experiment_model.dart';
import 'package:ascenscia/app/data/models/protocol_model.dart';
import 'package:ascenscia/app/data/models/sample_model.dart';
import 'package:ascenscia/app/data/models/table_model.dart';
import 'package:ascenscia/app/services/elementa_service.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notes_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/services/timeline_service.dart';
import 'package:ascenscia/main.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'notebooks/elabjournal/elabjournal.dart';
/*=========================== EXPERIMENT API SWITCH ROUTER ================= */
/* Serves an abstract API request from HomeController for a collection of available user Experiments via NotebookInterfaces */

class NotebookAPI {
  SettingsService settingsService = getIt<SettingsService>();
  int currentPage = 0;
  late NotebookInterface notebookInterface;
  late ElabJournal elabJournal;

  /* Performs setup of independant API modules and returns an authentication check for verification
  Overload: ELN specific Parameters for initialization & authentication */
  Future<bool> loadAPI(String api, String rootUrl, String token,
      [Map<String, dynamic>? params]) async {
    //THROWABLE FUNCTION
    print("[Notebook API] Got params $api $rootUrl $token");
    switch (api) {
      case "SciNote":
        notebookInterface = SciNote();
      case "ElabJournal":
        notebookInterface = ElabJournal();
        break;
      case "RSpace":
        notebookInterface = RSpace();
        break;
      case "LabFolder":
        notebookInterface = LabFolder();
        break;
      case "LabOperator":
        notebookInterface = LabOperator();
        break;
      case "Biovia":
        notebookInterface = Biovia();
        break;
      case "ElabFTW":
        notebookInterface = ElabFTW();
        break;
      case "LabGuru":
        notebookInterface = LabGuru();
        break;
      case "ClickUp":
        notebookInterface = ClickUp();
        break;
      default:
        throw ("[EXPERIMENT API] [ERROR] No matching API was found.");
    }
    var networkService = getIt<NetworkService>();
    networkService.destroy();
    networkService.ini();
    notebookInterface.initialize(
        getIt<TimelineService>(),
        networkService,
        getIt<ElementaService>(),
        getIt<NotesService>(),
        rootUrl,
        token,
        params);
    return notebookInterface.authenticate();
  }

  /* Invoked for disposal of Notebook Interface when ELN Logged out */
  void dispose() async {
    /*  try {
      await Get.delete<NotebookAPI>();
    } catch (e) {
      print("[Notebook API] Error during disposable:");
      print(e.toString());
    }*/
  }

  /* CRITICAL FAILURE POSSIBLE. ONLY CALL IN A LOGICALLY ASSURED RE-INITIALIZATION CYCLE */
  void nullifyToken() {
    try {
      print("Nullifying Token..");
      notebookInterface.token = null;
    } catch (e) {
      print("[Notebook API] Error during NullifyToken:");
      print(e.toString());
    }
  }

  void updateAccessToken() {
    try {
      print("Syncing Notebook API with Settings Service...");
      notebookInterface.token = settingsService.getAccessToken();
    } catch (e) {
      print("[Notebook API] Error during updateAccessToken");
      print(e.toString());
    }
  }

  /* Serves as an API Switch Router for Experiment Collections requests from Home Controller */
  Future<ExperimentCollection> getAll() async {
    try {
      return await notebookInterface.getExperiments();
    } on ELNSessionExpired {
      throw ELNSessionExpired();
    } on SocketException catch (e) {
      print("[Notebook API] Error during getAll:");
      print(e.toString());
      throw e;
    }
  }

  Future<List<ProtocolModel>> getProtocols(ExperimentModel model) async {
    try {
      return await notebookInterface.getProtocols(model);
    } on ELNSessionExpired {
      throw ELNSessionExpired();
    }
  }

  Future<List<SampleModel>> getSamples(ExperimentModel model) async {
    try {
      return await notebookInterface.getSamples(model);
    } on DioException catch (e) {
      switch (e.response?.statusCode) {
        case 403:
          throw ELNInvalidPermissions(
              "getSamples", e.message ?? "ELN did not authorize this action");
        case 404:
          throw ELNUnavailable("getSamples");
      }
    } on ELNSessionExpired {
      throw ELNSessionExpired();
    }
    return [];
  }

  /* Serves as an API Switch Router for Experiment Collections requests from Home Controller */
  Future<ExperimentCollection> searchAllExperiments(String query) async {
    try {
      return await notebookInterface.searchExperiments(query);
    } on SocketException catch (e) {
      throw e;
    } catch (e) {
      print("[Notebook API] Error during searchAllExperiments:");
      print(e.toString());
      throw e;
    }
  }

  Future<bool> sendNotesToServer(ExperimentModel experimentModel) async {
    try {
      await notebookInterface.sendNotesToServer(experimentModel);
      return true;
    } on ELNNoteSendingFailed catch (e) {
      print(e.message);
      return false;
    }
  }

    Future<bool> syncProtocolsWithServer(ExperimentModel experimentModel) async {
    try {
      await notebookInterface.syncProtocolsWithServer(experimentModel);
      return true;
    } on ELNNoteSendingFailed catch (e) {
      print(e.message);
      return false;
    }
  }

  Future<bool> sendTableToServer(
      ExperimentModel experimentModel, TableModel tableModel) async {
    try {
      await notebookInterface.sendTableToServer(experimentModel, tableModel);
      return true;
    } on ELNTableSendingFailed catch (e) {
      print(e.message);
      return false;
    }
  }

  ExperimentCollection getCollection() {
    try {
      return notebookInterface.experimentCollection!;
    } catch (e) {
      print("[Notebook API] Error during getCollection:");
      print(e.toString());
      return ExperimentCollection(data: []);
    }
  }

  Future<List<TableModel>> getTables(ExperimentModel experimentModel) {
    try {
      return notebookInterface.getTables(experimentModel);
    } catch (e) {
      debugPrint("[Notebook API] Error during getTables");
      throw e;
    }
  }

  void refreshPageData() {
    notebookInterface.refreshPageData();
  }

  void resetPageData() async {
    notebookInterface.resetPageData();
    // await notebookInterface.setQueryParameters({'page': 'true'});
    // homeController.getExperiments();
  }

  Future<void> setQueryParameters(Map<dynamic, String> params) async {
    await notebookInterface.setQueryParameters(params);
  }

  /* Serves as an abstract page toggler for API requests*/
  void incrementCurrentPage() {
    this.notebookInterface.currentPage++;
  }

  void decrementCurrentPage() {
    this.notebookInterface.currentPage--;
  }

  /* Serve the interfaces LATE assigned token */
  dynamic getToken() {
    return this.notebookInterface.token;
  }

  String getRootURL() {
    return this.notebookInterface.rootURL;
  }
}
