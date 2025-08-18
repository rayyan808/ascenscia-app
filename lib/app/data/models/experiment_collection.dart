import 'package:ascenscia/app/data/models/experiment_model.dart';
import 'package:flutter/foundation.dart';

class ExperimentCollection {
  int recordCount = 0;
  int currentPage = 0;
  int maxRecords = 0;
  int totalRecords = 0;
  List<ExperimentModel> data = [];
  // ELAB
  Map<dynamic, String> groups = {};
  Map<dynamic, String> projects = {};
  Map<dynamic, String> studies = {};
  // SCINOTE
  Map<dynamic, String> teams = {};
  Map<dynamic, String> sciNoteExperiments = {};
  // CLICKUP
  Map<dynamic, String> folders = {};
  Map<dynamic, String> spaces = {};
  Map<dynamic, String> lists = {};

  String? identifier; //null for non-elab users as of 27 May
  ExperimentCollection(
      {this.recordCount = 0,
      this.currentPage = 0,
      this.maxRecords = 0,
      this.totalRecords = 0,
      required this.data});

  ExperimentCollection.fromExperimentList(List<ExperimentModel> experiments) {
    experiments.forEach((e) => data.add(e));
  }
  void addPage(List<ExperimentModel> pageData) {
    data.addAll(pageData);
  }

  List<ExperimentModel> toExperimentList() {
    return data;
  }

  //From a list of Projects, retrieve and store a list of each entry
  ExperimentCollection.fromLabFolderJson(List<dynamic> listOfProjects) {
    //Cast dynamic to List<dynamic>
    //  List<dynamic> listOfProjects = projectsCombined as List<dynamic>;
    recordCount = listOfProjects.length;
    listOfProjects.forEach((projectData) {
      //if(projectData['title'] == ""){ projectData['title'] = "undefined";}
      data.add(new ExperimentModel.fromLabFolderJson(
          projectData['title'], projectData['id']));
    });
    data.forEach((element) {
      print(" ${element.name} : ${element.projectID}");
    });
  }

  //From a list of Projects, retrieve and store a list of each entry
  ExperimentCollection.fromSciNoteJson(
      List<dynamic> listOfProjects, String projectName, String expName) {
    //Cast dynamic to List<dynamic>
    //  List<dynamic> listOfProjects = projectsCombined as List<dynamic>;
    recordCount = listOfProjects.length;
    listOfProjects.forEach((projectData) {
      //if(projectData['title'] == ""){ projectData['title'] = "undefined";}
      data.add(new ExperimentModel.fromSciNoteJson(
          projectData['attributes']['name'],
          int.parse(projectData['id']),
          projectName,
          expName));
    });
    data.forEach((element) {
      print(" ${element.name} : ${element.experimentID}");
    });
  }

  //From a list of Projects, retrieve and store a list of each entry
  ExperimentCollection.fromLabOperatorJson(List<dynamic> listOfProjects) {
    //Cast dynamic to List<dynamic>
    //  List<dynamic> listOfProjects = projectsCombined as List<dynamic>;
    recordCount = listOfProjects.length;

    // ITERATE OVER LIST, CHECK WHERE THE WORKFLOW IS ACTIVE
    listOfProjects.forEach((workflowRun) => {
          if (workflowRun['attributes']['state'] == 'active')
            {
              // ADD TO 'EXPERIMENTS'
              data.add(new ExperimentModel.fromLabOperatorJson(
                  workflowRun['attributes']['title'], workflowRun['id']))
            }
        });
  }

  ExperimentCollection.fromJson(Map<String, dynamic> json) {
    debugPrint("Extracting Experiment Collection..");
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
    print(
        "[EXPERIMENT COLLECTION] Experiment Collection length: ${data.length}");
  }

  ExperimentCollection.fromRSpaceJson(Map<String, dynamic> json) {
    totalRecords = json['totalHits'] ?? 0;
    if (json['documents'] != null) {
      data = [];
      json['documents'].forEach((v) {
        data.add(new ExperimentModel.fromRSpaceJson(v));
      });
    } else {
      debugPrint("[Experiment API] RSpace response data was empty.");
      data = [];
    }
  }

  ExperimentCollection.fromBioviaJson(List<dynamic> listOfProjects) {
    recordCount = listOfProjects.length;
    listOfProjects.forEach((projectData) {
      //if(projectData['title'] == ""){ projectData['title'] = "undefined";}
      data.add(new ExperimentModel.fromBioviaJson(projectData['TITLE'],
          projectData['ID'], projectData['EXPERIMENTID']));
    });
  }

  ExperimentCollection.fromClickUpJson(List<dynamic> listOfProjects) {
    recordCount = listOfProjects.length;
    listOfProjects.forEach((projectData) {
      // GET TAGS LIST
      var tags = projectData['tags'] as List;
      // check if the tags contain the tag with the name 'voice experiment'
      var isVoiceExperiment =
          tags.any((tag) => tag['name'] == 'voice experiment');
      if (isVoiceExperiment) {
        print("VOICE EXPERIMENT");
        data.add(new ExperimentModel.fromClickUpJson(
            projectData['id'], projectData['name']));
      } else {
        print("NOT VOICE EXPERIMENT");
      }
    });
  }

  ExperimentCollection.fromLabGuruJson(List<dynamic> listOfProjects,
      {bool? search}) {
    recordCount = listOfProjects.length;

    listOfProjects.forEach((projectData) {
      if (search == true) {
        data.add(new ExperimentModel.fromLabGuruJson(
            projectData['name'], projectData['id'], projectData['id'],
            studyID: projectData['uuid']));
      } else {
        print(projectData);
        data.add(new ExperimentModel.fromLabGuruJson(
            projectData['title'], projectData['id'], projectData['id'],
            studyID: projectData['uuid']));
      }
    });
  }

  ExperimentCollection.fromElabftwJson(List<dynamic> listOfProjects) {
    recordCount = listOfProjects.length;
    listOfProjects.forEach((projectData) {
      data.add(new ExperimentModel.fromElabftwJson(
          projectData['title'], projectData['id']));
    });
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
