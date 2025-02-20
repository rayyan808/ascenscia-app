import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/app_errors.dart';
import 'package:ascenscia/app/data/api/notebooks/biovia/constants.dart';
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
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:sprintf/sprintf.dart';

import '../../../models/experiment_model.dart';
import '../../../models/protocol_model.dart';
import '../../../models/sample_model.dart';

class Biovia implements NotebookInterface {
  NotificationService notificationService = getIt<NotificationService>();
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
  late String username;
  late String password;
  @override
  late String rootURL;
  @override
  Future<bool> authenticate() async {
    try {
      if (token == null) {
        debugPrint("Tokenn null");
        var bytes = utf8.encode("$username:$password");
        var base64Str = base64.encode(bytes);
        var headers = {"Authorization": "Basic $base64Str"};
        var response = await networkService.get(rootURL + BioviaAPI.login,
            headers: headers);
        var jsonResponse = jsonDecode(response.data);
        if (jsonResponse['notebook'][0]['value'] == null) {
          return false;
        } else {
          token = base64Str;
          return true;
        }
      } else {
        var response = await networkService.get(rootURL + BioviaAPI.me,
            headers: {'Authorization': 'Basic $token'});
        if (response.statusCode == 200) {
          return true;
        } else {
          return false;
        }
      }
    } catch (e) {
      reportEvent("authenticaton-failure", {"Error": e.toString()});
      return false;
    }
  }

  @override
  Future<ExperimentCollection> getExperiments([String? identifier]) async {
    var skip = currentPage * 20;
    var response = await networkService.get(
        sprintf(rootURL + BioviaAPI.experiments, [skip]),
        headers: {'Authorization': 'Basic $token'});
    if (response.statusCode == 401) {
      return (await authenticate()
          ? getExperiments()
          : throw ELNSessionExpired());
    }
    if (experimentCollection == null) {
      experimentCollection = ExperimentCollection.fromBioviaJson(response.data);
    } else {
      experimentCollection!
          .addPage(ExperimentCollection.fromBioviaJson(response.data).data);
    }
    return experimentCollection!;
  }

  @override
  Future<ExperimentCollection> searchExperiments(String query) async {
    var response = await networkService.get(
        sprintf(rootURL + BioviaAPI.search, [query]),
        headers: {'Authorization': 'Basic $token'});
    if (response.statusCode == 401) {
      return (await authenticate()
          ? getExperiments()
          : throw ELNSessionExpired());
    }
    List<dynamic> listOfProjects = response.data;
    experimentCollection = ExperimentCollection.fromBioviaJson(listOfProjects);
    return experimentCollection!;
  }

  @override
  Future<List<ProtocolModel>> getProtocols(
      ExperimentModel experimentModel) async {
    experimentModel.protocols = [];
    List<ProtocolModel> protocolList = [];
    dynamic experimentID = experimentModel.experimentID;
    List<String> steps = [];
    var x = await networkService.get(
        sprintf(rootURL + BioviaAPI.protocols, [experimentID]),
        headers: {'Authorization': 'Basic $token'});
    var sections = x.data;
    if (sections[0]['name'] == 'Data') {
      protocolList.add(new ProtocolModel(descriptions: [
        new ProtocolStepModel(textContent: "NO PROTOCOL FOUND")
      ]));
      return protocolList;
    }

    var protocolSections = sections.where((element) =>
        element['title'].toString().contains('Ascenscia Protocol'));
    var listedProcs = protocolSections.toList();
    if (listedProcs.length == 0) {
      // notificationService
      //     .notifyClientError('This experiment is not formatted for Ascenscia');
      protocolList.add(new ProtocolModel(descriptions: [
        new ProtocolStepModel(textContent: "NO PROTOCOL FOUND")
      ]));
      return protocolList;
    }

    // Convert the protocol steps, add to list of protocol steps.
    for (int i = 0; i < listedProcs.length; i++) {
      List<ProtocolStepModel> protocolSteps = [];
      steps = [];
      var element = listedProcs[i];
      if (element['sectiondata'] != "") {
        var rawSteps = element['sectiondata'][0]['Formats'][0]['Content'];
        var splitted = rawSteps.split(RegExp(r'~(\d+):'));
        splitted.forEach((step) {
              if (step != "")
                {
                  var protocolStep = ProtocolStepModel(textContent: step);
                 // Check for timers
                  var timerList = RegexParsers().extractTimerStrings(step.toString());
                  if(timerList.isNotEmpty){
                    print(timerList[0]);
                    List<int>? timerTimes = RegexParsers().parseTimeStringToList(timerList[0]);
                    protocolStep.timer = timerTimes;
                  }
                  protocolSteps.add(protocolStep);
                  }
            });
      }
      if (protocolSteps.length == 0) {
        protocolList.add(new ProtocolModel(descriptions: [
          new ProtocolStepModel(textContent: "NO PROTOCOL FOUND")
        ]));
        return protocolList;
      }

      ProtocolModel y = new ProtocolModel(descriptions: protocolSteps);
      try {
        String name = element['title'].split('- ')[1];
        y.name = name;
      } catch (error) {
        debugPrint('error');
      }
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

  int checkLengthNotesBiovia() {
    var count = 0;
    for (var note in notes) {
      if (note.isUnsentTextNote()) {
        count++;
      }
    }
    return count;
  }

  Future<bool> sendTableToServer(
      ExperimentModel experimentModel, TableModel tableModel) async {
    return false;
  }

  Future<bool> syncProtocolsWithServer(ExperimentModel experimentModel) async {
    throw "UNIMPLEMENTED";
  }

  Future<bool> sendNotesToServer(ExperimentModel experimentModel) async {
    dynamic experimentID = experimentModel.experimentID;
    // Sending notes count is used to check if it is the last note
    int sendingNotesCount = 0;
    int notesLen = checkLengthNotesBiovia();
    String notesDescriptions = "";

    /// FIRST SEND THE IMAGE NOTES
    try {
      for (var note in notes) {
        if (note.serverState == NoteModelServerState.sent ||
            note.serverState == NoteModelServerState.editedSent) {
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
              throw new Exception();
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
    var noteObject = BioviaAPI.noteObject;
    noteObject['sectiondata'][0]['Formats'][0]['Content'] = descriptions;
    var response = await networkService.post(
        sprintf(rootURL + BioviaAPI.sections, [experimentID]),
        body: noteObject,
        headers: {
          "X-Requested-With": "HTTP Client",
          'Authorization': 'Basic $token'
        });
    if (response.statusCode != 201) {
      return false;
    }
    return true;
  }

  Future<bool> createStepNote(experimentID, updateNotes) async {
    throw "UNINPLEMENTED";
  }

  Future<bool> createImageNote(NoteModel note, experimentID) async {
    List<int> postData = File(note.audioFile).readAsBytesSync();
    var xml =
        sprintf(BioviaAPI.xml, [note.imageCaption, base64.encode(postData)]);
    var response = await networkService.postImg(
        sprintf(rootURL + BioviaAPI.sections, [experimentID]),
        body: xml,
        headers: {
          "X-Requested-With": "HTTP Client",
          "content-Type": "application/xml",
          'Authorization': 'Basic $token'
        });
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
    params.addAll({'api': 'Biovia'});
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

  @override
  void refreshPageData() {
    return;
  }
}
