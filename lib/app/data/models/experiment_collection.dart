import 'package:elementa/app/data/models/experiment_model.dart';

class ExperimentCollection {
  int recordCount = 0;
  int currentPage = 0;
  int maxRecords = 0;
  int totalRecords = 0;
  List<ExperimentModel> data = [];

  ExperimentCollection(
      {this.recordCount: 0,
      this.currentPage: 0,
      this.maxRecords: 0,
      this.totalRecords: 0,
      required this.data});

  ExperimentCollection.fromExperimentList(List<ExperimentModel> experiments){
    experiments.forEach((e) => data.add(e));
  }

  List<ExperimentModel> toExperimentList()  {
    return data;
  }

  ExperimentCollection.fromJson(Map<String, dynamic> json) {
    print("[EXPERIMENT COLLECTION] Experiment Collection is formulating a model from JSON input..");
    print(json.toString());
    recordCount = json['recordCount'] ?? 0;
    currentPage = json['currentPage'] ?? 0;
    maxRecords = json['maxRecords'] ?? 0;
    totalRecords = json['totalRecords'] ?? 0;
    if (json['data'] != null) {
      data = [];
      json['data'].forEach((v) {

      print("[EXPERIMENT COLLECTION] Formulating model..");
        data.add(new ExperimentModel.fromJson(v));

      });
    } else {
      data = [];
    }
    print("[EXPERIMENT COLLECTION] Experiment Collection length: ${data.length}");
  }
  ExperimentCollection.fromRSpaceJson(Map<String, dynamic> json){
     print("[Experiment API] Experiment Collection is formulating an RSpace model to JSON output $json");
     totalRecords = json['totalHits'] ?? 0;
    if (json['documents'] != null) {
      data = [];
      json['documents'].forEach((v) {

      print("[EXPERIMENT COLLECTION] Formulating model..");
        data.add(new ExperimentModel.fromRSpaceJson(v));
        
      });
    } else {
       print("[Experiment API] RSpace response data was empty.");
      data = [];
    }
  }
  Map<String, dynamic> toJson() {
    print("[HOME CONTROLLER] Experiment Collection is formulating a model to JSON output..");
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['recordCount'] = this.recordCount;
    data['currentPage'] = this.currentPage;
    data['maxRecords'] = this.maxRecords;
    data['totalRecords'] = this.totalRecords;
    data['data'] = this.data.map((v) => v.toJson()).toList();

    return data;
  }
}
