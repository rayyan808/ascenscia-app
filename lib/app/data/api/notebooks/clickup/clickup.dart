import 'dart:async';
import 'dart:convert';

import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/app_errors.dart';
import 'package:ascenscia/app/data/api/notebooks/clickup/constants.dart';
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
import 'package:ascenscia/app/utilities/regex_parsers.dart';
import 'package:ascenscia/main.dart';
import 'package:html/parser.dart';
import 'package:sprintf/sprintf.dart';

import '../../../models/experiment_model.dart';
import '../../../models/protocol_model.dart';
import '../../../models/sample_model.dart';

class ClickUp implements NotebookInterface {
  NotificationService notificationService = getIt<NotificationService>();
  /*=================== NOTEBOOK OVERRIDES =================*/
  @override
  late dynamic token;
  @override
  ExperimentCollection? experimentCollection =
      ExperimentCollection.fromExperimentList([]);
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
  dynamic currentSpace;
  dynamic currentFolder;
  String? queryParameters = null;
  late String username;
  late String password;
  @override
  late String rootURL;
  late int elementId;
  Map<dynamic, String> teamsRegister = {};
  Map<dynamic, String> spaceRegister = {};
  Map<dynamic, String> folderRegister = {};
  Map<dynamic, String> listRegister = {};
  @override
  Future<bool> authenticate() async {
    try {
      var authed = await getTeams(); 
        return authed ? await getSpaces() && await getFolders() && await getLists() : false;
    } catch (e) {
      reportEvent("authenticaton-failure", {"Error": e.toString()});
      return false;
    }
  }

  Future<bool> getTeams() async {
    var teams = await networkService.get(
        sprintf(rootURL + ClickUpAPI.team, []),
         headers: {'Authorization': token},
      );
    if (teams.statusCode == 401) {
      reportEvent("AUTHORIZATION FAILED", {'api': 'ClickUp'});
      return false;
    }
    teamsRegister = {};
    for (var g in teams.data['teams']) {
      teamsRegister.addAll({g['id']: g['name']});
    }
    experimentCollection!.teams = teamsRegister;
    print("TEAMS");
    print(teamsRegister);
    return true;
  }

  Future<bool> getSpaces() async {
    var teamID = teamsRegister.entries.first.key;
    var spaces = await networkService.get(
        sprintf(rootURL + ClickUpAPI.space, [teamID]),
         headers: {'Authorization': token},
      );
    if (spaces.statusCode == 401) {
      reportEvent("AUTHORIZATION FAILED", {'api': 'ClickUp'});
      return false;
    }
    spaceRegister = {};
    for (var g in spaces.data['spaces']) {
      spaceRegister.addAll({g['id']: g['name']});
    }
    experimentCollection!.spaces = spaceRegister;
    print("spaces");
    print(spaceRegister);
    currentSpace = spaceRegister.entries.first.key;
    return true;
  }

  Future<bool> getFolders() async {
    print(currentSpace);
    var folders = await networkService.get(
        sprintf(rootURL + ClickUpAPI.folder, [currentSpace]),
         headers: {'Authorization': token},
      );
    if (folders.statusCode == 401) {
      reportEvent("AUTHORIZATION FAILED", {'api': 'ClickUp'});
      return false;
    }
    folderRegister = {};
    for (var g in folders.data['folders']) {
      folderRegister.addAll({g['id']: g['name']});
    }
    experimentCollection!.folders = folderRegister;
    currentFolder = folderRegister.entries.first.key;
    print("folders");
    print(folderRegister);
    return true;
  }

  Future<bool> getLists() async {
    print(currentSpace);
    print(currentFolder);
    var lists = await networkService.get(
        sprintf(rootURL + ClickUpAPI.list, [currentFolder]),
         headers: {'Authorization': token},
      );
    if (lists.statusCode == 401) {
      reportEvent("AUTHORIZATION FAILED", {'api': 'ClickUp'});
      return false;
    }
    listRegister = {};
    for (var g in lists.data['lists']) {
      listRegister.addAll({g['id']: g['name']});
    }
    experimentCollection!.lists = listRegister;
    print("lists");
    print(listRegister);
    return true;
  }



  @override
  Future<ExperimentCollection> getExperiments([String? identifier]) async {
    await getLists();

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
    print("GETTING ALL EXPERIMENT..");
    var listID = listRegister.entries.first.key;
    var response = await networkService.get(
          sprintf(rootURL + ClickUpAPI.experiments, [listID]),
          headers: {'Authorization': token},
        );

    print(response);

    if (response.statusCode == 401) {
      return (await authenticate()
          ? getExperiments()
          : throw ELNSessionExpired());
    }
    if (experimentCollection == null) {
      print("EXPERIMENT COLLECTION WAS NULL");
      experimentCollection =
          ExperimentCollection.fromClickUpJson(response.data['tasks']);
    } else {
      print("EXPERIMENT COLLECTION WAS NOT NULL");
      experimentCollection!
          .addPage(ExperimentCollection.fromClickUpJson(response.data['tasks']).data);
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

 @override
Future<List<ProtocolModel>> getProtocols(
    ExperimentModel experimentModel) async {
  print("GETTING PROTOCOL STEPS");
  print(experimentModel.experimentID);
  experimentModel.protocols = [];
  List<ProtocolModel> protocolList = [];
  dynamic experimentID = experimentModel.experimentID;
  var response = await networkService.get(
          sprintf(rootURL + ClickUpAPI.experiment, [experimentID]),
          headers: {'Authorization': token},
  );

    print(response);
  

  if (response.data.isEmpty) {
    protocolList.add(ProtocolModel(descriptions: [
      ProtocolStepModel(textContent: "NO PROTOCOL FOUND")
    ]));
    return protocolList;
  } else {
    print(response.data);
    print("GOT HERE");
    var jsonData = response.data['markdown_description'].toString();
    protocolList = parseMarkdownToProtocols(jsonData);
  }
  return protocolList;
}

List<ProtocolModel> parseMarkdownToProtocols(String markdown) {
  final lines = markdown
      .split('\n')
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty)
      .toList();
  List<ProtocolModel> protocols = [];
  List<ProtocolStepModel> currentSteps = [];
  String? currentDay;
  String? currentStepTitle;
  List<String> currentStepActions = [];

  void _commitStep() {
    if (currentStepTitle != null) {
      List<int>? timerTimes = [];
      final fullText = (currentStepActions).join('\n');
      
      // Check for timers
      var timerList = RegexParsers().extractTimerStrings(fullText);
        if(timerList.isNotEmpty){
          timerTimes = RegexParsers().parseTimeStringToList(timerList[0]);
    }
      currentSteps.add(
        ProtocolStepModel(
          textContent: fullText,
          timer: timerTimes,
          action: 'step',
        ),
      );
    }
    currentStepTitle = null;
    currentStepActions.clear();
  }

  for (var line in lines) {
    // Detect a Day header
    final dayMatch = RegExp(r'\*\*Day\s+\d+\s+\(([^)]+)\)\*\*').firstMatch(line);
    if (dayMatch != null) {
      _commitStep();
      if (currentDay != null && currentSteps.isNotEmpty) {
        protocols.add(
          ProtocolModel(
            name: currentDay,
            descriptions: List.from(currentSteps),
          ),
        );
      }
      currentDay = line.replaceAll('**', '');
      currentSteps.clear();
      continue;
    }

    // Detect Step title
    final stepMatch = RegExp(r'\*\*Step\s+\d+\*\*').firstMatch(line);
    if (stepMatch != null) {
      _commitStep();
      currentStepTitle = line.replaceAll('*', '').trim();
      continue;
    }

    // Detect action line under a step
    final actionMatch = RegExp(r'^\*\s+(.+)').firstMatch(line);
    if (actionMatch != null && currentStepTitle != null) {
      currentStepActions.add(actionMatch.group(1)!);
    }
  }

  // Final commit
  _commitStep();
  if (currentDay != null && currentSteps.isNotEmpty) {
    protocols.add(
      ProtocolModel(
        name: currentDay,
        descriptions: List.from(currentSteps),
      ),
    );
  }

  return protocols;
}




  Future<bool> getProjects() async {
    try {
      var projects = (await networkService
              .get(sprintf(rootURL + LabGuruAPI.projects, [token])))
          .data;
      projectRegister = {};
      for (var p in projects) {
        projectRegister.addAll({p['id']: p['title']});
      }

      experimentCollection?.projects = projectRegister;
      return projectRegister.entries.isNotEmpty;
    } catch (e) {
      throw e;
    }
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

    Future<bool> syncProtocolsWithServer(ExperimentModel experimentModel) async {
    throw "UNIMPLEMENTED";
  }

  Future<void> sendNotesToServer(ExperimentModel experimentModel) async {
    dynamic experimentID = experimentModel.experimentID;
    List<dynamic> updatedHTMLSteps = [];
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

    if(containsUnsentStepNotes()){
      print("GOT STEPNOTES");
      var response = await networkService.get(
          sprintf(rootURL + ClickUpAPI.experiment, [experimentID]),
          headers: {'Authorization': token},
      );
      var originalMarkdownSteps = response.data['markdown_description'].toString();
      var injectedStepNotes = injectStepNotes(originalMarkdownSteps);
      print(injectedStepNotes);
      await createStepNote(experimentID, injectedStepNotes).then((value) {
          if (value) {
             var unsentStepNotes = notes.where((n) =>
              !n.isImage &&
              n.isStepNote &&
              n.serverState != NoteModelServerState.sent &&
              n.serverState != NoteModelServerState.editedSent);
           for(var note in unsentStepNotes){
            if (note.serverState == NoteModelServerState.editedNotSent) {
              note.serverState = NoteModelServerState.editedSent;
              controller.add(note);
            } else {
              note.serverState = NoteModelServerState.sent;
              controller.add(note);
            }
          }
          }
        }).catchError((onError) {
          var unsentStepNotes = notes.where((n) =>
              !n.isImage &&
              n.isStepNote &&
              n.serverState != NoteModelServerState.sent &&
              n.serverState != NoteModelServerState.editedSent);
          for(var note in unsentStepNotes){
          note.serverState = NoteModelServerState.failed;
          controller.add(note);
          throw new Exception(onError);
          }
        });
    }

    


    for (var note in textNotes) {
      if (note.isStepNote) {
        String content = updatedHTMLSteps[note.stepNumber]['title'];
       final timestamp = note.timeStamp.substring(0, 16).replaceAll("T", " ");
        final markdownNote = """
        > **🧠 Ascenscia Step Note**  
        > ⏱️ *$timestamp*  
        > ${note.description}  
        > ${note.translation}
        """;

        content = "$content\n\n$markdownNote";
        updatedSteps = updateJsonTitle(updatedSteps, note.stepNumber, content);

      } else {
        noteCategories['General Ascenscia Notes'] =
            noteCategories['General Ascenscia Notes']! + note.noteformattingClickUp();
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
      await createImageNote(note, experimentID).then((value) {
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
      "comment_text": descriptions};
    print(body);
    var response = await networkService.post(
              sprintf(rootURL + ClickUpAPI.comment, [experimentID]),
              body: body,
              headers: {'Authorization': token,
              "Content-Type": "application/json"
              });
    print(response);
    if (response.statusCode != 200) {
      return false;
    }
    return true;
  }

  Future<bool> createStepNote(experimentID, updateNotes) async {
    var data = json.encode({
      "markdown_content": updateNotes
    });
    try {
      var response = await networkService.put(
          sprintf(rootURL + ClickUpAPI.experiment, [experimentID]),
          body: data,
          headers: {'Authorization': token,
          "Content-Type": "application/json"
          });
      print(response);
      if (response.statusCode != 200) {
        return false;
      } else {
        return true;
      }
    } catch (e) {
      return false;
    }
  }

  Future<bool> createImageNote(NoteModel note, experimentID) async {
    print("IN IMAGE NOTE");
    try {
      var response = await networkService.postMultiPartClickUp(
          sprintf(rootURL + ClickUpAPI.attachement, [experimentID]),
          note.audioFile,
          note.imageCaption,
          headers: {
            'content-type' : 'multipart/form-data',
            'Authorization': token
          });
        print(response);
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

  bool containsUnsentStepNotes(){
    var textNotes = notes.where((n) =>
        !n.isImage &&
        n.serverState != NoteModelServerState.sent &&
        n.serverState != NoteModelServerState.editedSent);
    for (var note in textNotes) {
      if (note.isStepNote) {
        return true;
        }
      }
      return false;
  }


  String injectStepNotes(String markdownText) {
    final lines = markdownText.split('\n');

  final Map<int, List<String>> notesByStep = {};
    for (final note in notes) {
      if(!note.isImage || note.isStepNote){
      final timestamp = note.timeStamp.substring(0, 16).replaceAll("T", " ");
      final markdownNote = [
        '',
        '> **Ascenscia Step Note**',
        '> ⏱️ *$timestamp*',
        '> ${note.description}',
        if (note.translation.isNotEmpty) '> ${note.translation}',
        ''
      ];
      notesByStep.putIfAbsent(note.stepNumber, () => []).addAll(markdownNote);
      }
    }

    List<String> updatedLines = [];
    int stepIndex = -1;
    bool inStep = false;
    int? currentStep = null;

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];

      // Detect new step
      final isStepTitle = RegExp(r'\*\*Step\s+\d+\*\*').hasMatch(line);
      if (isStepTitle) {
        if (currentStep != null && notesByStep.containsKey(currentStep)) {
          // Inject at end of previous step
          updatedLines.addAll(notesByStep[currentStep]!);
        }

        stepIndex++;
        currentStep = stepIndex;
        inStep = true;
      }

      // Detect next Day or Step header (i.e. end of current step)
      final isDayOrStepHeader =
          RegExp(r'\*\*Day\s+\d+|\*\*Step\s+\d+').hasMatch(line);
      if (inStep && isDayOrStepHeader && !isStepTitle) {
        if (currentStep != null && notesByStep.containsKey(currentStep)) {
          updatedLines.addAll(notesByStep[currentStep]!);
        }
        inStep = false;
        currentStep = null;
      }

      updatedLines.add(line);
    }

    // Catch final step
    if (currentStep != null && notesByStep.containsKey(currentStep)) {
      updatedLines.addAll(notesByStep[currentStep]!);
    }

    return updatedLines.join('\n');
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

  Future<void> setQueryParameters(Map<dynamic, String> params) async {
    if (params['project'] == 'Any' || params['project'] == null) {
      currentProject = null;
    } else if (params['project'] != null &&
        params['project'] != currentProject) {
      currentProject = projectRegister.entries
          .firstWhere((element) => element.value == params['project'],
              orElse: null)
          .value;
    }
  }

  @override
  void resetPageData() {
    currentPage = 1;
    experimentCollection?.data = [];
  }

  @override
  void refreshPageData() {
    currentProject = null;
    queryParameters = null;
    experimentCollection!.projects = {};
  }
}
