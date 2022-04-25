import 'dart:io';

import 'package:elementa/app/app_api_url.dart';
import 'package:elementa/app/data/models/experiment_collection.dart';
import 'package:elementa/app/services/google_service.dart';
import 'package:elementa/app/services/network_service.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:get/get.dart';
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
    String api = await settingsService.getAPI();
     try { 
    switch (api) {
      case "ElabJournal":
        return getExperimentsElabJournal();
      case "Google":
        return await getExperimentsGoogleDrive();
      case "RSpace":
        return getExperimentsRSpace(); //@TODO: SAVE RSPACE NOTES INTO FIELDS.RESULTS
      case "LabFolder":
        return getExperimentsLabFolder();
        break;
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
 Future<ExperimentCollection> getExperimentsLabFolder() async {
    var networkService = Get.put(NetworkService());

    var listOfProjects =
        await networkService.get(sprintf(LabFolderApi.experiments, []));
   var listOfEntries = 
      await networkService.get(sprintf(LabFolderApi.protocols, [""]));
      print(listOfEntries.runtimeType);
    if(listOfProjects.data == null || listOfEntries.data == null){
      return ExperimentCollection.fromExperimentList([]);
    }


   
    return ExperimentCollection.fromLabFolderJson(listOfProjects.data, listOfEntries.data);
  }
  /* Called by Home Controller when ElabJorunal API is active */
    Future<ExperimentCollection> getExperimentsElabJournal() async {

      var networkService = Get.put(NetworkService());
      var projectID; var studyID;
      Map<String, dynamic> collectionResponse; var projectResponse; var studyResponse;
      var response = await networkService.get(sprintf(AppApiUrl.experiments,[])).then((res1) async => {
        print(res1.data),
        //Assign res1 to collection response to keep previous async sequence
        collectionResponse = res1.data,
        collectionResponse['data'].forEach((v) async {
          projectResponse = await networkService.get(sprintf(AppApiUrl.projects,[v['projectID']]));
          studyResponse = await networkService.get(sprintf(AppApiUrl.studies,[v['studyID']]));
          v['projectID'] = projectResponse.data['data'][0]['longName'];
          v['studyID'] = studyResponse.data['data'][0]['name'];

          print("Injecting fields.. ${projectResponse['projectID']} & ${studyResponse['studyID']}");
          print('the experiment with name ${v['name']} has the projectname ${projectResponse.data['data'][0]['longName']} and the study name ${studyResponse.data['data'][0]['name']} ');
        }),
      });
      return ExperimentCollection.fromJson(collectionResponse.data);
    }



  /* Called by Home Controller when Google Drive API is active */
  Future<ExperimentCollection> getExperimentsGoogleDrive() async {
    GoogleService googleService = Get.find<GoogleService>();
    return ExperimentCollection.fromExperimentList(await googleService.getExperiments());
  }
  Future<ExperimentCollection> getExperimentsRSpace() async {
    var networkService = Get.put(NetworkService());
    var response = await networkService.get(sprintf(RSpaceApi.experiments,[]));
    return ExperimentCollection.fromRSpaceJson(response.data);
  }
}
