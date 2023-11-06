import 'dart:io';

import 'package:ascenscia/app/data/api/notebooks/notebook_interface.dart';
import 'package:ascenscia/app/data/models/note_model.dart';
import 'package:ascenscia/app/services/elementa_service.dart';
import 'package:ascenscia/app/services/google_service.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/data/models/experiment_collection.dart';
import 'package:ascenscia/app/services/notes_service.dart';
import 'package:ascenscia/app/services/timeline_service.dart';
import 'package:excel/excel.dart';
import 'package:flutter/foundation.dart';

import '../../models/experiment_model.dart';
import '../../models/protocol_model.dart';
import '../../models/sample_model.dart';

class Drive implements NotebookInterface {
  /*=================== NOTEBOOK OVERRIDES =================*/
  @override
  late dynamic token;
  @override
  ExperimentCollection? experimentCollection;
  @override
  int currentPage = 0;
  @override
  String experimentQuery = "NA";
  @override
  late TimelineService timelineService;
  @override
  late NetworkService networkService;
  @override
  late ElementaService elementaService;
  late GoogleService googleService;
  late String rootUrl;
  @override
  late NotesService notesService;
  List<NoteModel> get notes => notesService.notes;
  @override
  Future<bool> authenticate() async {
    try {
      return googleService.signInWithGoogle();
    } catch (e) {
      reportEvent("authentication failure (google)", {});
      return false;
    }
  }

  @override
  Future<ExperimentCollection> getExperiments([String? identifier]) async {
    experimentCollection = ExperimentCollection.fromExperimentList(
        await googleService.getExperiments());
    return experimentCollection!;
  }

  // DOESNT WORK
  @override
  Future<ExperimentCollection> searchExperiments([String? identifier]) async {
    experimentCollection = ExperimentCollection.fromExperimentList(
        await googleService.getExperiments());
    return experimentCollection!;
  }

  @override
  Future<String> getOriginalProtocol(ExperimentModel model) async {
    return "";
  }

  @override
  Future<List<ProtocolModel>> getProtocols(ExperimentModel model) async {
    List<ProtocolModel> protocolList = [];
    List<String> steps = [];
    List<int> excelBytes;
    Future<File> file;
    try {
      file = googleService.getProtocols(model);
    } on SocketException catch (e) {
      throw e;
    } catch (e) {
      throw Exception("Generic error: $e");
    }
    try {
      Excel decoded = Excel.decodeBytes(
          (await file).readAsBytesSync()); //@TODO: Change to excel
      Sheet experimentSheet = decoded.sheets.entries.first.value;
      print(experimentSheet.toString());

      /// Iterating and changing values to desired type
      for (int i = 1; i < experimentSheet.maxRows; i++) {
        var currRow = experimentSheet.row(i);
        if (currRow[0] == null) {
          throw FormatException("Invalid value at row($i)");
        }
        steps.add(currRow[0]?.value);
      }
      if (steps.length == 0) throw "Could not find steps in this protocol";
    } on FormatException catch (f) {
      throw Exception("Your protocol was not in a valid syntax. <{$f}>");
    } catch (e) {
      throw Exception("Generic error: $e");
    }
    protocolList.add(new ProtocolModel(descriptions: steps));
    return protocolList;
  }

  @override
  Future<List<SampleModel>> getSamples(ExperimentModel model) async {
    List<SampleModel> materials = [];
    List<int> excelBytes;
    Future<File> file;
    try {
      file = googleService.getProtocols(model);
    } on SocketException catch (e) {
      throw e;
    } catch (e) {
      throw Exception("Generic error: $e");
    }
    try {
      Excel decoded = Excel.decodeBytes(
          (await file).readAsBytesSync()); //@TODO: Change to excel
      debugPrint("DECODED EXCEL FILE [${decoded.sheets.entries.first}]");
      Sheet experimentSheet = decoded.sheets.entries.first.value;
      debugPrint("Valid user columns: ${experimentSheet.maxCols}");
      debugPrint("Valid user rows: ${experimentSheet.maxRows}");
      print(experimentSheet.toString());

      /// Iterating and changing values to desired type
      for (int i = 1; i < experimentSheet.maxRows; i++) {
        var currRow = experimentSheet.row(i);
        if (currRow.isEmpty)
          throw Exception("Your spreadsheet contains empty row values.");
        currRow.forEach((element) {
          if (element == null) {
            throw FormatException("Invalid syntax");
          }
        });
        debugPrint(
            "Current Row: $currRow \n Current Cell: ${currRow[1]?.value}");
        if (currRow[0] == null) {
          throw FormatException("Invalid value at row($i)");
        }
        if (currRow[1]?.value != "-") {
          materials.add(new SampleModel(name: currRow[1]?.value));
        }
      }
    } on FormatException catch (f) {
      throw FormatException("Your protocol was not in a valid syntax.");
    } catch (e) {
      throw Exception("$e");
    }
    return materials;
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
    //@todo: Integrate send notes timeline for G-Drive
    return await googleService.saveNotes(
        notes, experimentModel.name, experimentModel.experimentID);
  }

  Future<bool> createNote(List<NoteModel> notes, String experimentName,
      dynamic experimentID) async {
    return await googleService.saveNotes(notes, experimentName, experimentID);
  }

  @override
  void initialize(TimelineService t, NetworkService x, ElementaService y,
      NotesService z, String root,
      [dynamic args]) {
    timelineService = t;
    networkService = x;
    rootUrl = root;
    notesService = z;
    googleService = args['GoogleService'];
  }

  @override
  void reportEvent(String eventName, Map<String, dynamic> params) {
    params.addAll({'api': 'Drive'});
    elementaService.createEvent(eventName, params);
  }

  @override
  Future<void> setQueryParameters(Map<dynamic, String> params) {
    throw ("UNIMPLEMENTED");
  }

  @override
  void resetPageData() {
    // TODO: implement resetPageData
  }
}
