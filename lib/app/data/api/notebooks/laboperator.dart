import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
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
  late String rootUrl;
  late String clientId;
  late String clientSecret;
  dynamic token;
  @override
  Future<bool> authenticate() async {
    try {
      Map<String, String> params = LabOperatorApi.authObject;
      params['client_id'] = clientId;
      params['client_secret'] = clientSecret;
      params['grant_type'] = "client_credentials";
      var response = await networkService.post(LabOperatorApi.login,
          body: jsonEncode(params));
      print(response.data);
      if (response.statusCode != 200) throw "Token Invalid";
      token = response.data['access_token']!;
      return true;
    } catch (e) {
      reportEvent("authenticaton-failure", {"Error": e.toString()});
      return false;
    }
  }

  @override
  Future<ExperimentCollection> getExperiments([String? identifier]) async {
    Response response =
        await networkService.get(sprintf(LabOperatorApi.workflows, []));
    if (response.statusCode == 401) {
      return await authenticate()
          ? getExperiments()
          : throw "Session Expired and Re-Authentication failed";
    }
    List<dynamic> listOfProjects = response.data['data'];
    //Obtain a list of experiments and form an Experiment collection
    experimentCollection = /*listOfProjects == null ? ExperimentCollection.fromExperimentList([]) :*/
        ExperimentCollection.fromLabOperatorJson(listOfProjects);
    return experimentCollection!;
  }

  @override
  Future<ExperimentCollection> searchExperiments([String? identifier]) async {
    Response response =
        await networkService.get(sprintf(LabOperatorApi.workflows, []));
    if (response.statusCode == 401) {
      return await authenticate()
          ? searchExperiments()
          : throw "Session Expired and Re-Authentication failed";
    }
    //print(response.data['data']);
    List<dynamic> listOfProjects = response.data['data'];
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
    Response rawResponse = await networkService.get(
        sprintf(LabOperatorApi.workflow, ["${experimentModel.projectID}"]));
    if (rawResponse.statusCode == 401) {
      return await authenticate()
          ? getProtocols(experimentModel)
          : throw "Session Expired and Re-Authentication failed";
    }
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
                        substeps = substeps + 1,
                        //print('$steps $substeps') (leaving for later debugging)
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
    return [];
  }

  @override
  Future<String> getOriginalProtocol(ExperimentModel model) async {
    return "";
  }

  @override
  Future<List<List>> getTables(ExperimentModel model) async {
    return [];
  }

  @override
  Future<List<String>> getCustomSections(ExperimentModel model) async {
    return [];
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
    if (args['clientId'] != null || args['clientSecret'] != null) {
      clientId = args['clientId'];
      clientSecret = args['clientSecret'];
    }
  }

  @override
  void reportEvent(String eventName, Map<String, dynamic> params) {
    params.addAll({'api': 'LabOperator'});
    elementaService.createEvent(eventName, params);
  }

  @override
  Future<void> setQueryParameters(Map<dynamic, String> params) async {
    // throw ("UNIMPLEMENTED");
    await Future.value("UNIMPLEMENTED");
  }

  @override
  void resetPageData() {
    currentPage = 0;
    experimentCollection?.data = [];
  }

/**
 * 
 */
  Future<Response<dynamic>> retryWrapper(
    Future<Response<dynamic>> genericRequest(
      dynamic url, {
      dynamic body,
      dynamic headers,
      dynamic query,
    }),
    dynamic url, {
    dynamic body,
    dynamic headers,
    dynamic query,
  }) async {
    print("Getting response first try");
    Response response =
        await genericRequest(url, body: body, headers: headers, query: query);
    print(response);
    if (response.statusCode == 401) {
      print("Trying to re-auth..");
      bool attemptedValidation = await authenticate();
      if (attemptedValidation) {
        print("Re-auth successful, retrying response");
        return genericRequest(url, body: body, headers: headers, query: query);
      }
    }
    return response;
  }
}
