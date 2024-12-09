import 'dart:async';
import 'dart:convert';

import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/app_errors.dart';
import 'package:ascenscia/app/data/api/notebooks/labguru/constants.dart';
import 'package:ascenscia/app/data/api/notebooks/notebook_interface.dart';
import 'package:ascenscia/app/data/models/experiment_collection.dart';
import 'package:ascenscia/app/data/models/note_model.dart';
import 'package:ascenscia/app/data/models/protocol_step_model.dart';
import 'package:ascenscia/app/data/models/table_model.dart';
import 'package:ascenscia/app/services/elementa_service.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notes_service.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/timeline_service.dart';
import 'package:ascenscia/main.dart';
import 'package:html/parser.dart';
import 'package:sprintf/sprintf.dart';

import '../../../models/experiment_model.dart';
import '../../../models/protocol_model.dart';
import '../../../models/sample_model.dart';

class LabGuru implements NotebookInterface {
  NotificationService notificationService = getIt<NotificationService>();
  /*=================== NOTEBOOK OVERRIDES =================*/
  @override
  late dynamic token;
  @override
  int currentPage = 1;
  @override
  late String experimentQuery = rootURL + 'documents';
  @override
  late NetworkService networkService;
  @override
  late ElementaService elementaService;
  @override
  late TimelineService timelineService;
  @override
  ExperimentCollection? experimentCollection =
      ExperimentCollection.fromExperimentList([]);

  /*======== NOTE MANAGEMENT ======*/
  @override
  late NotesService notesService;
  List<NoteModel> get notes => notesService.notes;
  StreamController<NoteModel> controller =
      StreamController<NoteModel>.broadcast();
  /*==============================*/
  /*============= ELN Specific Parameters ==========*/
  Map<dynamic, String> projectRegister = {};
  dynamic currentProject;
  String? queryParameters = null;
  late String username;
  late String password;
  @override
  late String rootURL;
  late int elementId;
  @override
  Future<bool> authenticate() async {
    try {
      var response = await networkService.get(
        sprintf(rootURL + LabGuruAPI.projects, [token]),
      );

      await getProjects();

      if (response.statusCode == 200) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      reportEvent("authenticaton-failure", {"Error": e.toString()});
      return false;
    }
  }

  @override
  Future<ExperimentCollection> getExperiments([String? identifier]) async {
    buildQuery();
    if (queryParameters == null) {
      return await allExperiments();
    } else {
      return await filterExperiments();
    }
  }

  Future<ExperimentCollection> filterExperiments([String? identifier]) async {
    var response = await networkService.get(
      sprintf(rootURL + LabGuruAPI.filterExperiments,
          [token, currentPage, queryParameters]),
    );

    if (response.statusCode == 401) {
      return (await authenticate()
          ? getExperiments()
          : throw ELNSessionExpired());
    }
    if (experimentCollection == null) {
      experimentCollection =
          ExperimentCollection.fromLabGuruJson(response.data['data']);
    } else {
      experimentCollection!.addPage(
          ExperimentCollection.fromLabGuruJson(response.data['data']).data);
    }
    return experimentCollection!;
  }

  Future<ExperimentCollection> allExperiments([String? identifier]) async {
    var response = await networkService.get(
      sprintf(rootURL + LabGuruAPI.experiments, [token, currentPage]),
    );

    if (response.statusCode == 401) {
      return (await authenticate()
          ? getExperiments()
          : throw ELNSessionExpired());
    }
    if (experimentCollection == null) {
      experimentCollection =
          ExperimentCollection.fromLabGuruJson(response.data);
    } else {
      experimentCollection!
          .addPage(ExperimentCollection.fromLabGuruJson(response.data).data);
    }

    return experimentCollection!;
  }

  @override
  Future<ExperimentCollection> searchExperiments(String query) async {
    dynamic response = await networkService
        .get(sprintf(rootURL + LabGuruAPI.search, [token, query]));
    if (response.statusCode == 401) {
      return (await authenticate()
          ? getExperiments()
          : throw ELNSessionExpired());
    }

    var projects = response.data['results'].map((e) {
      return e['_source'];
    });

    List<dynamic> listOfProjects = [];
    for (var project in projects) {
      listOfProjects.add(project);
    }

    experimentCollection =
        ExperimentCollection.fromLabGuruJson(listOfProjects, search: true);
    return experimentCollection!;
  }

  /* Obtain and store the users available projects */
  Future<bool> getProjects() async {
    var projects = (await networkService
            .get(sprintf(rootURL + LabGuruAPI.projects, [token])))
        .data;

    print('projects $projects');
    projectRegister = {};
    for (var p in projects) {
      print('project $p');
      projectRegister.addAll({p['id']: p['title']});
    }

    print('projectRegister $projectRegister');
    experimentCollection?.projects = projectRegister;

    return projectRegister.entries.length > 0;
  }

  @override
  Future<List<ProtocolModel>> getProtocols(
      ExperimentModel experimentModel) async {
    experimentModel.protocols = [];
    List<ProtocolModel> protocolList = [];
    dynamic experimentID = experimentModel.projectID;

    var response = await networkService.get(
        sprintf(rootURL + LabGuruAPI.steps, [experimentID, token]),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json'
        });

    if (response.data.isEmpty) {
      protocolList.add(new ProtocolModel(descriptions: [
        new ProtocolStepModel(textContent: "NO PROTOCOL FOUND")
      ]));

      return protocolList;
    } else {
      var jsonData = response.data[0]['data'];
      List<dynamic> stepsData = json.decode(jsonData);

      List<ProtocolStepModel> protocolSteps = stepsData.map((item) {
        var document = parse(item['title']);
        var text = document.body!.text;

        text
            .replaceAll("&amp;", "&")
            .replaceAll(RegExp(r'<[^>]*>|&[^;]+;'), '');
        if (text.contains("Ascenscia step")) {
          String result = text.substring(0, text.indexOf('Ascenscia'));
          text = result;
        }

        return ProtocolStepModel(textContent: text);
      }).toList();

      if (protocolSteps.length == 0) {
        protocolList.add(new ProtocolModel(descriptions: [
          new ProtocolStepModel(textContent: "NO PROTOCOL FOUND")
        ]));
        return protocolList;
      }

      ProtocolModel y = new ProtocolModel(descriptions: protocolSteps);
      protocolList.add(y);
    }
    return protocolList;
  }

  @override
  Future<String> getOriginalProtocol(ExperimentModel model) async {
    return "";
  }

  @override
  Future<List<String>> getCustomSections(ExperimentModel model) async {
    return [];
  }

  @override
  Future<List<SampleModel>> getSamples(ExperimentModel model) async {
    return [];
  }

  @override
  Future<List<TableModel>> getTables(ExperimentModel model) async {
    return [];
  }

  Future<bool> sendTableToServer(
      ExperimentModel experimentModel, TableModel tableModel) async {
    return false;
  }

  Future<void> sendNotesToServer(ExperimentModel experimentModel) async {
    dynamic experimentID = experimentModel.experimentID;
    dynamic studyID = experimentModel.studyID;
    List<dynamic> updatedHTMLSteps = await getHtmlSteps(experimentID) ?? [];
    String updatedSteps = json.encode(updatedHTMLSteps);

    DateTime currentDate = DateTime.now();
    String dayMonthYear =
        '${currentDate.year}-${currentDate.month}-${currentDate.day}';

    Map<String, String> noteCategories = {"General Ascenscia Notes": ""};

    experimentModel.protocols.forEach((element) {
      noteCategories[element.name] = "";
    });

    var photoNotes = notes
        .where((n) => n.isImage && n.serverState != NoteModelServerState.sent);
    var textNotes = notes.where((n) =>
        !n.isImage &&
        n.serverState != NoteModelServerState.sent &&
        n.serverState != NoteModelServerState.editedSent);

    for (var note in textNotes) {
      if (note.isStepNote) {
        String content = updatedHTMLSteps[note.stepNumber]['title'];
        content = content +
            ''' \n <p><strong><span style="color: #e03e2d;"> Ascenscia step note taken at ${note.timeStamp.substring(0, 17).replaceAll("T", " ")} ${note.description} ${note.translation} </span></strong></p>''';

        updatedSteps = updateJsonTitle(updatedSteps, note.stepNumber, content);
        updatedHTMLSteps = json.decode(updatedSteps);

        await createStepNote(experimentID, updatedSteps).then((value) {
          if (note.serverState == NoteModelServerState.editedNotSent) {
            note.serverState = NoteModelServerState.editedSent;
            controller.add(note);
          } else {
            note.serverState = NoteModelServerState.sent;
            controller.add(note);
          }
        }).catchError((onError) {
          note.serverState = NoteModelServerState.failed;
          controller.add(note);
          throw new Exception(onError);
        });
      } else {
        noteCategories['General Ascenscia Notes'] =
            noteCategories['General Ascenscia Notes']! + note.htmlFormatting();
      }
    }

    var aggregatedNotes = noteCategories.entries.toList();
    for (var i = 0; i < aggregatedNotes.length; i++) {
      var noteValue = aggregatedNotes[i].value;
      if (noteValue.isNotEmpty) {
        var keyValue = aggregatedNotes[i].key;
        var uploaded = await createNote(experimentID, noteValue,
            "Ascenscia Notes for $keyValue at $dayMonthYear");
        textNotes
            .where((n) =>
                n.protocolName == keyValue ||
                keyValue == "General Ascenscia Notes")
            .forEach((n) {
          n.serverState = uploaded
              ? NoteModelServerState.sent
              : NoteModelServerState.failed;
          if (uploaded) {
            timelineService.noteSent();
          } else {
            controller.add(n);
          }
        });
      }
    }

    for (var note in photoNotes) {
      await createImageNote(note, studyID, experimentID).then((value) {
        note.serverState = NoteModelServerState.sent;
        controller.add(note);
      }).catchError((onError) {
        note.serverState = NoteModelServerState.failed;
        controller.add(note);
        throw new Exception();
      });
    }
    elementaService.createEvent('send_to_eln', {});
    return;
  }

  Future<bool> createNote(
      experimentID, descriptions, String sectionHeader) async {
    var body = {
      "token": token,
      "item": {
        "comment": descriptions.toString(),
        "commentable_id": experimentID,
        "commentable_type": "Projects::Experiment"
      }
    };

    var response = await networkService
        .post(sprintf(rootURL + LabGuruAPI.comments, []), body: body);

    if (response.statusCode != 201) {
      return false;
    }
    return true;
  }

  Future<bool> createStepNote(experimentID, updateNotes) async {
    var data = json.encode({
      "name": "Steps",
      "token": token,
      "data": updateNotes,
      "field_name": "description",
      "rows": null,
      "cols": null,
      "description": ""
    });

    try {
      var response = await networkService
          .put(sprintf(rootURL + LabGuruAPI.elements, [elementId]), body: data);
      if (response.statusCode != 200) {
        return false;
      } else {
        return true;
      }
    } catch (e) {
      return false;
    }
  }

  Future<bool> createImageNote(NoteModel note, studyID, experimentID) async {
    String newStudyID;

    if (studyID == null) {
      var response = await networkService
          .get(sprintf(rootURL + LabGuruAPI.experiment, [experimentID, token]));

      newStudyID = response.data["uuid"];
    } else {
      newStudyID = studyID;
    }

    try {
      var response = await networkService.postMultiPartLabGuru(
          sprintf(rootURL + LabGuruAPI.attachments, []),
          note.audioFile,
          note.imageCaption,
          token,
          newStudyID);

      if (response.statusCode != 201) {
        return false;
      } else {
        return true;
      }
    } catch (e) {
      return false;
    }
  }

  String updateJsonTitle(String jsonString, int index, String newText) {
    // Parse the JSON string into a List of dynamic objects (Maps)
    List<Map<String, dynamic>> jsonArray =
        List<Map<String, dynamic>>.from(jsonDecode(jsonString));

    // Ensure the index is valid
    if (index < 0 || index >= jsonArray.length) {
      throw RangeError(
          "Index out of range. Must be within the bounds of the JSON array.");
    }

    // Update the title of the specified item
    Map<String, dynamic> item = jsonArray[index];

    if (item.containsKey('title')) {
      item['title'] = "$newText";
    }

    return jsonEncode(jsonArray);
  }

  Future<List<Map<dynamic, dynamic>>?> getHtmlSteps(experimentID) async {
    var htmlStepsWithFieldID = <Map>[];
    // GET ALL ORIGINAL STEPS IN HTML AND PUT IN LIST
    var response = await networkService.get(
        sprintf(rootURL + LabGuruAPI.steps, [experimentID, token]),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json'
        });

    List<dynamic> data = response.data;

    if (data.isNotEmpty) {
      elementId = response.data[0]['id'];
      var sections = response.data[0]['data'];
      List<dynamic> protocolSections = jsonDecode(sections);

      var listedProcs = protocolSections.toList();
      for (int i = 0; i < protocolSections.length; i++) {
        var element = listedProcs[i];
        var mapping = new Map();

        mapping['title'] = element['title'];
        mapping['timer'] = element['timer'];
        mapping['completed'] = element['completed'];

        htmlStepsWithFieldID.add(mapping);
      }
    }

    return htmlStepsWithFieldID;
  }

  @override
  void initialize(TimelineService t, NetworkService x, ElementaService y,
      NotesService z, String root, String accessToken,
      [args]) {
    timelineService = t;
    networkService = x;
    elementaService = y;
    notesService = z;
    rootURL = root;
    token = accessToken;
  }

  @override
  void reportEvent(String eventName, Map<String, dynamic> params) {
    params.addAll({'api': 'LabGuru'});
    elementaService.createEvent(eventName, params);
  }

  @override
  Future<void> setQueryParameters(Map<dynamic, String> params) async {
    if (params['projects'] == 'Any' || params['projects'] == null) {
      currentProject = null;
    } else if (params['projects'] != null) {
      print(params['projects']);
      currentProject = projectRegister.entries
          .firstWhere((element) => element.value == params['projects'],
              orElse: null)
          .value;
    }
  }

  void buildQuery() {
    print('on pull buildQuery');
    if (currentProject == null || currentProject == 'Any') {
      queryParameters = null;
    } else {
      queryParameters =
          'filter%5Blogic%5D=and&filter%5Bfilters%5D%5B0%5D%5Bfield%5D=project.title&filter%5Bfilters%5D%5B0%5D%5Boperator%5D=eq&filter%5Bfilters%5D%5B0%5D%5Bvalue%5D=$currentProject';
    }
    print("Using query: $queryParameters");
  }

  @override
  void resetPageData() {
    currentPage = 1;
    experimentCollection?.data = [];
  }
}
