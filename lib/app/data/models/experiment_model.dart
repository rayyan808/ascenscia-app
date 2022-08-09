import 'dart:math';

import 'package:elementa/app/data/models/protocol_model.dart';

class ExperimentModel {
  dynamic studyID = "0"; //ElabJournal: Study-ID, Google-Drive: FileID
  dynamic projectID = 0; //
  int groupID = 1;
  int experimentID = 0;
  String groupName = "noGroupFound";
  String name = "";
  bool visible = true;
  Map<String, String> labFolderMap = {};
  List<ProtocolModel> protocols = [];
  /*Abstract constructor to allow different model types*/
  ExperimentModel({required this.studyID, required this.projectID, required this.experimentID, required this.name});
  ExperimentModel.fromGoogleDrive(String id, String googleDriveName, String? parentFolderName){
    name = googleDriveName;
    studyID = id;
    projectID = parentFolderName == null ? -1 : parentFolderName; 
    experimentID = Random().nextInt(5000);
  }
  ExperimentModel.fromLabFolderJson(Map<String, dynamic> json, String entryTitle, dynamic entryID){
    print("EXTRACTING JSON... \n");
    print(json);
    studyID = entryID;
    name = json['title'];
    projectID = json['id'];
    labFolderMap.addAll({'$projectID':'$entryTitle'});
    print("Experiment Model created with linkage between $projectID & $entryTitle");
  }
  ExperimentModel.fromJson(Map<String, dynamic> json) {
    studyID = json['studyID'];
    projectID = json['projectID'];
    groupID = json['groupID'];
    print("Model with $studyID & $projectID added from Group $groupID");
    experimentID = json['experimentID'];
    name = json['name'];
  }
  ExperimentModel.fromRSpaceJson(Map<String, dynamic> json){
    studyID = json['id'];
    name = json['name'];
    projectID = -1;
    experimentID = studyID;
  }
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    /* Add a safe value injection */
    data['studyID'] = this.studyID;
    data['projectID'] = this.projectID;
    data['experimentID'] =this.experimentID;
    data['name'] = this.name;
    data['groupID'] = this.groupID;
    data['groupName'] = this.groupName;
    return data;
  }
  void addProtocol(ProtocolModel x){
    this.protocols.add(x);
  }
  void printDetails()
  {
    print("studyID: ${this.studyID} |  projectID: ${this.projectID}  experimentID ${this.experimentID}  name ${this.name}");
  }
}
