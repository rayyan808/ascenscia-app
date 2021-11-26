class ExperimentModel {
  String studyID = "0"; //ElabJournal: Study-ID, Google-Drive: FileID
  int? projectID = 0;
  int? experimentID = 0;
  String name = ""; 
  
  /*Abstract constructor to allow different model types*/
  ExperimentModel({required this.studyID, this.projectID, this.experimentID, required this.name});
  ExperimentModel.fromGoogleDrive(String id, String googleDriveName){
    name = googleDriveName;
    studyID = id;
  }
  ExperimentModel.fromJson(Map<String, dynamic> json) {
    studyID = json['studyID'];
    projectID = json['projectID'];
    experimentID = json['experimentID'];
    name = json['name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    /* Add a safe value injection */
    data['studyID'] = this.studyID == null ? "-1": this.studyID;
    data['projectID'] = this.projectID == null ? -1: this.projectID;
    data['experimentID'] = this.experimentID == null ? -1: this.experimentID;
    data['name'] = this.name;
    return data;
  }
}
