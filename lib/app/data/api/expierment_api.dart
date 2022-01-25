import 'dart:io';

import 'package:elementa/app/app_api_url.dart';
import 'package:elementa/app/data/models/experiment_collection.dart';
import 'package:elementa/app/data/models/experiment_model.dart';
import 'package:elementa/app/services/google_service.dart';
import 'package:elementa/app/services/network_service.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:get/get.dart';
import 'package:googleapis/appengine/v1.dart';
import 'package:sprintf/sprintf.dart';
/*=========================== EXPERIMENT API SWITCH ROUTER ================= */
/* Serves an abstract API request from HomeController for a collection of available user Experiments
 ExperimentCollection(
      {this.recordCount: 0,
      this.currentPage: 0,
      this.maxRecords: 0,
      this.totalRecords: 0,
      required this.data});
*/
class ExpiermentApi extends GetxService {
  SettingsService settingsService = Get.find<SettingsService>();

  /* Serves as an API Switch Router for Experiment Collections requests from Home Controller */
  Future<ExperimentCollection> getAll() async {
      print("[EXPERIMENT API] Getting API");
    String api = await settingsService.getAPI();
     print("[EXPERIMENT API] Current api: $api");
     try { 
    switch (api) {
      case "ElabJournal":
        print("[EXPERIMENT API] Selecting $api");
        return getExperimentsElabJournal();
      case "Google":
       print("[EXPERIMENT API] Selecting $api");
        return await getExperimentsGoogleDrive();
      case "RSpace":
        print("[EXPERIMENT API] Selecting $api");
        return getExperimentsRSpace(); //@TODO: SAVE RSPACE NOTES INTO FIELDS.RESULTS
      default:
        print("[EXPERIMENT API] [ERROR] No matching API was found.");
        return ExperimentCollection(data: []);
    }
     } on SocketException catch (e){
       throw e;
     } catch (e){
       throw e;
     }
  }
  /* Called by Home Controller when ElabJorunal API is active */
  Future<ExperimentCollection> getExperimentsElabJournal() async {

    var networkService = Get.put(NetworkService());
    print("[Experiment API] Routing discovery call through ElabJournal Network Service [${AppApiUrl.experiments}]..");
    var response =
        await networkService.get(sprintf(AppApiUrl.experiments,[]));
    print("[Experiment API] Recieved response: $response");
    return ExperimentCollection.fromJson(response.data);
  }

  /* Called by Home Controller when Google Drive API is active */
  Future<ExperimentCollection> getExperimentsGoogleDrive() async {
    GoogleService googleService = Get.find<GoogleService>();
    print("[Experiment API] Routing discovery call through Google Services..");
    return ExperimentCollection.fromExperimentList(await googleService.getExperiments());
  }
  Future<ExperimentCollection> getExperimentsRSpace() async {
    print("[Experiment API] Routing discovery call through Network Services..");
    var networkService = Get.put(NetworkService());
    var response = await networkService.get(sprintf(RSpaceApi.experiments,[]));
    return ExperimentCollection.fromRSpaceJson(response.data);
  }
}
