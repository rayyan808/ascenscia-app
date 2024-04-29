import 'dart:async';

import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/app_errors.dart';
import 'package:ascenscia/app/data/api/notebooks/elabftw/constants.dart';
import 'package:ascenscia/app/data/api/notebooks/notebook_interface.dart';
import 'package:ascenscia/app/data/models/experiment_collection.dart';
import 'package:ascenscia/app/data/models/note_model.dart';
import 'package:ascenscia/app/data/models/timeline_event_model.dart';
import 'package:ascenscia/app/prisma/activitySchema.dart';
import 'package:ascenscia/app/services/elementa_service.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notes_service.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/timeline_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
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
    var response = await networkService.get(
        sprintf(rootURL + ElabFTWAPI.experiments, []),
        headers: {'Authorization': token});
    if (response.statusCode == 401) {
      return (await authenticate()
          ? getExperiments()
          : throw ELNSessionExpired());
    }
    List<dynamic> listOfProjects = response.data;
    experimentCollection = ExperimentCollection.fromElabftwJson(listOfProjects);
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
    List<String> steps = [];
    var x = await networkService.get(
        sprintf(rootURL + ElabFTWAPI.experiment, [experimentID]),
        headers: {'Authorization': token});
    var sections = x.data;
    var protocolSections = sections['steps'];
    print(protocolSections);
    // debugPrint('protocol sections are: ' + protocolSections.toString());
    var listedProcs = protocolSections.toList();
    if (listedProcs.length == 0) {
      debugPrint('no protocol found');
      ProtocolModel y = new ProtocolModel(descriptions: ["NO PROTOCOL FOUND"]);
      protocolList.add(y);
      notificationService.notifyClientError(
          'No protcol steps found, you can still make notes!');
      return protocolList;
    }
    // Convert the protocol steps, add to list of protocol steps.
    for (int i = 0; i < listedProcs.length; i++) {
      var element = listedProcs[i];
      if (element['body'] != "") {
        steps.add(element['body']);
      }
      ;
    }
    if (steps.length == 0) {
      var y = new ProtocolModel(descriptions: ["NO PROTOCOL FOUND"]);
      protocolList.add(y);
      return protocolList;
    }
    var z = new ProtocolModel(descriptions: steps);
    protocolList.add(z);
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
  Future<List<List>> getTables(ExperimentModel model) async {
    return [];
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
            await createNote(note, {
              'experimentID': experimentID,
              'descriptions': notesDescriptions
            }).then((value) {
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

  Future<bool> createNote(NoteModel note, params) async {
    var body = {"comment": params['descriptions']};
    var experimentID = params['experimentID'];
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

  @override
  Future<bool> uploadTimeline(
      ActivitySchema activity, ExperimentModel model) async {
    var result = createNote(NoteModel(audioFile: "", description: ""), {
      'experimentID': model.experimentID,
      'descriptions': activity.spread().toString()
    });
    return result;
  }
}
