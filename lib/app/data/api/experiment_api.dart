import 'dart:io';
import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/data/api/notebooks/drive.dart';
import 'package:elementa/app/data/api/notebooks/labfolder.dart';
import 'package:elementa/app/data/api/notebooks/notebook_interface.dart';
import 'package:elementa/app/data/api/notebooks/rspace.dart';
import 'package:elementa/app/data/models/experiment_collection.dart';
import 'package:elementa/app/modules/home/controllers/home_controller.dart';
import 'package:elementa/app/services/elementa_service.dart';
import 'package:elementa/app/services/network_service.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:get/get.dart';
import './notebooks/elabjournal.dart';
/*=========================== EXPERIMENT API SWITCH ROUTER ================= */
/* Serves an abstract API request from HomeController for a collection of available user Experiments via NotebookInterfaces */


class ExperimentAPI extends GetxService {
  SettingsService settingsService = Get.find<SettingsService>();
  late HomeController homeController;
  late LoadingState loadingState;
  int currentPage = 0;
  late NotebookInterface notebookInterface;
  late ElabJournal elabJournal;
  
  /* Performs setup of independant API modules and returns an authentication check for verification*/
  Future<bool> loadAPI(String api){
    homeController = Get.find<HomeController>();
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
      default:
        throw("[EXPERIMENT API] [ERROR] No matching API was found.");
    }
    notebookInterface.initialize(Get.find<NetworkService>(), Get.find<ElementaService>());
    return notebookInterface.authenticate();
  }
  /* Serves as an API Switch Router for Experiment Collections requests from Home Controller */
  Future<ExperimentCollection> getAll(LoadingState lS, [String? identifier]) async {
    loadingState = lS;
     try { 
       return notebookInterface.getExperiments();
     } on SocketException catch (e){
       throw e;
     } catch (e){
       throw e;
     }
  }
  ExperimentCollection getCollection(){
    return notebookInterface.experimentCollection!;
  }
  void resetPageData(){
    notebookInterface.resetPageData();
    notebookInterface.setQueryParameters({'page': 'true'});
    homeController.getExperiments();
  }
  void setQueryParameters(Map<dynamic, String> params){
    notebookInterface.setQueryParameters(params);
  }
  /* Serves as an abstract page toggler for API requests*/
  void incrementCurrentPage(){
    this.notebookInterface.currentPage++;
  }
  void decrementCurrentPage(){
    this.notebookInterface.currentPage--;
  }
}
