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

class LabOperator implements NotebookInterface {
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
    try {
      if (token == null) {
        //Manual Login
        var params = {
          "username": username,
          "password": password,
          "scope": "read write",
          "grant_type": "client_credentials",
          "client_id": "8kdo4Th-KDZ_7H30RZv162y9S2HQ2s2MGWNEE2nVg0A",
          "client_secret": "tck32sVmOnby2no_gKf30g9U7vv9WEhZAQSywM8Hx5Q"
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
    dynamic listOfProjects =
        await networkService.get(sprintf(LabOperatorApi.projects, []));
    List<dynamic> list = listOfProjects.data;
    //Obtain a list of experiments and form an Experiment collection
    experimentCollection = /*listOfProjects == null ? ExperimentCollection.fromExperimentList([]) :*/ ExperimentCollection
        .fromLabFolderJson(list);
    return experimentCollection!;
  }

  /* 
    {"entry_id":"11983191","id":"e2f2de7ed599894b5b690ac03d67a78394983c1a","version_id":"9685006","creation_date":"2022-09-07T12:57:31.000+0000","version_date":"2022-09-07T13:00:34.000+0000","owner_id":"47546","element_type":"DATA",
      "data_elements":[
        {"type":"DATA_ELEMENT_GROUP","title":"Protocol",
          "children":[
            {"type":"DESCRIPTIVE_DATA_ELEMENT","title":"Step 1","description":"Ja"},
            {"type":"DESCRIPTIVE_DATA_ELEMENT","title":"Step 2","description":"Yes"},
            {"type":"DESCRIPTIVE_DATA_ELEMENT","title":"Step 3","description":"Si"}
          ]
        }
      ]
    }

    */
  Future<void> getProtocols(ExperimentModel experimentModel) async {
    //Query all entries with studyID and add all protocols inside the project
    print("Getting protocols inside project ${experimentModel.projectID}");
    dynamic listOfEntries = await networkService.get(
        sprintf(LabOperatorApi.protocols, ["${experimentModel.projectID}"]));
    ProtocolModel protocolModel;
    print(listOfEntries);
    listOfEntries.data.forEach((entry) => {
          //Every ENTRY is a protocol
          entry['elements'].forEach((element) => {
                //Strictly if it contains a DATA element
                if (element['type'] == "DATA")
                  {
                    protocolModel = new ProtocolModel(descriptions: []),
                    protocolModel.expJournalID = entry['id'],
                    protocolModel.containerID = element['id'],
                    protocolModel.name = entry['title'],
                    experimentModel.protocols.add(protocolModel)
                  }
              }),
        });
    experimentModel.protocols.forEach((protocol) async {
      print("${protocol.name} : ${protocol.containerID}");
      dynamic dataElement = await networkService
          .get(sprintf(LabOperatorApi.protocol, ["${protocol.containerID}"]));
      print(dataElement);
      dataElement.data['data_elements'].forEach((dataE) => {
            protocol.name = dataE['title'], //{type, title}
            dataE['children'].forEach((step) => {
                  protocol.descriptions
                      .add(step['description']) //{type, title, descript}
                })
          });
    });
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
      }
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
  void initialize(
      NetworkService x, ElementaService y, NotesService z, String root,
      [args]) {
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
    params.addAll({'api': 'LabOperator'});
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
