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
    RegExp changableValueRegex = RegExp(r'<in>(.*?)<\/in>'); // find changable values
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
        print("RAW STEPS");
        print(element['sectiondata'][0]);
        var splitted = rawSteps.split(RegExp(r'~(\d+):'));
        splitted.forEach((step) {
              if (step != "")
                {
                  var protocolStep = ProtocolStepModel(textContent: step);
                  // Check for changeable values
                  try {
                    List<String> inValues = changableValueRegex.allMatches(step).map((match) => match.group(1) ?? "").toList();
                      if(inValues.isNotEmpty){
                        protocolStep.changeValue = inValues[0];
                      }
                  } catch (e) {
                    print(e);
                  }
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
        print("ELEMENTS");
        y.id = element['id'];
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
    // GO OVER PROTOCOLS, IF IT HAS A CHANGABLE VALUE GET THE STEP NUMBER
    List<Map<String, dynamic>> changableList = [];
    final stepRegex = RegExp(r'<p.*?>.*?~\d+: Step \d+\..*?<\/p>', dotAll: true);
    
    for(var protocol in experimentModel.protocols){
      var counter = 0;
      for(var step in protocol.descriptions){
        counter = counter + 1;
        if(step.changeValue != null){
          changableList.add({
            'protocolId': protocol.id,
            'stepIndex': counter - 1,
            'newValue': step.changeValue  // <-- this is your new value
          });
        }
      }
    }
    // GET ORIGINAL HTMLS
    var x = await networkService.get(
        sprintf(rootURL + BioviaAPI.protocols, [experimentModel.experimentID]),
        headers: {'Authorization': 'Basic $token'});
    var sections = x.data;
    var protocolSections = sections.where((element) =>
        element['title'].toString().contains('Ascenscia Protocol')).toList();

    print(protocolSections);
    for(var protocol in protocolSections){
      String contentBeforeProtocol = "";
      var counter = 0;
      // SPLIT
      var rawSteps = protocol['sectiondata'][0]['Formats'][1]['Content'];
      final startOfFirstStep = rawSteps.indexOf('~1: Step 1.');
        if (startOfFirstStep > 0) {
          final preamble = rawSteps.substring(0, startOfFirstStep).trim();
          if (preamble.isNotEmpty) {
             contentBeforeProtocol = preamble;
          }
        }
      print("BEFORE ITS $contentBeforeProtocol");

      final steps = stepRegex.allMatches(rawSteps);

      print(protocol['id']);
      List<String> updatedSteps = [];

      for (var step in steps) {
        counter++;
        String stepHtml = step.group(0)!;

        for (var item in changableList) {
          if (item['protocolId'].toString() == protocol['id'].toString() &&
              item['stepIndex'].toString() == (counter - 1).toString()) {
            stepHtml = replaceEscapedInTag(stepHtml, item['newValue']);
            print("✅ Replaced Step HTML:");
            print(stepHtml);
            break; // break inner loop since we already matched and replaced
          }
        }

        updatedSteps.add(stepHtml);
      }
      print(updatedSteps);
      print(sprintf(rootURL + BioviaAPI.protocolOverwrite, [protocol['id']]));
      final payload = {
        "id": protocol['id'],
        "sectiontypeid": protocol['sectiontypeid'],
        "documentid": protocol['documentid'],
        "submitted": null,
        "lastedited": protocol['lastedited'],
        "lasteditedutcoffset": 0.0,
        "created": protocol['created'],
        "indexindocument": protocol['indexindocument'],
        "authorid": protocol['authorid'],
        "released": null,
        "releasedutcoffset": 0.0,
        "locked": null,
        "lockedutcoffset": 0.0,
        "lasteditedby": protocol['lasteditedby'],
        "sharingtypeid": protocol['sharingtypeid'],
        "renditionid": null,
        "signed": null,
        "countersigned": null,
        "title": protocol['title'],
        "sectionblockertype": protocol['sectionblockertype'],
        "multipleauthors": protocol['multipleauthors'],
        "lastindexinsection": protocol['lastindexinsection'],
        "Isreadonly": false,
        "Ismandatory": false,
        "Isfixed": false,
        "sectiondata": [
          {
            "datatypeid": 30,
            "Formats": [
              {
                "Mimetype": "text/html",
                "Content": updatedSteps.join("\n")
              }
            ]
          }
        ]
      };
      print(payload);


      var response = await networkService.put(
        sprintf(rootURL + BioviaAPI.protocolOverwrite, [protocol['id']]),
        body: payload,
        headers: {'Authorization': 'Basic $token', "X-Requested-With": "HTTP Client"});
      print(response);
    }
    return false;
  }

  String replaceEscapedInTag(String html, String newValue) {
    final inTagRegex = RegExp(r'&lt;in&gt;(.*?)&lt;\/in&gt;');

    int replaceCount = 0;
    return html.replaceAllMapped(inTagRegex, (match) {
      if (replaceCount == 0) {
        replaceCount++;
        return '&lt;in&gt;$newValue&lt;/in&gt;';
      }
      return match.group(0)!; // leave the rest unchanged
    });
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
