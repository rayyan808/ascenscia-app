import 'dart:math';

import 'package:ascenscia/app/data/models/protocol_model.dart';
import 'package:ascenscia/app/data/models/table_model.dart';

class ExperimentModel {
  dynamic studyID =
      "0"; //ElabJournal: Study-ID, Google-Drive: FileID, LabFolder: projectID
  dynamic projectID = 0; //
  int groupID = 1;
  int experimentID = 0;
  String groupName = "noGroupFound";
  String name = "";
  bool visible = true;
  Map<String, String> labFolderMap = {};
  List<ProtocolModel> protocols = [];
  List<TableModel> tables = [];
  /*Abstract constructor to allow different model types*/
  ExperimentModel(
      {required this.studyID,
      required this.projectID,
      required this.experimentID,
      required this.name});
  ExperimentModel.fromGoogleDrive(
      String id, String googleDriveName, String? parentFolderName) {
    name = googleDriveName;
    studyID = id;
    projectID = parentFolderName == null ? -1 : parentFolderName;
    experimentID = Random().nextInt(5000);
  }
  ExperimentModel.fromLabFolderJson(String projectName, dynamic projectID) {
    this.name = projectName;
    this.projectID = projectID;
  }
  ExperimentModel.fromBioviaJson(
      String? projectName, dynamic experimentID, int projectID) {
    this.name = projectName == null ? "Untitled experiment" : projectName;
    this.projectID = projectID;
    this.experimentID = experimentID;
  }
  ExperimentModel.fromLabGuruJson(
      String? projectName, int projectID, int experimentID,
      {String? studyID}) {
    this.name = projectName == null ? "Untitled experiment" : projectName;
    this.projectID = projectID;
    this.experimentID = experimentID;
    this.studyID = studyID;
  }
  ExperimentModel.fromElabftwJson(String projectName, dynamic experimentID) {
    this.name = projectName;
    this.projectID = -1;
    this.experimentID = experimentID;
  }
  ExperimentModel.fromLabOperatorJson(String projectName, dynamic projectID) {
    this.name = projectName;
    this.projectID = projectID;
  }
  ExperimentModel.fromSciNoteJson(
      String name, dynamic experimentID, String projectName, String expName) {
    this.name = name;
    this.experimentID = experimentID;
    this.projectID = projectName;
    this.studyID = expName;
  }
  ExperimentModel.fromJson(Map<String, dynamic> json) {
    studyID = json['studyID'];
    projectID = json['projectID'];
    groupID = json['groupID'];
    experimentID = json['experimentID'];
    name = json['name'];
    visible = json['signatureStatus'] == "Signed" ? false : true;
  }
  ExperimentModel.fromRSpaceJson(Map<String, dynamic> json) {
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
    data['experimentID'] = this.experimentID;
    data['name'] = this.name;
    data['groupID'] = this.groupID;
    data['groupName'] = this.groupName;
    return data;
  }

  void addProtocols(List<ProtocolModel> x) {
    this.protocols.addAll(x);
  }

  void removeProtocols() {
    this.protocols.clear();
  }

  void printDetails() {
    print(
        "studyID: ${this.studyID} |  projectID: ${this.projectID}  experimentID ${this.experimentID}  name ${this.name}");
  }
}
