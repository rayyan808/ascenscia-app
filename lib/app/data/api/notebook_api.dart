import 'dart:io';
import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/api/notebooks/biovia.dart';
import 'package:ascenscia/app/data/api/notebooks/drive.dart';
import 'package:ascenscia/app/data/api/notebooks/elabftw.dart';
import 'package:ascenscia/app/data/api/notebooks/labfolder.dart';
import 'package:ascenscia/app/data/api/notebooks/laboperator.dart';
import 'package:ascenscia/app/data/api/notebooks/notebook_interface.dart';
import 'package:ascenscia/app/data/api/notebooks/rspace.dart';
import 'package:ascenscia/app/data/models/experiment_collection.dart';
import 'package:ascenscia/app/services/elementa_service.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notes_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/services/timeline_service.dart';
import 'package:get/get.dart';
import '../../app_config.dart';
import './notebooks/elabjournal.dart';
/*=========================== EXPERIMENT API SWITCH ROUTER ================= */
/* Serves an abstract API request from HomeController for a collection of available user Experiments via NotebookInterfaces */

class NotebookAPI extends GetxService {
  SettingsService settingsService = Get.find<SettingsService>();
  NotesService notesService = Get.put(NotesService());
  late LoadingState loadingState;
  int currentPage = 0;
  late NotebookInterface? notebookInterface;
  late ElabJournal elabJournal;

  /* Performs setup of independant API modules and returns an authentication check for verification
  Overload: ELN specific Parameters for initialization & authentication */
  Future<bool> loadAPI(String api, [Map<String, dynamic>? params]) async {
    //THROWABLE FUNCTION
    print("Got params $params");
    switch (api) {
      case "ElabJournal":
        notebookInterface = ElabJournal();
        break;
      case "Google":
        notebookInterface = Drive();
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
      default:
        throw ("[EXPERIMENT API] [ERROR] No matching API was found.");
    }
    var networkService = Get.find<NetworkService>();
    networkService.destroy();
    networkService.ini();
    notebookInterface?.initialize(
        Get.put(TimelineService()),
        networkService,
        Get.find<ElementaService>(),
        Get.find<NotesService>(),
        AppConfig.rootUrl,
        params);
    return notebookInterface!.authenticate();
  }

  /* Invoked for disposal of Notebook Interface when ELN Logged out */
  void dispose() {
    try {
      nullifyToken();
      notebookInterface = null;
    } catch (e) {
      print('THERE WAS AN ERROR IN DISPOSE $e');
    }
  }

  /* CRITICAL FAILURE POSSIBLE. ONLY CALL IN A LOGICALLY ASSURED RE-INITIALIZATION CYCLE */
  void nullifyToken() {
    try {
      print("Nullifying Token..");
      notebookInterface!.token = null;
    } catch (e) {
      print('THERE WAS AN ERROR IN NULLIFY TOKEN $e');
    }
  }

  /* Serves as an API Switch Router for Experiment Collections requests from Home Controller */
  Future<ExperimentCollection> getAll(LoadingState lS,
      [String? identifier]) async {
    loadingState = lS;
    try {
      return await notebookInterface!.getExperiments();
    } on SocketException catch (e) {
      throw e;
    } catch (e) {
      print("error caught during notebookinterface get experiments. $e");
      throw e;
    }
  }

  /* Serves as an API Switch Router for Experiment Collections requests from Home Controller */
  Future<ExperimentCollection> searchAllExperiments(
      LoadingState lS, String query,
      [String? identifier]) async {
    loadingState = lS;
    try {
      return await notebookInterface!.searchExperiments(query);
    } on SocketException catch (e) {
      throw e;
    } catch (e) {
      print("error caught during notebookinterface get experiments. $e");
      throw e;
    }
  }

  ExperimentCollection getCollection() {
    try {
      return notebookInterface!.experimentCollection!;
    } catch (e) {
      print(
          "The Experiment Collection or Notebook Interface was not filled: $e");
      return ExperimentCollection(data: []);
    }
  }

  void resetPageData() async {
    notebookInterface!.resetPageData();
    await notebookInterface!.setQueryParameters({'page': 'true'});
    // homeController.getExperiments();
  }

  Future<void> setQueryParameters(Map<dynamic, String> params) async {
    await notebookInterface!.setQueryParameters(params);
  }

  /* Serves as an abstract page toggler for API requests*/
  void incrementCurrentPage() {
    this.notebookInterface!.currentPage++;
  }

  void decrementCurrentPage() {
    this.notebookInterface!.currentPage--;
  }

  /* Serve the interfaces LATE assigned token */
  dynamic getToken() {
    return this.notebookInterface!.token;
  }
}
