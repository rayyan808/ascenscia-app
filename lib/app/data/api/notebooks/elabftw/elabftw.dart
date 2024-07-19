import 'dart:async';
import 'package:ascenscia/app/data/models/protocol_step_model.dart';
import 'package:html/parser.dart' show parse;
import 'package:html/dom.dart';

import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/app_errors.dart';
import 'package:ascenscia/app/data/api/notebooks/elabftw/constants.dart';
import 'package:ascenscia/app/data/api/notebooks/notebook_interface.dart';
import 'package:ascenscia/app/data/models/experiment_collection.dart';
import 'package:ascenscia/app/data/models/note_model.dart';
import 'package:ascenscia/app/data/models/table_model.dart';
import 'package:ascenscia/app/services/elementa_service.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notes_service.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/timeline_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:html/parser.dart';
import 'package:sprintf/sprintf.dart';

import '/app/app_api_url.dart';
import '../../../models/experiment_model.dart';
import '../../../models/protocol_model.dart';
import '../../../models/sample_model.dart';

class ElabFTW implements NotebookInterface {
  NotificationService notificationService = Get.find<NotificationService>();
  /*=================== NOTEBOOK OVERRIDES =================*/
  @override
  late dynamic token;
  @override
  ExperimentCollection? experimentCollection;
  @override
  int currentPage = 0;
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
  @override
  late String rootURL;
  @override
  Future<bool> authenticate() async {
    try {
      debugPrint("Requesting to ${rootURL + ElabFTWAPI.status}");
      var statusResponse = await networkService.get(
          sprintf(rootURL + ElabFTWAPI.status, []),
          headers: {'Authorization': token});
      if (statusResponse.statusCode != 200) {
        reportEvent("AUTHORIZATION FAILED", {'api': 'ElabFTW'});
        return false;
      }
    } catch (_) {
      return false;
    }
    return true;
  }

  @override
  Future<ExperimentCollection> getExperiments([String? identifier]) async {
    var skip = currentPage * 20;
    var response = await networkService.get(
        sprintf(rootURL + ElabFTWAPI.experiments, [skip]),
        headers: {'Authorization': token});
    if (response.statusCode == 401) {
      return (await authenticate()
          ? getExperiments()
          : throw ELNSessionExpired());
    }
    List<dynamic> listOfProjects = response.data;
    if (experimentCollection == null) {
       experimentCollection = ExperimentCollection.fromElabftwJson(listOfProjects);
    } else {
      experimentCollection!
          .addPage(ExperimentCollection.fromElabftwJson(response.data).data);
    }
    return experimentCollection!;
  }

  @override
  Future<ExperimentCollection> searchExperiments(String query) async {
    throw "UNIMPLEMENTED";
  }

  @override
  Future<List<ProtocolModel>> getProtocols(
      ExperimentModel experimentModel) async {
    dynamic experimentID = experimentModel.experimentID;
    List<ProtocolModel> protocolList = [];

    var x = await networkService.get(
        sprintf(rootURL + ElabFTWAPI.experiment, [experimentID]),
        headers: {'Authorization': token});
    //print(x.data['body']);

     // Parse the HTML content
  Document document = parse(x.data['body']);

  List<String> sections = [];
  StringBuffer currentSection = StringBuffer();
  bool collecting = false;

  // Function to add the current section to the list if it's not empty
  void addCurrentSection() {
    if (currentSection.isNotEmpty) {
      sections.add(currentSection.toString());
      currentSection = StringBuffer();
    }
  }

  // Traverse the document and process elements
  for (Element element in document.body!.children) {
    if (element.text.contains('⇒')) {
      if (collecting) {
        addCurrentSection();  // Start a new section
      }
      collecting = true;  // Start collecting elements
    }
    if (element.text.contains('⊗')) {
      addCurrentSection();  // End the current section
      collecting = false;  // Stop collecting elements
    }
    if (collecting) {
      currentSection.write(element.outerHtml);  // Add element to the current section
    }
  }

  print(sections.length);

  List<ProtocolStepModel> protocolSteps = analyzeSections(sections);
    var z = new ProtocolModel(descriptions: protocolSteps);
    protocolList.add(z);
    return protocolList;
  }

  List<ProtocolStepModel> analyzeSections(List<String> sections) {
    List<ProtocolStepModel> protocolSteps = [];
    for (String section in sections) {
      Document sectionDocument = parse(section);
      StringBuffer step = StringBuffer();
      ProtocolStepModel protocolStep = new ProtocolStepModel(textContent: "");
      // Extract text content
      for (Element element in sectionDocument.body!.children) {
        if (element.localName == 'table') {
          step.writeln("step includes a table");
          var rawTableMatrix = getTableData(element);
          protocolStep.tableData = new TableModel(matrix: rawTableMatrix, name: 'Protocol step table', isReadOnly: false, numberOfColumns: rawTableMatrix[0].length, numberOfRows: rawTableMatrix.length);
          print("CURRENT TABLE ${protocolStep.tableData}");
        } else {
          String textContent = element.text.replaceAll('⇒', '').trim();
          if (textContent.isNotEmpty) {
            protocolStep.textContent = textContent.toString().trim();
          }
        }
      }
      print(protocolStep.tableData.name);
      protocolSteps.add(protocolStep);
    }
    return protocolSteps;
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
  Future<List<TableModel>> getTables(ExperimentModel experimentModel) async {
    dynamic experimentID = experimentModel.experimentID;
    List<TableModel> tableList = [];

    var x = await networkService.get(
        sprintf(rootURL + ElabFTWAPI.experiment, [experimentID]),
        headers: {'Authorization': token});
    Document document = parse(x.data['body']);
    for (Element element in document.body!.children) {
        var tableData = getTableData(element);
        print(tableData);
        }
        // TODO: HOOK THIS TO NEW TABLE SYSTEM
    return [];
  }

  List<List<String>> getTableData(Element element){
     if (element.localName == 'table') {
          print("TABLE FOUND IN TABLE SECTION");
          print(element);
          final rows = element.querySelectorAll('tr');
          var tableData = rows.map((row) {
          final cells = row.querySelectorAll('th, td');
          return cells.map((cell) => cell.text).toList();
        }).toList();
        return tableData;
     } else {
        return [];
     }
  }

  int checkLengthNotesElabftw() {
    var count = 0;
    for (var note in notes) {
      if (note.isImage == false &&
          note.serverState != NoteModelServerState.sent) {
        count++;
      }
    }
    debugPrint('the count is $count');
    return count;
  }

    Future<bool> sendTableToServer(ExperimentModel experimentModel, TableModel tableModel) async{
    return false;
  }

  Future<bool> sendNotesToServer(ExperimentModel experimentModel) async {
    dynamic experimentID = experimentModel.experimentID;
    // Sending notes count is used to check if it is the last note
    int sendingNotesCount = 0;
    int notesLen = checkLengthNotesElabftw();
    String notesDescriptions = "";

    /// FIRST SEND THE IMAGE NOTES
    try {
      for (var note in notes) {
        if (note.serverState == NoteModelServerState.sent) {
          debugPrint('note that was sent found!');
        } else {
          if (note.isImage == true) {
            debugPrint("Image note found, throwing through notes api..");
            await createImageNote(note, experimentID).then((value) {
              note.serverState = NoteModelServerState.sent;
              controller.add(note);
            }).catchError((onError) {
              note.serverState = NoteModelServerState.failed;
              controller.add(note);
              throw new Exception();
            });
          }
        }
      }
    } on PlatformException catch (ex) {
      print(ex.message);
    }

    // FOR THE REMAINING TEXT NOTES, COMBINE THEM TOGETHER
    try {
      for (var note in notes) {
        if (note.serverState == NoteModelServerState.sent ||
            note.serverState == NoteModelServerState.editedSent) {
          debugPrint('note that was sent found!');
        } else {
          // ADD DESCRIPTION TO ONE STRING
          notesDescriptions = notesDescriptions + note.htmlFormatting();
          sendingNotesCount++;
          if (sendingNotesCount == notesLen) {
            await createNote(note, experimentID, notesDescriptions)
                .then((value) {
              for (note in notes) {
                if (note.serverState == NoteModelServerState.editedNotSent) {
                  note.serverState = NoteModelServerState.editedSent;
                  controller.add(note);
                } else {
                  note.serverState = NoteModelServerState.sent;
                  controller.add(note);
                }
              }
            }).catchError((onError) {
              note.serverState = NoteModelServerState.failed;
              controller.add(note);
              throw new Exception(onError);
            });
          }
        }
        timelineService.noteSent();
      }
      elementaService.createEvent('send_to_eln', {});
      return true;
    } on PlatformException catch (ex) {
      print(ex.message);
      return false;
    }
  }

  Future<bool> createNote(NoteModel note, experimentID, descriptions) async {
    var body = {"comment": descriptions};
    print(sprintf(rootURL + ElabFTWAPI.notes, [experimentID]));
    var response = await networkService.post(
        sprintf(rootURL + ElabFTWAPI.notes, [experimentID]),
        body: body,
        headers: {'Authorization': token});
    if (response.statusCode != 201) {
      return false;
    }
    return true;
  }

  Future<bool> createStepNote(experimentID, updateNotes) async {
    throw "UNINPLEMENTED";
  }

  Future<bool> createImageNote(NoteModel note, experimentID) async {
    var response = await networkService.postMultiPart(
        sprintf(rootURL + ElabFTWAPI.images, [experimentID]),
        note.audioFile,
        note.imageCaption,
        headers: {'Authorization': token});
    if (response.statusCode != 201) {
      return false;
    }
    return true;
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
    params.addAll({'api': 'ElabFTW'});
    elementaService.createEvent(eventName, params);
  }

  @override
  Future<void> setQueryParameters(Map<dynamic, String> params) {
    throw ("UNIMPLEMENTED");
  }

  @override
  void resetPageData() {
    currentPage = 0;
    experimentCollection?.data = [];
  }

  Future<List<Map<dynamic, dynamic>>> getOriginalHtmlSteps(experimentID) async {
    return [];
  }
}
