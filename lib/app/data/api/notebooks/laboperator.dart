import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:elementa/app/app_api_url.dart';
import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/data/api/notebooks/notebook_interface.dart';
import 'package:elementa/app/data/models/note_model.dart';
import 'package:elementa/app/services/elementa_service.dart';
import 'package:elementa/app/services/network_service.dart';
import 'package:elementa/app/data/models/experiment_collection.dart';
import 'package:elementa/app/services/notes_service.dart';
import 'package:elementa/app/services/timeline_service.dart';
import 'package:flutter/services.dart';
import 'package:sprintf/sprintf.dart';

import '../../models/experiment_model.dart';
import '../../models/protocol_model.dart';
import '../../models/sample_model.dart';

class LabOperator implements NotebookInterface {
  /*================= INTERFACE OVERRIDES ==========*/
  @override
  ExperimentCollection? experimentCollection;
  @override
  int currentPage = 0;
  @override
  late String experimentQuery;

  @override
  late TimelineService timelineService;
  @override
  late ElementaService elementaService;
  @override
  late NetworkService networkService;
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
  late String rootUrl;
  late String clientId;
  late String clientSecret;
  dynamic token;
  @override
  Future<bool> authenticate() async {
    try {
      if (token == null) {
        //Manual Login
        var params = {
          "username": username,
          "password": password,
          "scope": "read write",
          "grant_type": "client_credentials",
          "client_id": clientId,
          "client_secret": clientSecret
        };

        var response = await networkService.post(LabOperatorApi.login,
            body: jsonEncode(params));
        if (response.data['access_token'] == null) {
          throw "";
        } else {
          token = response.data['access_token'];
          return true;
        }
      } else {
        //Auto-Login attempt
        var status = await networkService.get(sprintf(LabOperatorApi.me, []));
        return status.statusCode == 200;
      }
    } catch (e) {
      reportEvent("authenticaton-failure", {"Error": e.toString()});
      return false;
    }
  }

  @override
  Future<ExperimentCollection> getExperiments([String? identifier]) async {
    dynamic listOfProjectsRaw =
        await networkService.get(sprintf(LabOperatorApi.workflows, []));
    //print(listOfProjectsRaw.data['data']);
    List<dynamic> listOfProjects = listOfProjectsRaw.data['data'];
    //Obtain a list of experiments and form an Experiment collection
    experimentCollection = /*listOfProjects == null ? ExperimentCollection.fromExperimentList([]) :*/
        ExperimentCollection.fromLabOperatorJson(listOfProjects);
    return experimentCollection!;
  }

  @override
  Future<ExperimentCollection> searchExperiments([String? identifier]) async {
    dynamic listOfProjectsRaw =
        await networkService.get(sprintf(LabOperatorApi.workflows, []));
    //print(listOfProjectsRaw.data['data']);
    List<dynamic> listOfProjects = listOfProjectsRaw.data['data'];
    //Obtain a list of experiments and form an Experiment collection
    experimentCollection = /*listOfProjects == null ? ExperimentCollection.fromExperimentList([]) :*/
        ExperimentCollection.fromLabOperatorJson(listOfProjects);
    return experimentCollection!;
  }

  Future<ProtocolModel> getProtocols(ExperimentModel experimentModel) async {
    ProtocolModel protocolModel;
    List<String> stepsList = [];
    //Query all entries with studyID and add all protocols inside the project
    print("Getting protocols inside project ${experimentModel.projectID}");
    dynamic rawResponse = await networkService.get(
        sprintf(LabOperatorApi.workflow, ["${experimentModel.projectID}"]));

    // POPULATE THE PROTOCOL (TEXT)
    //print(rawResponse.data['data']['attributes']['template']['steps']);
    // FOR EACH STEP, GET THE SUBSTEPS (THESE ARE CALLED PRIMARY)

    var steps = 0;
    String title = '';
    var substeps;
    rawResponse.data['data']['attributes']['template']['steps']
        .forEach((k, v) => {
              title = v['info']['title'],
              steps = steps + 1,
              substeps = 0,
              v['substeps'].forEach((substepKey) => {
                    if (substepKey.containsKey('primary'))
                      {
                        print('found one! $substepKey'),
                        substeps = substeps + 1,
                        print('$steps $substeps'),
                        stepsList.add('$title: $steps.$substeps')
                      }
                  }),
            });

    print('there are $steps steps');
    print(stepsList);

    protocolModel = new ProtocolModel(descriptions: stepsList);
    protocolModel.expJournalID = 'test';
    protocolModel.containerID = 'test';
    protocolModel.name = 'test';
    return protocolModel;
  }

  @override
  Future<List<SampleModel>> getSamples(ExperimentModel model) async {
    return await [];
  }

  @override
  Future<String> getOriginalProtocol(ExperimentModel model) async {
    return await "";
  }

  @override
  Future<List<List>> getTables(ExperimentModel model) async {
    return await [];
  }

  @override
  Future<List<String>> getCustomSections(ExperimentModel model) async {
    return await [];
  }

  Future<bool> sendNotesToServer(ExperimentModel experimentModel) async {
    try {
      for (var note in notes) {
        if (note.serverState == NoteModelServerState.sent) {
          print('note that was sent found!');
        } else {
          var entryID = experimentModel.studyID;
          await createNote(note, entryID).then((value) {
            note.serverState = NoteModelServerState.sent;
            controller.add(note);
          }); /*.catchError((onError) {
          
          note.serverState = NoteModelServerState.failed;
          controller.add(note);
          throw new Exception("Error during note upload to ELN");
        });*/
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

  Future<bool> createNote(NoteModel note, entryID) async {
    //Utilize entryID to append a note
    // print("Adding note to $entryID");
    // var response;
    // if(!note.isImage){
    //     response = await networkService.post(
    //     sprintf(LabOperatorApi.notes, []), //elements/text
    //     body: {"entry_id": entryID, "content": note.toServerLabOperator()});
    // } else {
    //   var requestUrl = sprintf(LabOperatorApi.noteImage, [entryID.toString(), note.audioFile.substring(note.audioFile.lastIndexOf('/')+1)]);
    //   print(requestUrl);
    //   List<int> fileData = File(note.audioFile).readAsBytesSync();
    //   response = await networkService.postImg(requestUrl,
    //   body: Stream.fromIterable(fileData.map((e) => [e])),
    //   //query: {"entry_id": entryID.toString()}, //create a Stream<List<int>>
    //   headers:{
    //     "contentType" : 'image/jpeg', // set content-length
    //   });
    // }
    // print("Status code for note creation: ${response.statusCode}");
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
    if (args == null) throw "No Initialization Parameters";
    clientId = args['clientId']!;
    clientSecret = args['clientSecret']!;
    if (args['token'] != null) {
      token = args['token'];
    } else {
      username = args['user']!; //Throwing null check contingency
      password = args['password']!;

    }
  }

  @override
  void reportEvent(String eventName, Map<String, dynamic> params) {
    params.addAll({'api': 'LabOperator'});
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
}
