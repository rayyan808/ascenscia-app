import 'dart:async';
import 'dart:convert';

import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/data/models/note_model.dart';
import 'package:elementa/app/services/notes_service.dart';
import 'package:elementa/app/services/notification_service.dart';
import 'package:elementa/app/services/timeline_service.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../models/protocol_model.dart';
import '/app/app_api_url.dart';
import 'package:elementa/app/data/api/notebooks/notebook_interface.dart';
import 'package:elementa/app/services/elementa_service.dart';
import 'package:elementa/app/services/network_service.dart';
import 'package:elementa/app/data/models/experiment_collection.dart';
import 'package:sprintf/sprintf.dart';

import '../../models/experiment_model.dart';
import '../../models/sample_model.dart';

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
  late String experimentQuery = rootUrl + 'documents';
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
  late String rootUrl;
  Future<bool> authenticate() async {
    try {
      print("Requesting to ${rootUrl + 'status'}");
      var statusResponse =
          await networkService.get(sprintf(rootUrl + 'status', []));

      if (statusResponse.statusCode != 200) {
        reportEvent("AUTHORIZATION FAILED", {'api': 'RSpace'});
        return false;
      }
    } catch (_) {
      return false;
    }
    return true;
  }

  @override
  Future<ExperimentCollection> getExperiments([String? identifier]) async {
    print("Requesting to ${rootUrl + 'documents'}");
    var response =
        await networkService.get(sprintf(RSpaceApi.experiments, [currentPage]));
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
    print("Searching for experiment at to ${rootUrl + 'documents'}");
    var response = await networkService.get(sprintf(RSpaceApi.search, [query]));
    print(response.data);
    experimentCollection = ExperimentCollection.fromRSpaceJson(response.data);
    return experimentCollection!;
  }

  @override
  Future<ProtocolModel> getProtocols(ExperimentModel experimentModel) async {
    dynamic experimentID = experimentModel.experimentID;
    List<String> steps = [];
    List<String> htmlSteps = [];
    var x = await networkService
        .get(sprintf(rootUrl + 'documents/%s', [experimentID]));
    // Find the right fields that contain the 'protocol step' title, and convert them in to protocol steps
    // print('data from this experiment: ' + x.data.toString());
    var sections = x.data['fields'];
    print(sections);

    // IF IT IS BASED ON A NORMAL DOCUMENT, LOAD WITHOUT PROTOCOL

    if (sections[0]['name'] == 'Data') {
      print('only data section found!');
      return new ProtocolModel(descriptions: ['NO PROTOCOL FOUND']);
    }

    // print('fields are: ' + sections.toString());
    var protocolSections = sections.where(
        (element) => element['name'].toString().contains('Protocol Step'));
    print('protocol sections are: ' + protocolSections.toString());
    var listedProcs = protocolSections.toList();
    if (listedProcs.length == 0) {
      print('no protocol found');
      ProtocolModel y = new ProtocolModel(descriptions: steps);
      notificationService
          .notifyClientError('This experiment is not formatted for Elementa');
      return y;
    }
    // Convert the protocol steps, add to list of protocol steps. Additionally, add the raw html steps to another list to use as stepnotes
    for (int i = 0; i < protocolSections.length; i++) {
      var element = listedProcs[i];
      if (element['content'] != "") {
        // Add clean step to list
        String step = element['content']
            .replaceAll("&amp;", "&")
            .replaceAll(RegExp(r'<[^>]*>|&[^;]+;'), '');
        if (step.contains("Elementa step")) {
          print('found a step with a stepnote!');
          String result = step.substring(0, step.indexOf('Elementa'));
          step = result;
        }
        steps.add(step);
      }
    }
    if (steps.length == 0) {
      print('all steps are empty');
      return new ProtocolModel(descriptions: ["NO PROTOCOL FOUND"]);
    }
    print('finished loading rspace protocol');
    print(htmlSteps);
    return new ProtocolModel(descriptions: steps);
  }

  @override
  Future<String> getOriginalProtocol(ExperimentModel model) async {
    return await "";
  }

  @override
  Future<List<String>> getCustomSections(ExperimentModel model) async {
    return await [];
  }

  @override
  Future<List<SampleModel>> getSamples(ExperimentModel model) async {
    if (rootUrl.contains('community')) {
      print("no samples for community version");
      return [];
    } else {
      var experimentID = model.experimentID;
      print("the experiment id = $experimentID");
      var position = "";
      var result = await networkService.get(sprintf(
          rootUrl.substring(0, rootUrl.length - 3) +
              'inventory/v1/listOfMaterials/forDocument/%s',
          [experimentID]));
      List<SampleModel> samples = [];
      // CHECK IF THERE IS NO SAMPLE SECTION
      if (result.data.toString() == '[]') {
        print('No sample section found!');
        return [];
      } else {
        print('Sample section found, getting samples');
        // CHECK IF SAMPLE SECTION EXISTS BUT IS EMPTY
        if (result.data[0]['materials'] != null) {
          result.data[0]['materials'].forEach((sample) async {
            // CHECK IF THERE IS NESTED CONTAINERS
            if (sample['invRec']['parentContainers'][0]['parentContainers']
                    .toString() !=
                '[]') {
              print("This sample has a nested parent container");
              print(
                  'Container is ${sample['invRec']['parentContainers'][0]['parentContainers']}');
              var name = sample['invRec']['name'];
              var location = sample['invRec']['parentContainers'][0]
                  ['parentContainers'][0]['name'];
              var locationDrawer =
                  sample['invRec']['parentContainers'][0]['name'];

              // CHECK IF THE CTYPE IS A GRID, SO WE CAN GET A POSITION
              print(sample['invRec']['parentContainers'][0]['cType']);
              if (sample['invRec']['parentContainers'][0]['cType'] == "GRID") {
                print('Found a grid in the nested container');
                print(sample['invRec']['parentLocation']);
                var columnPosition =
                    sample['invRec']['parentLocation']['coordX'];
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
              print('this sample has no nested parent container');
              var name = sample['invRec']['name'];
              var location = sample['invRec']['parentContainers'][0]['name'];
              print(sample['invRec']['parentContainers'][0]['cType']);

              // CHECK IF THE CTYPE IS A GRID, SO WE CAN GET A POSITION
              if (sample['invRec']['parentContainers'][0]['cType'] == "GRID") {
                print('Found a grid in the single container');
                print(sample['invRec']['parentLocation']);
                var columnPosition =
                    sample['invRec']['parentLocation']['coordX'];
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
        print('No samples found in sample section!');
        return [];
      }
    }
  }

  @override
  Future<List<List>> getTables(ExperimentModel model) async {
    return await [];
  }

  Future<bool> sendNotesToServer(ExperimentModel experimentModel) async {
    dynamic experimentID = experimentModel.experimentID;
    // Current ids and their contents are retrieved, index of normal notes is 0
    List originalHTMLText = await getOriginalHtmlSteps(experimentID);
    // print('original html text + ' + originalHTMLText.toString());

    // Get id of the the general notes section, and the original content
    String generalNotesContent = originalHTMLText[0]['content'].toString();
    var generalNotesID = originalHTMLText[0]['id'].toString();

    // Sending normal notes count is used to check if it is the last normal note
    int sendingNormalNotesCount = 0;
    int normalNotesLen = checkLengthGeneralNotes();
    // print('normal notes count = ' + normalNotesLen.toString());

    try {
      for (var note in notes) {
        if (note.serverState == NoteModelServerState.sent) {
          print('note that was sent found!');
        } else {
          if (note.isImage == true) {
            await createImageNote(note).then((value) {
              note.serverState = NoteModelServerState.sent;
              controller.add(note);
              elementaService.createEvent('send_to_eln', {});
              timelineService.noteSent("Image");
            }).catchError((onError) {
              note.serverState = NoteModelServerState.failed;
              controller.add(note);
              throw new Exception();
            });
          } else if (note.isStepNote == true) {
            // print("the original html text for this step: " +
            //     originalHTMLText[note.stepNumber].toString());

            // THE THE ID OF THE STEPNOTE AND THE ORIGINAL CONTENT (WE ADD THE PLUS 1 BECAUSE THE 0th INDEX IS FOR NORMAL NOTES)
            var id = originalHTMLText[note.stepNumber + 1]['id'].toString();
            String content =
                originalHTMLText[note.stepNumber + 1]['content'].toString();

            // ADD THE CONTENT
            content = content +
                ''' \n <p><strong><span style="color: #e03e2d;"> Elementa step note taken at ${note.timeStamp.substring(0, 17).replaceAll("T", " ")} ${note.description} ${note.translation} </span></strong></p>''';

            // MAKE A NEW JSON
            var combinedNotes = new Map();
            combinedNotes['id'] = id;
            combinedNotes['content'] = content;

            // SEND TO API
            await createStepNote(experimentID, combinedNotes).then((value) {
              note.serverState = NoteModelServerState.sent;
              controller.add(note);
            }).catchError((onError) {
              note.serverState = NoteModelServerState.failed;
              controller.add(note);
              throw new Exception();
            });

            // IF ITS A NORMAL NOTE, KEEP ADDING UNTIL WE HAVE THE LAST NORMAL NOTE, THEN SEND TO SERVER
          } else {
            // ADD THE GENERAL NOTE TO THE CONTENT
            generalNotesContent = generalNotesContent +
                ''' \n <p><strong><span style="color: #e03e2d;"> Note taken at ${note.timeStamp.substring(0, 17).replaceAll("T", " ")}  ${note.description} ${note.translation} </span></strong></p>''';

            sendingNormalNotesCount++;

            // LAST NORMAL NOTE WAS ADDED, SENDING TO API
            if (sendingNormalNotesCount == normalNotesLen) {
              // print('normal notes count reached + ' + generalNotesContent);
              // Make a new json
              var combinedNotes = new Map();
              combinedNotes['id'] = generalNotesID;
              combinedNotes['content'] = generalNotesContent;
              await createNote(experimentID, combinedNotes).then((value) {
                // SET ALL GENERAL NOTES TO SENT
                for (note in notes) {
                  if (note.isStepNote == false && note.isImage == false) {
                    note.serverState = NoteModelServerState.sent;
                    controller.add(note);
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
        timelineService.noteSent(note.audioLength);
      }
      elementaService.createEvent('send_to_eln', {});
      return true;
    } on PlatformException catch (ex) {
      print(ex.message);
      return false;
    }
  }

  Future<bool> createNote(experimentID, combinedNotes) async {
    print('we are now in the put command');
    print('normal notes');
    var notes = json.encode(combinedNotes);
    var decoded = json.decode(notes);
    print(notes);
    String id = decoded['id'];
    String content = decoded['content'];

    var response = await networkService
        .put(sprintf(rootUrl + 'documents/%s', [experimentID]), body: {
      "fields": [
        {'id': id, 'content': content}
      ]
    });
    print(response);
    return true;
  }

  Future<bool> createStepNote(experimentID, updateNotes) async {
    print('we are now in the put command');
    var notes = json.encode(updateNotes);
    var decoded = json.decode(notes);
    print(notes);
    String id = decoded['id'];
    String content = decoded['content'];
    var response = await networkService
        .put(sprintf(rootUrl + 'documents/%s', [experimentID]), body: {
      "fields": [
        {'id': id, 'content': content}
      ]
    });
    print(response);
    return true;
  }

  Future<bool> createImageNote(NoteModel note) async {
    print('uploading photo to RSPace');
    print('${note.audioFile}');
    print('${note.imageCaption}');
    var response = await networkService.postMultiPart(
        sprintf(rootUrl + 'files', []), note.audioFile, note.imageCaption);
    print(response);
    return true;
  }

  @override
  void initialize(TimelineService t, NetworkService x, ElementaService y,
      NotesService z, String root,
      [args]) {
    timelineService = t;
    networkService = x;
    elementaService = y;
    notesService = z;
    rootUrl = root;
  }

  @override
  void reportEvent(String eventName, Map<String, dynamic> params) {
    params.addAll({'api': 'RSpace'});
    elementaService.createEvent(eventName, params);
  }

  @override
  Future<void> setQueryParameters(Map<dynamic, String> params) {
    throw ("UNIMPLEMENTED");
  }

  @override
  void resetPageData() {
    currentPage = 0;
    experimentCollection!.data = [];
  }

  Future<List<Map<dynamic, dynamic>>> getOriginalHtmlSteps(experimentID) async {
    var htmlStepsWithFieldID = <Map>[];
    // GET ALL ORIGINAL STEPS IN HTML AND PUT IN LIST
    var x = await networkService
        .get(sprintf(rootUrl + 'documents/%s', [experimentID]));
    var sections = x.data['fields'];
    var protocolSections = sections.where(
        (element) => element['name'].toString().contains('Protocol Step'));

    // GET GENERAL NOTE SECTION AND ADD AT INDEX 0
    if (sections[0]['name'] == 'Data') {
      print('only data section found, sending notes there');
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
        // print('normal note found');
        count++;
      }
    }
    return count;
  }
}
