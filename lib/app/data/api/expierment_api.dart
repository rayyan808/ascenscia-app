import 'dart:io';

import 'package:elementa/app/app_api_url.dart';
import 'package:elementa/app/app_config.dart';
import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/data/models/experiment_collection.dart';
import 'package:elementa/app/data/models/experiment_model.dart';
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
  late LoadingState loadingState;
  /* Serves as an API Switch Router for Experiment Collections requests from Home Controller */
  Future<ExperimentCollection> getAll(LoadingState lS) async {
    loadingState = lS;
    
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
      print("Getting Experiments from ELABJOURNAL");
      var networkService = Get.put(NetworkService());
      var projectID; var studyID;
      Map<String, dynamic> collectionResponse; 
      List<ExperimentModel> experimentList = [];
      var res1 = await networkService.get(sprintf(AppApiUrl.experiments,[]));
        //Get all experiments
       // print(res1.data);
        //Assign res1 to collection response to keep previous async sequence
        collectionResponse = res1.data;
        //For each experiment
        var groups = await networkService.get(sprintf(AppApiUrl.groups, []));
        Map<dynamic, String> groupRegister = {};
        for(var g in groups.data['data']){
          groupRegister.addAll({g['groupID'] : g['name']});
        }
        print("User Group Register: \n $groupRegister");
        for(var v in collectionResponse['data']){
          var projectResponse; var studyResponse; var groupResponse;
          if(!experimentList.any((element) => element.experimentID == v['experimentID'])){
          LoadingConfig.msg = "Experiment ${v['name']}";
          projectResponse =  await networkService.get(sprintf(AppApiUrl.projects,[v['projectID']])); //Use Experiment projectID to obtain Project Data
          studyResponse = await networkService.get(sprintf(AppApiUrl.studies,[v['studyID']])); //Use Experiment studyID to obtain Study Data
          v['projectID'] = projectResponse.data['data'][0]['longName']; //Use Project Data to obtain the Project name
          v['studyID'] = studyResponse.data['data'][0]['name']; //Use Study Data to obtain the Study Name
          ExperimentModel m = ExperimentModel.fromJson(v);
          m.groupName = groupRegister[m.groupID]!;
          experimentList.add(m);
            print("Added Experiment with ${experimentList.last.projectID} and  ${experimentList.last.studyID} inside Group ${m.groupName}");
          }
        //  print('the experiment with name ${v['name']} has the projectname ${projectResponse.data['data'][0]['longName']} and the study name ${studyResponse.data['data'][0]['name']} ');
        }
        
       // modifiedResponse = collectionResponse;
print("FOR EACH FINISHED");
      return ExperimentCollection.fromExperimentList(experimentList);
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
