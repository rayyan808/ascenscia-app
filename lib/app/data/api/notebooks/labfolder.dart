import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:elementa/app/app_api_url.dart';
import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/data/api/notebooks/notebook_interface.dart';
import 'package:elementa/app/data/models/note_model.dart';
import 'package:elementa/app/services/elementa_service.dart';
import 'package:elementa/app/services/network_service.dart';
import 'package:elementa/app/data/models/experiment_collection.dart';
import 'package:elementa/app/services/notes_service.dart';
import 'package:flutter/services.dart';
import 'package:sprintf/sprintf.dart';

import '../../models/experiment_model.dart';
import '../../models/protocol_model.dart';
import '../../models/sample_model.dart';

class LabFolder implements NotebookInterface {
  /*================= INTERFACE OVERRIDES ==========*/
  @override
  ExperimentCollection? experimentCollection;
  @override
  int currentPage = 0;
  @override
  late String experimentQuery;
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
  dynamic token;
  @override
  Future<bool> authenticate() async {
    if (token == null) {
      //Manual Login
      var params = {"user": username, "password": password};
      try {
        var response = await networkService.post(LabFolderApi.login,
            body: jsonEncode(params));
        if (response.data['token'] == null) {
          throw "";
        } else {
          token = response.data['token'];
          return true;
        }
      } catch (e) {
        reportEvent("authenticaton failure", params);
        return false;
      }
    } else {
      //Auto-Login attempt
      var status = await networkService.get(sprintf(LabFolderApi.me, []));
      return !(status.statusCode == 401);
    }
  }

  @override
  Future<ExperimentCollection> getExperiments([String? identifier]) async {
    var listOfProjects =
        await networkService.get(sprintf(LabFolderApi.experiments, []));
    var listOfEntries =
        await networkService.get(sprintf(LabFolderApi.protocols, [""]));
    print(listOfEntries.data);
    if (listOfProjects.data == null || listOfEntries.data == null) {
      reportEvent("empty experiments",
          {"projects (raw)": listOfProjects, "entries (raw)": listOfEntries});
      experimentCollection = ExperimentCollection.fromExperimentList([]);
    } else {
      experimentCollection = ExperimentCollection.fromLabFolderJson(
          listOfProjects.data, listOfEntries.data);
    }
    return experimentCollection!;
  }

  @override
  Future<void> getProtocols(ExperimentModel experimentModel) async {
    List<ProtocolModel> protocols = [];
    var experimentID = experimentModel.studyID;
    var entryTitle = experimentModel.labFolderMap[experimentID];
    //To obtain protocol data, refer to entryID stored inside the relevant experimentModel
    print(
        "[PROTOCOL API] Parsing experiment model $experimentID for $entryTitle");
    String id = "";
    //GET THE ENTRY USING TITLE
    var response = await networkService.get(sprintf(
        LabFolderApi.protocols, [entryTitle])); //Get a specific protocol
    // LOOK ELEMENTA ENTRY
    List<dynamic> listOfProtocol = response.data;
    Map<String, dynamic> protocolData = listOfProtocol[0];
    List<dynamic> elementList = protocolData['elements'];
    elementList.forEach((value) => {
          if (value['type'] == "TABLE") {id = value['id']}
        });
    var response2 = await networkService.get(sprintf(LabFolderApi.table, [id]));
    var dump =
        response2.data['content']['sheets']['Sheet1']['data']['dataTable'];
    Map<String, dynamic> dump2 = dump;
    var dataTable = dump2;
    Map<String, dynamic> x;
    Map<String, dynamic> y;
    List<String> steps = [];
    dataTable.forEach((key, value) => {
          //Each value is in turn a Mapping
          x = value,
          y = x.entries.first.value,
          steps.add(y.entries.first.value)
        });
    experimentModel.addProtocol(new ProtocolModel(descriptions: steps));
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
  Future<bool> sendNotesToServer(ExperimentModel experimentModel) async {
    try {
      for (var note in notes) {
          var entryID = experimentModel.studyID;
        await createNote(note, entryID).then((value) {
          note.serverState = NoteModelServerState.sent;
          controller.add(note);
        });/*.catchError((onError) {
          
          note.serverState = NoteModelServerState.failed;
          controller.add(note);
          throw new Exception("Error during note upload to ELN");
        });*/
      }
      return true;
    } on PlatformException catch (ex) {
      print(ex.message);
      return false;
    }
  }
  Future<bool> createNote(NoteModel note, entryID) async {
    //Utilize entryID to append a note
    print("Adding note to $entryID");
    var response;
    if(!note.isImage){
        response = await networkService.post( 
        sprintf(LabFolderApi.notes, []),
        body: {"entry_id": entryID, "content": note.toServerLabFolder()});
    } else {
      var requestUrl = sprintf(LabFolderApi.noteImage, [entryID.toString(), note.audioFile.substring(note.audioFile.lastIndexOf('/')+1)]);
      print(requestUrl);
      List<int> fileData = File(note.audioFile).readAsBytesSync();
      response = await networkService.postImg(requestUrl,
      body: Stream.fromIterable(fileData.map((e) => [e])),
      //query: {"entry_id": entryID.toString()}, //create a Stream<List<int>>
      headers:{
        "contentType" : 'image/jpeg', // set content-length
      });
    }
    print("Status code for note creation: ${response.statusCode}");
    return true;
  }
  @override
  void initialize(NetworkService x, ElementaService y, NotesService z, String root, [args]) {
    networkService = x;
    elementaService = y;
    notesService = z;
    rootUrl = root;
    if (args == null) throw "No Initialization Parameters";
    if (args['token'] != null) {
      token = args['token'];
    } else {
      username = args['user']!; //Throwing null check contingency
      password = args['password']!;
    }
  }

  @override
  void reportEvent(String eventName, Map<String, dynamic> params) {
    params.addAll({'api': 'LabFolder'});
    elementaService.createEvent(eventName, params);
  }

  @override
  Future<void> setQueryParameters(Map<dynamic, String> params) {
    throw ("UNIMPLEMENTED");
  }

  @override
  void resetPageData() {
    throw ("UNIMPLEMENTED");
  }
}
