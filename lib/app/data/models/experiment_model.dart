import 'dart:math';

class ExperimentModel {
  dynamic studyID = "0"; //ElabJournal: Study-ID, Google-Drive: FileID
  dynamic projectID = 0;
  int experimentID = 0;
  String name = "";
  bool visible = true;
  
  /*Abstract constructor to allow different model types*/
  ExperimentModel({required this.studyID, required this.projectID, required this.experimentID, required this.name});
  ExperimentModel.fromGoogleDrive(String id, String googleDriveName, String? parentFolderName){
    name = googleDriveName;
    studyID = id;
    projectID = parentFolderName == null ? -1 : parentFolderName; 
    experimentID = Random().nextInt(5000);
  }
  ExperimentModel.fromLabFolderJson(Map<String, dynamic> json){
    print("EXTRACTING JSON... \n");
    print(json);
    studyID = json['id'];
    name = json['title'];
    projectID = json['group_id'] ?? "-1";
  }
  ExperimentModel.fromJson(Map<String, dynamic> json) {
    studyID = json['studyID'];
    projectID = json['projectID'];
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
    return data;
  }
  void printDetails()
  {
    print("studyID: ${this.studyID} |  projectID: ${this.projectID}  experimentID ${this.experimentID}  name ${this.name}");
  }
}
