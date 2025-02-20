import 'dart:async';
import 'dart:io';

import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/app_errors.dart';
import 'package:ascenscia/app/data/api/notebooks/labfolder/constants.dart';
import 'package:ascenscia/app/data/api/notebooks/notebook_interface.dart';
import 'package:ascenscia/app/data/models/experiment_collection.dart';
import 'package:ascenscia/app/data/models/note_model.dart';
import 'package:ascenscia/app/data/models/protocol_step_model.dart';
import 'package:ascenscia/app/data/models/table_model.dart';
import 'package:ascenscia/app/services/elementa_service.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notes_service.dart';
import 'package:ascenscia/app/services/timeline_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:sprintf/sprintf.dart';

import '../../../models/experiment_model.dart';
import '../../../models/protocol_model.dart';
import '../../../models/sample_model.dart';

class LabFolder implements NotebookInterface {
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
  @override
  late String rootURL;
  dynamic token;

  @override
  Future<bool> authenticate() async {
    try {
      var status = await networkService.get(
          sprintf(rootURL + LabFolderAPI.me, []),
          headers: {'Authorization': 'Bearer ' + token});
      return status.statusCode == 200;
    } catch (e) {
      reportEvent("authenticaton-failure", {"Error": e.toString()});
      return false;
    }
  }

  @override
  Future<ExperimentCollection> getExperiments([String? identifier]) async {
    var skip = currentPage * 20;
    dynamic listOfProjects = await networkService.get(
        sprintf(rootURL + LabFolderAPI.entries, [skip]),
        headers: {'Authorization': 'Bearer ' + token});
    if (listOfProjects.statusCode == 401) {
      return (await authenticate()
          ? getExperiments()
          : throw ELNSessionExpired());
    }
    List<dynamic> list = listOfProjects.data;
    if (experimentCollection == null) {
      //Obtain a list of experiments and form an Experiment collection

      experimentCollection = ExperimentCollection.fromLabFolderJson(list);
    } else {
      experimentCollection!
          .addPage(ExperimentCollection.fromLabFolderJson(list).data);
    }
    return experimentCollection!;
  }

  @override
  Future<ExperimentCollection> searchExperiments([String? identifier]) async {
    dynamic listOfProjects = await networkService.get(
        sprintf(rootURL + LabFolderAPI.entriesSearch, [identifier]),
        headers: {'Authorization': 'Bearer ' + token});
    if (listOfProjects.statusCode == 401) {
      return (await authenticate()
          ? getExperiments()
          : throw ELNSessionExpired());
    }
    List<dynamic> list = listOfProjects.data;
    //Obtain a list of experiments and form an Experiment collection
    experimentCollection = ExperimentCollection.fromLabFolderJson(list);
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

  @override
  Future<List<ProtocolModel>> getProtocols(
      ExperimentModel experimentModel) async {
    // Empty current list
    experimentModel.protocols = [];

    List<ProtocolModel> protocolList = [];
    //Query all entries with studyID and add all protocols inside the project
    print("Getting protocols inside project ${experimentModel.projectID}");
    dynamic listOfEntries = await networkService.get(
        sprintf(rootURL + LabFolderAPI.entry, [experimentModel.projectID]),
        headers: {'Authorization': 'Bearer ' + token});

    ProtocolModel protocolModel = new ProtocolModel(descriptions: []);
    var entry = listOfEntries.data;

    // Every ENTRY is a protocol
    for (var i = 0; i < entry['elements'].length; i++) {
      var element = entry['elements'][i];
      if (element['type'] == "DATA") {
        protocolModel = new ProtocolModel(descriptions: []);
        protocolModel.expJournalID = entry['id'];
        protocolModel.containerID = element['id'];
        protocolModel.name = entry['title'];
        protocolModel = await fillProtocolInformation(protocolModel);
        protocolList.add(protocolModel);
      }
    }

    // If protocol isEmpty, add "NO PROTOCOL FOUND" protocol
    if (protocolList.isEmpty) {
      protocolModel = new ProtocolModel(descriptions: [
        new ProtocolStepModel(textContent: "NO PROTOCOL FOUND")
      ]);
      protocolList.add(protocolModel);
    }

    return protocolList;
  }

  Future<ProtocolModel> fillProtocolInformation(ProtocolModel protocol) async {
    print("${protocol.name} : ${protocol.containerID}");
    dynamic dataElement = await networkService.get(
        sprintf(rootURL + LabFolderAPI.protocol, ["${protocol.containerID}"]),
        headers: {'Authorization': 'Bearer ' + token});
    dataElement.data['data_elements'].forEach((dataE) => {
          protocol.name = dataE['title'], //{type, title}
          dataE['children'].forEach(
              (step) => protocol.descriptions.add(new ProtocolStepModel(
                  textContent: step['description'])) //{type, title, descript}
              ),
        });
    return protocol;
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
  Future<List<TableModel>> getTables(ExperimentModel experimentModel) async {
    // Empty current tables
    experimentModel.tables = [];
    List<TableModel> tableList = [];
    //Query all entries with project and add all protocols inside the project
    dynamic listOfEntries = await networkService.get(
        sprintf(rootURL + LabFolderAPI.entry, [experimentModel.projectID]),
        headers: {'Authorization': 'Bearer ' + token});
    var entry = listOfEntries.data;
    TableModel table;
    for (var i = 0; i < entry['elements'].length; i++) {
      var element = entry['elements'][i];

      if (element['type'] == "TABLE") {
        table = await fillTableInformation(element['id']);
        tableList.add(table);
      }
    }
    return tableList;
  }

  Future<TableModel> fillTableInformation(String id) async {
    dynamic tableInfo = await networkService.get(
        sprintf(rootURL + LabFolderAPI.table, [id]),
        headers: {'Authorization': 'Bearer ' + token});

    var rawTableMatrix = convertToListOfLists(
        tableInfo.data['content']['sheets']['Sheet1']['data']);

    var table = TableModel(
        matrix: rawTableMatrix,
        numberOfColumns: rawTableMatrix.first.length,
        numberOfRows: rawTableMatrix.length,
        name: tableInfo.data['title'],
        isReadOnly: false,
        serverState: TableModelServerState.unsent,
        elnReference: tableInfo.data['id']);

    return table;
  }

  List<List<dynamic>> convertToListOfLists(Map<String, dynamic> data) {
    final Map<String, dynamic> dataTable = data["dataTable"];
    int numColumns = dataTable["0"].length;
    List<List<dynamic>> dataList = [];
    dataTable.forEach((rowKey, rowValue) {
      List<dynamic> row = List.filled(numColumns, ""); // Create an empty row
      rowValue.forEach((colKey, colValue) {
        int colIndex = int.parse(colKey);
        row[colIndex] = colValue["value"].toString();
      });

      dataList.add(row);
    });
    return dataList;
  }

  @override
  Future<bool> sendTableToServer(
      ExperimentModel experimentModel, TableModel tableModel) async {
    try {
      Map<String, dynamic> content = transformTableContent(tableModel.matrix);

      Map<String, dynamic> body = {
        "entry_id": experimentModel.projectID,
        "title": tableModel.name,
        "content": content,
        "id": tableModel.elnReference,
      };

      var response = await networkService.put(
          sprintf(rootURL + LabFolderAPI.table, [tableModel.elnReference]),
          body: body,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer ' + token
          });

      if (response.statusCode == 200) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      throw ELNTableSendingFailed(e.toString());
    }
  }

  Map<String, dynamic> transformTableContent(List<List<dynamic>> tableMatrix) {
    Map<String, dynamic> dataTable = {};

    for (int i = 0; i < tableMatrix.length; i++) {
      Map<String, dynamic> row = {};
      for (int j = 0; j < tableMatrix[i].length; j++) {
        if (tableMatrix[i][j] != null) {
          row[j.toString()] = {"value": tableMatrix[i][j].toString()};
        }
      }
      dataTable[i.toString()] = row;
    }

    return {
      "sheets": {
        "Sheet1": {
          "name": "Sheet1",
          "isSelected": true,
          "activeCol": tableMatrix[0].length,
          "visible": 1,
          "theme": "Office",
          "data": {
            "dataTable": dataTable,
            "defaultDataNode": {
              "style": {"themeFont": "Body"}
            }
          }
        }
      }
    };
  }

  @override
  Future<List<String>> getCustomSections(ExperimentModel model) async {
    return await [];
  }

    Future<bool> syncProtocolsWithServer(ExperimentModel experimentModel) async {
    throw "UNIMPLEMENTED";
  }

  @override
  Future<bool> sendNotesToServer(ExperimentModel experimentModel) async {
    try {
      var response = await networkService.get(
          sprintf(rootURL + LabFolderAPI.entry, [experimentModel.projectID]),
          headers: {
            'Authorization': 'Bearer ' + token,
            'Content-type': 'application/json'
          });
      for (var note in notes) {
        if (note.serverState == NoteModelServerState.sent ||
            note.serverState == NoteModelServerState.editedSent) {
          debugPrint('note that was sent found!');
        } else {
          var entryID = response.data['id'];
          await createNote(note, entryID).then((value) {
            if (note.serverState == NoteModelServerState.editedNotSent) {
              note.serverState = NoteModelServerState.editedSent;
              controller.add(note);
            } else {
              note.serverState = NoteModelServerState.sent;
              controller.add(note);
            }
          }); /*.catchError((onError) {
          
          note.serverState = NoteModelServerState.failed;
          controller.add(note);
          throw new Exception("Error during note upload to ELN");
        });*/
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

  Future<bool> createNote(NoteModel note, entryID) async {
    //Utilize entryID to append a note
    print("Adding note to $entryID");
    var response;
    if (!note.isImage) {
      response = await networkService
          .post(sprintf(rootURL + LabFolderAPI.notes, []), //elements/text
              body: {"entry_id": entryID, "content": note.toServerLabFolder()},
              headers: {'Authorization': 'Bearer ' + token});
    } else {
      var requestUrl = sprintf(
          LabFolderAPI.noteImage, [entryID.toString(), note.imageCaption]);
      List<int> fileData = File(note.audioFile).readAsBytesSync();
      response = await networkService.postImg(rootURL + requestUrl,
          body: Stream.fromIterable(fileData.map((e) => [e])),
          //query: {"entry_id": entryID.toString()}, //create a Stream<List<int>>
          headers: {
            "Content-type": 'image/jpg',
            'Authorization': 'Bearer ' + token
          });
    }
    print("Status code for note creation: ${response.statusCode}");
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

  @override
  void refreshPageData() {
    return;
  }
}
