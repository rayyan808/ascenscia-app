import 'dart:async';
import 'dart:convert';

import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/app_errors.dart';
import 'package:ascenscia/app/data/api/notebooks/notebook_interface.dart';
import 'package:ascenscia/app/data/api/notebooks/rspace/constants.dart';
import 'package:ascenscia/app/data/models/experiment_collection.dart';
import 'package:ascenscia/app/data/models/note_model.dart';
import 'package:ascenscia/app/data/models/timeline_event_model.dart';
import 'package:ascenscia/app/prisma/activitySchema.dart';
import 'package:ascenscia/app/services/elementa_service.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notes_service.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/timeline_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sprintf/sprintf.dart';

import '../../../models/experiment_model.dart';
import '../../../models/protocol_model.dart';
import '../../../models/sample_model.dart';
import '/app/app_api_url.dart';

class RSpace implements NotebookInterface {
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
  @override
  late String rootURL;
  Future<bool> authenticate() async {
    try {
      debugPrint("Requesting to ${rootURL} ${RSpaceAPI.whoAmI}");
      var statusResponse = await networkService.get(
          sprintf(rootURL + RSpaceAPI.whoAmI, []),
          headers: {'apiKey': token});
      if (statusResponse.statusCode != 200) {
        debugPrint(statusResponse.data);
        reportEvent("AUTHORIZATION FAILED", {'api': 'RSpace'});
        return false;
      }
    } catch (e) {
      throw e;
      return false;
    }
    return true;
  }

  @override
  Future<ExperimentCollection> getExperiments([String? identifier]) async {
    var endpoint = sprintf(rootURL + RSpaceAPI.experiments, [currentPage]);
    debugPrint("[RSpace Interface] Requesting to $endpoint");
    var response =
        await networkService.get(endpoint, headers: {'apiKey': token});
    if (response.statusCode == 401) {
      return (await authenticate()
          ? getExperiments()
          : throw ELNSessionExpired());
    }
    if (experimentCollection == null) {
      experimentCollection = ExperimentCollection.fromRSpaceJson(response.data);
    } else {
      experimentCollection!
          .addPage(ExperimentCollection.fromRSpaceJson(response.data).data);
    }
    return experimentCollection!;
  }

  @override
  Future<ExperimentCollection> searchExperiments(String query) async {
    var endpoint = sprintf(rootURL + RSpaceAPI.search, [query]);
    debugPrint("Searching for experiment at $endpoint");
    var response = await networkService.get(
        sprintf(rootURL + RSpaceAPI.search, [query]),
        headers: {'apiKey': token});
    if (response.statusCode == 401) {
      return (await authenticate()
          ? getExperiments()
          : throw ELNSessionExpired());
    }
    experimentCollection = ExperimentCollection.fromRSpaceJson(response.data);
    return experimentCollection!;
  }

  @override
  Future<List<ProtocolModel>> getProtocols(
      ExperimentModel experimentModel) async {
    // Reset protocols
    experimentModel.protocols = [];
    dynamic experimentID = experimentModel.experimentID;
    List<ProtocolModel> protocolList = [];
    var processingList = [];
    var x;
    try {
      x = await networkService.get(
          sprintf(rootURL + RSpaceAPI.protocols, [experimentID]),
          headers: {'apiKey': token});
    } catch (e) {
      if (e is DioException) {
        String message = "Error getting this RSpace protocol";
        if (e.response!.data["message"] ==
            "failed to lazily initialize a collection of role: com.researchspace.model.inventory.Container.barcodes, could not initialize proxy - no Session") {
          message =
              "This error occurs when you load samples in to your experiment that are on your workbench. Currently we are working together with RSpace for a solution! In the meantime, please remove the samples from this experiment in order to load it.";
        }
        throw ELNProtocolException(message);
      } else {
        throw e;
      }
    }
    // Find the right fields that contain the 'protocol step' title, and convert them in to protocol steps
    // debugPrint('data from this experiment: ' + x.data.toString());
    var sections = x.data['fields'];
    if (sections[0]['name'] == 'Data') {
      debugPrint('only data section found!');
      protocolList.add(new ProtocolModel(descriptions: ['NO PROTOCOL FOUND']));
      return protocolList;
    }

    // Get main protocol and add to processing list
    var mainProtocolSections = sections.where(
        (element) => element['name'].toString().contains('Protocol Step'));
    processingList.add(mainProtocolSections);

    // Get subprotocols and add to processing list
    var subProtocolRawSection1 = sections.where(
        (element) => element['name'].toString().contains("Subprotocol 1"));
    if (subProtocolRawSection1.isNotEmpty) {
      processingList.add(subProtocolRawSection1);
    }

    var subProtocolRawSection2 = sections.where(
        (element) => element['name'].toString().contains("Subprotocol 2"));
    if (subProtocolRawSection2.isNotEmpty) {
      processingList.add(subProtocolRawSection2);
    }

    // process list in to steps and add protocolmodels to experiment
    for (int i = 0; i < processingList.length; i++) {
      // convert the steps
      var steps = convertedSteps(processingList[i]);
      if (steps.length == 0) {
        protocolList
            .add(new ProtocolModel(descriptions: ['NO PROTOCOL FOUND']));
      } else {
        // make protocol model from steps
        ProtocolModel model = new ProtocolModel(descriptions: steps);
        i == 0 ? model.name = "Main protocol" : model.name = "Subprotocol ${i}";
        protocolList.add(model);
      }
    }
    ;
    return protocolList;
  }

  // Categorize subprotocol stepnumbers
  List<List<String>> categorizeSteps(List<String> steps) {
    List<List<String>> subprotocolSteps = [];
    for (String step in steps) {
      RegExpMatch? match = RegExp(r"Subprotocol (\d+)").firstMatch(step);
      if (match != null && match.groupCount >= 1) {
        int subprotocolNumber = int.parse(match.group(1)!);
        if (subprotocolSteps.length < subprotocolNumber) {
          for (int i = subprotocolSteps.length; i < subprotocolNumber; i++) {
            subprotocolSteps.add([]);
          }
        }
        subprotocolSteps[subprotocolNumber - 1].add(step);
      }
    }
    return subprotocolSteps;
  }

// Convert protocolsections in to steps
  List<String> convertedSteps(dynamic protocolSections) {
    List<String> steps = [];
    var listedProcs = protocolSections.toList();
    if (listedProcs.length == 0) {
      debugPrint('no protocol found');
      notificationService
          .notifyClientError('This experiment is not formatted for Ascenscia');
      return [];
    }
    // Convert the protocol steps, add to list of protocol steps. Additionally, add the raw html steps to another list to use as stepnotes
    for (int i = 0; i < protocolSections.length; i++) {
      var element = listedProcs[i];
      if (element['content'] != "") {
        // Add clean step to list
        String step = element['content']
            .replaceAll("&amp;", "&")
            .replaceAll(RegExp(r'<[^>]*>|&[^;]+;'), '');
        if (step.contains("Ascenscia step")) {
          String result = step.substring(0, step.indexOf('Ascenscia'));
          step = result;
        }
        steps.add(step);
      }
    }
    return steps;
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
    var experimentID = model.experimentID;
    var position = "";
    var result = await networkService.get(
        sprintf(rootURL.substring(0, rootURL.length - 3) + RSpaceAPI.samples,
            [experimentID]),
        headers: {
          'apiKey': token
        }); //@TODO: LIRRY: Magic number code smell, why is this here?
    List<SampleModel> samples = [];
    // CHECK IF THERE IS NO SAMPLE SECTION
    if (result.data.toString() == '[]') {
      debugPrint('No sample section found!');
      return [];
    } else {
      // CHECK IF SAMPLE SECTION EXISTS BUT IS EMPTY
      if (result.data[0]['materials'] != null) {
        result.data[0]['materials'].forEach((sample) async {
          // CHECK IF THERE IS NESTED CONTAINERS
          if (sample['invRec']['parentContainers'][0]['parentContainers']
                  .toString() !=
              '[]') {
            debugPrint("This sample has a nested parent container");
            var name = sample['invRec']['name'];
            var location = sample['invRec']['parentContainers'][0]
                ['parentContainers'][0]['name'];
            var locationDrawer =
                sample['invRec']['parentContainers'][0]['name'];

            // CHECK IF THE CTYPE IS A GRID, SO WE CAN GET A POSITION
            if (sample['invRec']['parentContainers'][0]['cType'] == "GRID") {
              debugPrint('Found a grid in the nested container');
              var columnPosition = sample['invRec']['parentLocation']['coordX'];
              var rowPosition = sample['invRec']['parentLocation']['coordY'];
              position = "Column $columnPosition, Row $rowPosition";
            }
            SampleModel sampleModel = new SampleModel(
                name: name,
                location: location,
                locationDrawer: locationDrawer,
                locationBox: position);
            samples.add(sampleModel);
          } else {
            var name = sample['invRec']['name'];
            var location = sample['invRec']['parentContainers'][0]['name'];

            // CHECK IF THE CTYPE IS A GRID, SO WE CAN GET A POSITION
            if (sample['invRec']['parentContainers'][0]['cType'] == "GRID") {
              debugPrint('Found a grid in the single container');
              var columnPosition = sample['invRec']['parentLocation']['coordX'];
              var rowPosition = sample['invRec']['parentLocation']['coordY'];
              position = "Column $columnPosition, Row $rowPosition";
            }
            SampleModel sampleModel = new SampleModel(
                name: name, location: location, locationBox: position);
            samples.add(sampleModel);
          }
        });
        return samples;
      }
      debugPrint('No samples found in sample section!');
      return [];
    }
  }

  @override
  Future<List<List>> getTables(ExperimentModel model) async {
    return [];
  }

  Future<bool> sendNotesToServer(ExperimentModel experimentModel) async {
    dynamic experimentID = experimentModel.experimentID;
    // Current ids and their contents are retrieved, index of normal notes is 0
    List originalHTMLText = await getOriginalHtmlSteps(experimentID);
    // debugPrint('original html text + ' + originalHTMLText.toString());

    // Get id of the the general notes section, and the original content
    String generalNotesContent = originalHTMLText[0]['content'].toString();
    var generalNotesID = originalHTMLText[0]['id'].toString();

    // Sending normal notes count is used to check if it is the last normal note
    int sendingNormalNotesCount = 0;
    int normalNotesLen = checkLengthGeneralNotes();
    // debugPrint('normal notes count = ' + normalNotesLen.toString());

    try {
      for (var note in notes) {
        if (note.serverState != NoteModelServerState.sent) {
          if (note.isImage == true) {
            await createImageNote(note).then((value) {
              note.serverState = NoteModelServerState.sent;
              controller.add(note);
              elementaService.createEvent('send_to_eln', {});
              timelineService.noteSent();
            }).catchError((onError) {
              note.serverState = NoteModelServerState.failed;
              controller.add(note);
              throw new Exception();
            });
          } else if (note.isStepNote == true) {
            // THE THE ID OF THE STEPNOTE AND THE ORIGINAL CONTENT (WE ADD THE PLUS 1 BECAUSE THE 0th INDEX IS FOR NORMAL NOTES)
            // MULTI PROTOCOL STEPNUMBER RESOLVING
            var id;
            String content;

            if (note.protocolNumber != 0) {
              Map<dynamic,
                  dynamic> foundName = originalHTMLText.firstWhere((element) =>
                      element['name'].toString() ==
                      ("Subprotocol ${note.protocolNumber} step ${note.stepNumber + 1}"))
                  as Map;
              id = foundName['id'].toString();
              content = foundName['content'].toString();
            } else {
              id = originalHTMLText[note.stepNumber + 1]['id'].toString();
              content =
                  originalHTMLText[note.stepNumber + 1]['content'].toString();
            }
            content = content +
                ''' \n <p><strong><span style="color: #e03e2d;"> Ascenscia step note taken at ${note.timeStamp.substring(0, 17).replaceAll("T", " ")} ${note.description} ${note.translation} </span></strong></p>''';

            // MAKE A NEW JSON
            var combinedNotes = new Map();
            combinedNotes['id'] = id;
            combinedNotes['content'] = content;

            // SEND TO API
            await createStepNote(experimentID, combinedNotes).then((value) {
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

            // IF ITS A NORMAL NOTE, KEEP ADDING UNTIL WE HAVE THE LAST NORMAL NOTE, THEN SEND TO SERVER
          } else {
            // ADD THE GENERAL NOTE TO THE CONTENT
            generalNotesContent = generalNotesContent +
                ''' \n <p><strong><span style="color: #e03e2d;"> Note taken at ${note.timeStamp.substring(0, 17).replaceAll("T", " ")}  ${note.description} ${note.translation} </span></strong></p>''';

            sendingNormalNotesCount++;

            // LAST NORMAL NOTE WAS ADDED, SENDING TO API
            if (sendingNormalNotesCount == normalNotesLen) {
              var combinedNotes = new Map();
              combinedNotes['id'] = generalNotesID;
              combinedNotes['content'] = generalNotesContent;
              await createNote(NoteModel(audioFile: "", description: ""), {
                'experimentID': experimentID,
                'descriptions': combinedNotes
              }).then((value) {
                // SET ALL GENERAL NOTES TO SENT
                for (note in notes) {
                  if (note.isStepNote == false && note.isImage == false) {
                    if (note.serverState ==
                        NoteModelServerState.editedNotSent) {
                      note.serverState = NoteModelServerState.editedSent;
                      controller.add(note);
                    } else {
                      note.serverState = NoteModelServerState.sent;
                      controller.add(note);
                    }
                  }
                }
              }).catchError((onError) {
                note.serverState = NoteModelServerState.failed;
                controller.add(note);
                throw onError.toString();
              });
            }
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
    var combinedNotes = params["descriptions"];
    var experimentID = params["experimentID"];

    var notes = json.encode(combinedNotes);
    var decoded = json.decode(notes);
    String id = decoded['id'];
    String content = decoded['content'];

    await networkService
        .put(sprintf(rootURL + 'documents/%s', [experimentID]), body: {
      "fields": [
        {'id': id, 'content': content}
      ]
    }, headers: {
      'apiKey': token
    });
    return true;
  }

  Future<bool> createStepNote(experimentID, updateNotes) async {
    var notes = json.encode(updateNotes);
    var decoded = json.decode(notes);
    String id = decoded['id'];
    String content = decoded['content'];
    await networkService
        .put(sprintf(rootURL + 'documents/%s', [experimentID]), body: {
      "fields": [
        {'id': id, 'content': content}
      ]
    }, headers: {
      'apiKey': token
    });
    return true;
  }

  Future<bool> createImageNote(NoteModel note) async {
    await networkService.postMultiPart(sprintf(rootURL + RSpaceAPI.images, []),
        note.audioFile, note.imageCaption,
        headers: {'apiKey': token});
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
    params.addAll({'api': 'RSpace'});
    elementaService.createEvent(eventName, params);
  }

  @override
  Future<void> setQueryParameters(Map<dynamic, String> params) async {
    print("[RSPACE] setQueryParameters not implemented");
    return;
  }

  @override
  void resetPageData() {
    currentPage = 0;
    experimentCollection?.data = [];
  }

  Future<List<Map<dynamic, dynamic>>> getOriginalHtmlSteps(experimentID) async {
    var htmlStepsWithFieldID = <Map>[];
    // GET ALL ORIGINAL STEPS IN HTML AND PUT IN LIST
    var x = await networkService.get(
        sprintf(rootURL + RSpaceAPI.protocols, [experimentID]),
        headers: {'apiKey': token});
    var sections = x.data['fields'];
    var protocolSections = sections.where((element) =>
        element['name'].toString().contains('Protocol Step') ||
        element['name'].toString().contains('Subprotocol'));

    // GET GENERAL NOTE SECTION AND ADD AT INDEX 0
    if (sections[0]['name'] == 'Data') {
      debugPrint('only data section found, sending notes there');
      var generalMapping = new Map();
      generalMapping['id'] = sections[0]['id'];
      generalMapping['content'] = sections[0]['content'];
      htmlStepsWithFieldID.add(generalMapping);
    } else {
      var noteSection = sections
          .where((element) => element['name'].toString() == "Elementa Notes")
          .toList();
      var generalMapping = new Map();
      generalMapping['id'] = noteSection[0]['id'];
      generalMapping['content'] = noteSection[0]['content'];
      htmlStepsWithFieldID.add(generalMapping);
    }

    // LOOP OVER PROTOCOL STEPS AND ADD TO HTMLSTEPS
    var listedProcs = protocolSections.toList();
    for (int i = 0; i < protocolSections.length; i++) {
      var element = listedProcs[i];
      var mapping = new Map();
      mapping['id'] = element['id'];
      mapping['content'] = element['content'];
      mapping['name'] = element['name'];
      htmlStepsWithFieldID.add(mapping);
    }
    return htmlStepsWithFieldID;
  }

  int checkLengthGeneralNotes() {
    var count = 0;
    for (var note in notes) {
      if (note.isStepNote == false &&
          note.isImage == false &&
          note.serverState != NoteModelServerState.sent) {
        count++;
      }
    }
    return count;
  }

  @override
  Future<bool> uploadTimeline(
      ActivitySchema activity, ExperimentModel model) async {
    return await createNote(NoteModel(audioFile: "", description: ""), {
      'experimentID': model.experimentID,
      'descriptions': activity.spread().toString()
    });
  }
}
