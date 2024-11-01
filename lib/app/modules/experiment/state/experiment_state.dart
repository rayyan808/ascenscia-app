import 'dart:convert';

import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/models/experiment_model.dart';
import 'package:ascenscia/app/data/models/protocol_model.dart';
import 'package:ascenscia/app/data/models/sample_model.dart';
import 'package:ascenscia/app/data/models/table_model.dart';
import 'package:flutter/widgets.dart';

class RestorableExperimentState
    extends RestorableValue<ExperimentControllerState> {
  ExperimentControllerState _experimentState;

  RestorableExperimentState(this._experimentState);

  @override
  ExperimentControllerState createDefaultValue() {
    return ExperimentControllerState();
  }

  @override
  ExperimentControllerState fromPrimitives(Object? data) {
    print("fromPrimitives called");
    if (data != null) {
      final Map<String, dynamic> result = {};
      print(jsonEncode(data));
      if (data is Map<Object?, Object?>) {
        data.forEach((key, value) {
          print("$key $value");
          if (key is String) {
            result[key] = value;
          }
        });
      }
      return ExperimentControllerState.fromJson(jsonDecode(jsonEncode(data)));
    } else {
      print("DATA WAS NULL");
      return ExperimentControllerState.fromJson({});
    }
  }

  @override
  Object? toPrimitives() {
    var obj = _experimentState.toJson();
    print("toPrimitives called");
    print(jsonEncode(obj));
    return _experimentState.toJson();
  }

  @override
  void didUpdateValue(oldValue) {
    // TODO: implement didUpdateValue
  }
}

class ExperimentControllerState {
  /*=============== STATE VARIABLES ===========*/
  bool wasStepNote = false;
  bool screenLocked = false;
  bool didModifyExperiment = false;
  bool notesAreTranscribed = true;
  int untranscribedNotesCount = 0;
  String lastIntent = "";
  String intentFilter = "";
  int selectedIndex = 0;
  int selectedStep = -1;
  bool isMultiView = true;
  int untranscribedNotesBadge = 0;
  bool singleView = false;
  int timerTime = 0;
  String timerString = "";
  String experimentName = "";
  String currentAPI = "";
  int protocolIndex = 0;
  bool available = false;
  bool hasTables = false;
  bool hasCustomSections = false;
  bool emptyProtocol = false;
  bool voiceModeActive = false;
  bool hasCalculatedValues = false;
  bool experimentUploaded = false;
  String originalProtocolUrl = "";
  ExperimentModel experimentModel = new ExperimentModel(
      studyID: "empty", projectID: "empty", experimentID: 0, name: "empty");
  List<TableModel> tables = [];
  ProtocolModel protocolModel = new ProtocolModel(descriptions: []);
  List<SampleModel> samples = [];
  List<String> excelExpJournalID = [];
  List<String> protocolNamesList = [];
  List<String> tablesNamesList = [];
  String currentStepID = "";
  String currentStepLabOperator = "";
  int currentSubStep = 0;
  int timerTimeTwo = 0;
  int timerTimeThree = 0;
  String timerStringTwo = "";
  String timerStringThree = "";

  bool timerOneExpanded = false;
  bool timerTwoExpanded = false;
  bool timerThreeExpanded = false;

  LoadingState loadingState = LoadingState.waiting;
  LoadingState sendToElnState = LoadingState.done;
  LoadingState transcriptionState = LoadingState.waiting;
  LoadingState summarizingState = LoadingState.done;
  SelectingState selectingState = SelectingState.single;
  LoadingState protocolizingState = LoadingState.waiting;
  bool spinnerState = false;
  bool stopButton = false;
  bool speechActive = false;

  Map<String, dynamic> toJson() {
    return {
      'selectedIndex': selectedIndex,
      'screenLocked': screenLocked,
      'selectedStep': selectedStep,
      'isMultiView': isMultiView,
      'wasStepNote': wasStepNote,
      'didModifyExperiment': didModifyExperiment,
      'spinnerState': spinnerState,
      'stopButton': stopButton,
      'speechActive': speechActive,
      'notesAreTranscribed': notesAreTranscribed,
      'untranscribedNotesCount': untranscribedNotesCount,
      'untranscribedNotesBadge': untranscribedNotesBadge,
      'singleView': singleView,
      'timerTime': timerTime,
      'timerString': timerString,
      'experimentName': experimentName,
      'currentAPI': currentAPI,
      'protocolIndex': protocolIndex,
      'available': available,
      'hasTables': hasTables,
      'hasCustomSections': hasCustomSections,
      'emptyProtocol': emptyProtocol,
      'voiceModeActive': voiceModeActive,
      'hasCalculatedValues': hasCalculatedValues,
      'experimentUploaded': experimentUploaded,
      'originalProtocolUrl': originalProtocolUrl,
      'tables': tables.map((table) => table.toJson()).toList(),
      'experimentModel': experimentModel.toJson(),
      'protocolModel': protocolModel.toJson(),
      'samples': samples.map((sample) => sample.toJson()).toList(),
      'excelExpJournalID': excelExpJournalID,
      'protocolNamesList': protocolNamesList,
      'tablesNamesList': tablesNamesList,
      'currentStepID': currentStepID,
      'currentStepLabOperator': currentStepLabOperator,
      'currentSubStep': currentSubStep,
      'loadingState': loadingState.index,
      'sendToElnState': sendToElnState.index,
      'transcriptionState': transcriptionState.index,
      'summarizingState': summarizingState?.index ?? LoadingState.done,
      'selectingState': selectingState.index,
    };
  }

  static ExperimentControllerState fromJson(Map<String, dynamic> json) {
    return ExperimentControllerState()
      ..selectedIndex = json['selectedIndex'] ?? 0
      ..selectedStep = json['selectedStep'] ?? -1
      ..isMultiView = json['isMultiView'] ?? true
      ..wasStepNote = json['wasStepNote'] ?? false
      ..didModifyExperiment = json['didModifyExperiment'] ?? false
      ..notesAreTranscribed = json['notesAreTranscribed'] ?? true
      ..untranscribedNotesCount = json['untranscribedNotesCount'] ?? 0
      ..untranscribedNotesBadge = json['untranscribedNotesBadge'] ?? 0
      ..singleView = json['singleView'] ?? false
      ..timerTime = json['timerTime'] ?? 0
      ..timerString = json['timerString'] ?? ""
      ..experimentName = json['experimentName'] ?? ""
      ..currentAPI = json['currentAPI'] ?? ""
      ..protocolIndex = json['protocolIndex'] ?? 0
      ..available = json['available'] ?? false
      ..hasTables = json['hasTables'] ?? false
      ..hasCustomSections = json['hasCustomSections'] ?? false
      ..emptyProtocol = json['emptyProtocol'] ?? false
      ..voiceModeActive = json['voiceModeActive'] ?? false
      ..hasCalculatedValues = json['hasCalculatedValues'] ?? false
      ..experimentUploaded = json['experimentUploaded'] ?? false
      ..originalProtocolUrl = json['originalProtocolUrl'] ?? ""
      ..tables = (json['tables'] as List? ?? [])
          .map((table) => TableModel.fromJson(table))
          .toList()
      ..samples = (json['samples'] as List? ?? [])
          .map((sample) => SampleModel.fromJSON(sample))
          .toList()
      ..excelExpJournalID = List<String>.from(json['excelExpJournalID'] ?? [])
      ..protocolNamesList = List<String>.from(json['protocolNamesList'] ?? [])
      ..tablesNamesList = List<String>.from(json['tablesNamesList'] ?? [])
      ..currentStepID = json['currentStepID'] ?? ""
      ..currentStepLabOperator = json['currentStepLabOperator'] ?? ""
      ..currentSubStep = json['currentSubStep'] ?? 0
      ..loadingState = LoadingState.values[json['loadingState'] ?? 0]
      ..sendToElnState = LoadingState.values[json['sendToElnState'] ?? 0]
      ..transcriptionState =
          LoadingState.values[json['transcriptionState'] ?? 0]
      ..summarizingState = LoadingState.values[json['summarizingState'] ?? 0]
      ..selectingState = SelectingState.values[json['selectingState'] ?? 0]
      ..stopButton = json['stopButton'] ?? false
      ..speechActive = json['speechActive'] ?? false
      ..spinnerState = json['spinnerState'] ?? false
      ..screenLocked = json['screenLocked'] ?? false;
  }
}
