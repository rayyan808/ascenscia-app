class ExperimentModel {
  int studyID = 0;
  int projectID = 0;
  int experimentID = 0;
  String name = "";

  ExperimentModel({required this.studyID, required this.projectID, required this.experimentID, required this.name});

  ExperimentModel.fromJson(Map<String, dynamic> json) {
    studyID = json['studyID'];
    projectID = json['projectID'];
    experimentID = json['experimentID'];
    name = json['name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['studyID'] = this.studyID;
    data['projectID'] = this.projectID;
    data['experimentID'] = this.experimentID;
    data['name'] = this.name;
    return data;
  }
}
