import 'package:elementa/app/data/models/experiment_model.dart';

class ExperimentCollection {
  int recordCount = 0;
  int currentPage = 0;
  int maxRecords = 0;
  int totalRecords = 0;
  List<ExperimentModel> data = [];
  Map<dynamic, String> groups = {};
  Map<dynamic, String> projects = {};
  Map<dynamic, String> studies = {};
  String? identifier; //null for non-elab users as of 27 May
  ExperimentCollection(
      {this.recordCount: 0,
      this.currentPage: 0,
      this.maxRecords: 0,
      this.totalRecords: 0,

      required this.data});

  ExperimentCollection.fromExperimentList(List<ExperimentModel> experiments){
    experiments.forEach((e) => data.add(e));
  }
  void addPage(List<ExperimentModel> pageData){
    data.addAll(pageData);
  }
  List<ExperimentModel> toExperimentList()  {
    return data;
  }
  ExperimentCollection.fromLabFolderJson(List<dynamic> listOfProjects, List<dynamic> listOfEntries){
    
    recordCount = listOfProjects.length; 
    listOfProjects.forEach((projectData) {
      if(projectData['name'] == null){ projectData['name'] = "undefined";}
      projects.addAll({projectData['id'] : projectData['name']});
      print("Adding Project-Entry Mapping as Experiment Model..");
      recordCount++;
      var mappedEntry = listOfEntries.firstWhere((entry) => entry['project_id'] == projectData['id']); //Find the first match between entry's project id and actual project id

      var entryTitle = mappedEntry['title']; //Assign the entry tiitle to var
      var entryID = mappedEntry['id']; //Assign the entry ID to var
      if(entryTitle != null && entryID != null){
        data.add(new ExperimentModel.fromLabFolderJson(projectData, entryTitle, entryID));
      }
    });
  }
  ExperimentCollection.fromJson(Map<String, dynamic> json) {
    print("Extracting Experiment Collection..");
    recordCount = json['recordCount'] ?? 0;
    currentPage = json['currentPage'] ?? 0;
    maxRecords = json['maxRecords'] ?? 0;
    totalRecords = json['totalRecords'] ?? 0;
    if (json['data'] != null) {
      data = [];
      json['data'].forEach((v) {
        data.add(new ExperimentModel.fromJson(v));

      });
    } else {
      data = [];
    }
    print("[EXPERIMENT COLLECTION] Experiment Collection length: ${data.length}");
  }
  ExperimentCollection.fromRSpaceJson(Map<String, dynamic> json){
     totalRecords = json['totalHits'] ?? 0;
    if (json['documents'] != null) {
      data = [];
      json['documents'].forEach((v) {

        data.add(new ExperimentModel.fromRSpaceJson(v));
        
      });
    } else {
       print("[Experiment API] RSpace response data was empty.");
      data = [];
    }
  }
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['recordCount'] = this.recordCount;
    data['currentPage'] = this.currentPage;
    data['maxRecords'] = this.maxRecords;
    data['totalRecords'] = this.totalRecords;
    data['data'] = this.data.map((v) => v.toJson()).toList();

    return data;
  }
}
