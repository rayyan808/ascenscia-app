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

  RestorableExperimentState(this._experimentState) {
    _experimentState.addListener(_onExperimentStateChanged);
  }
  void _onExperimentStateChanged() {
    print('Listener in RestorableExperimentState detected a change');
    notifyListeners();
    didUpdateValue(_experimentState); // This ensures didUpdateValue is called
  }

  void _attachListener() {
    _experimentState.addListener(_onExperimentStateChanged);
    print('Listener attached to ExperimentControllerState');
  }

  @override
  ExperimentControllerState createDefaultValue() {
    final s = ExperimentControllerState();
    _experimentState = s;
    _attachListener();
    return s;
  }

  @override
  ExperimentControllerState fromPrimitives(Object? data) {
    print("fromPrimitives called");

    if (data != null) {
      _experimentState =
          ExperimentControllerState.fromJson(jsonDecode(jsonEncode(data)));
      _attachListener();
      print("printing _experimentModel \n");
      print(_experimentState.toJson().toString());
      return _experimentState;
    } else {
      print("DATA WAS NULL");
      return createDefaultValue();
    }
  }

  @override
  Object? toPrimitives() {
    var obj = _experimentState.toJson();
    return _experimentState.toJson();
  }

  @override
  set value(ExperimentControllerState newValue) {
    if (_experimentState != newValue) {
      _experimentState.removeListener(_onExperimentStateChanged);
      _experimentState = newValue;
      _attachListener();
    }
    super.value = newValue;
  }

  @override
  void dispose() {
    _experimentState.removeListener(_onExperimentStateChanged);
    super.dispose();
  }

  @override
  void didUpdateValue(ExperimentControllerState? oldValue) {
    print("DID UPDATE VALUE");
  }
}

class ExperimentControllerState extends ChangeNotifier {
  /*=============== PRIVATE STATE VARIABLES ===========*/
  bool _wasStepNote = false;
  bool _screenLocked = false;
  bool _didModifyExperiment = false;
  bool _notesAreTranscribed = true;
  int _untranscribedNotesCount = 0;
  String _lastIntent = "";
  String _intentFilter = "";
  int _selectedIndex = 0;
  int _selectedStep = -1;
  bool _isMultiView = true;
  int _untranscribedNotesBadge = 0;
  bool _singleView = false;
  int _timerTime = 0;
  String _timerString = "";
  String _experimentName = "";
  String _currentAPI = "";
  int _protocolIndex = 0;
  bool _available = false;
  bool _hasTables = false;
  bool _hasCustomSections = false;
  bool _emptyProtocol = false;
  bool _voiceModeActive = false;
  bool _hasCalculatedValues = false;
  bool _experimentUploaded = false;
  String _originalProtocolUrl = "";
  ExperimentModel _experimentModel = new ExperimentModel(
      studyID: "studyID", projectID: "projectID", experimentID: 0, name: "");
  List<TableModel> _tables = [];
  ProtocolModel _protocolModel = new ProtocolModel(descriptions: []);
  List<SampleModel> _samples = [];
  List<String> _excelExpJournalID = [];
  List<String> _protocolNamesList = [];
  List<String> _tablesNamesList = [];
  String _currentStepID = "";
  String _currentStepLabOperator = "";
  int _currentSubStep = 0;
  int _timerTimeTwo = 0;
  int _timerTimeThree = 0;
  String _timerStringTwo = "";
  String _timerStringThree = "";

  bool _timerOneExpanded = false;
  bool _timerTwoExpanded = false;
  bool _timerThreeExpanded = false;

  LoadingState _loadingState = LoadingState.waiting;
  LoadingState _sendToElnState = LoadingState.done;
  LoadingState _transcriptionState = LoadingState.waiting;
  LoadingState _summarizingState = LoadingState.done;
  SelectingState _selectingState = SelectingState.single;
  LoadingState _protocolizingState = LoadingState.waiting;
  bool _spinnerState = false;
  bool _stopButton = false;
  bool _speechActive = false;

  /*=============== GETTERS AND SETTERS ===========*/
  bool get wasStepNote => _wasStepNote;
  set wasStepNote(bool value) {
    _wasStepNote = value;
    notifyListeners();
  }

  bool get screenLocked => _screenLocked;
  set screenLocked(bool value) {
    _screenLocked = value;
    notifyListeners();
  }

  bool get didModifyExperiment => _didModifyExperiment;
  set didModifyExperiment(bool value) {
    _didModifyExperiment = value;
    notifyListeners();
  }

  bool get notesAreTranscribed => _notesAreTranscribed;
  set notesAreTranscribed(bool value) {
    _notesAreTranscribed = value;
    notifyListeners();
  }

  int get untranscribedNotesCount => _untranscribedNotesCount;
  set untranscribedNotesCount(int value) {
    _untranscribedNotesCount = value;
    notifyListeners();
  }

  String get lastIntent => _lastIntent;
  set lastIntent(String value) {
    _lastIntent = value;
    notifyListeners();
  }

  String get intentFilter => _intentFilter;
  set intentFilter(String value) {
    _intentFilter = value;
    notifyListeners();
  }

  int get selectedIndex => _selectedIndex;
  set selectedIndex(int value) {
    _selectedIndex = value;
    notifyListeners();
  }

  int get selectedStep => _selectedStep;
  set selectedStep(int value) {
    _selectedStep = value;
    notifyListeners();
  }

  bool get isMultiView => _isMultiView;
  set isMultiView(bool value) {
    _isMultiView = value;
    notifyListeners();
  }

  int get untranscribedNotesBadge => _untranscribedNotesBadge;
  set untranscribedNotesBadge(int value) {
    _untranscribedNotesBadge = value;
    notifyListeners();
  }

  bool get singleView => _singleView;
  set singleView(bool value) {
    _singleView = value;
    notifyListeners();
  }

  int get timerTime => _timerTime;
  set timerTime(int value) {
    _timerTime = value;
    notifyListeners();
  }

  String get timerString => _timerString;
  set timerString(String value) {
    _timerString = value;
    notifyListeners();
  }

  String get experimentName => _experimentName;
  set experimentName(String value) {
    _experimentName = value;
    notifyListeners();
  }

  String get currentAPI => _currentAPI;
  set currentAPI(String value) {
    _currentAPI = value;
    notifyListeners();
  }

  int get protocolIndex => _protocolIndex;
  set protocolIndex(int value) {
    _protocolIndex = value;
    notifyListeners();
  }

  bool get available => _available;
  set available(bool value) {
    _available = value;
    notifyListeners();
  }

  bool get hasTables => _hasTables;
  set hasTables(bool value) {
    _hasTables = value;
    notifyListeners();
  }

  bool get hasCustomSections => _hasCustomSections;
  set hasCustomSections(bool value) {
    _hasCustomSections = value;
    notifyListeners();
  }

  bool get emptyProtocol => _emptyProtocol;
  set emptyProtocol(bool value) {
    _emptyProtocol = value;
    notifyListeners();
  }

  bool get voiceModeActive => _voiceModeActive;
  set voiceModeActive(bool value) {
    _voiceModeActive = value;
    notifyListeners();
  }

  bool get hasCalculatedValues => _hasCalculatedValues;
  set hasCalculatedValues(bool value) {
    _hasCalculatedValues = value;
    notifyListeners();
  }

  bool get experimentUploaded => _experimentUploaded;
  set experimentUploaded(bool value) {
    _experimentUploaded = value;
    notifyListeners();
  }

  String get originalProtocolUrl => _originalProtocolUrl;
  set originalProtocolUrl(String value) {
    _originalProtocolUrl = value;
    notifyListeners();
  }

  ExperimentModel get experimentModel => _experimentModel;
  set experimentModel(ExperimentModel value) {
    _experimentModel = value;

    print('experimentModel has been updated in ExperimentControllerState');
    notifyListeners();
  }

  List<TableModel> get tables => _tables;
  set tables(List<TableModel> value) {
    _tables = value;
    notifyListeners();
  }

  ProtocolModel get protocolModel => _protocolModel;
  set protocolModel(ProtocolModel value) {
    _protocolModel = value;
    notifyListeners();
  }

  List<SampleModel> get samples => _samples;
  set samples(List<SampleModel> value) {
    _samples = value;
    notifyListeners();
  }

  List<String> get excelExpJournalID => _excelExpJournalID;
  set excelExpJournalID(List<String> value) {
    _excelExpJournalID = value;
    notifyListeners();
  }

  List<String> get protocolNamesList => _protocolNamesList;
  set protocolNamesList(List<String> value) {
    _protocolNamesList = value;
    notifyListeners();
  }

  List<String> get tablesNamesList => _tablesNamesList;
  set tablesNamesList(List<String> value) {
    _tablesNamesList = value;
    notifyListeners();
  }

  String get currentStepID => _currentStepID;
  set currentStepID(String value) {
    _currentStepID = value;
    notifyListeners();
  }

  String get currentStepLabOperator => _currentStepLabOperator;
  set currentStepLabOperator(String value) {
    _currentStepLabOperator = value;
    notifyListeners();
  }

  int get currentSubStep => _currentSubStep;
  set currentSubStep(int value) {
    _currentSubStep = value;
    notifyListeners();
  }

  int get timerTimeTwo => _timerTimeTwo;
  set timerTimeTwo(int value) {
    _timerTimeTwo = value;
    notifyListeners();
  }

  int get timerTimeThree => _timerTimeThree;
  set timerTimeThree(int value) {
    _timerTimeThree = value;
    notifyListeners();
  }

  String get timerStringTwo => _timerStringTwo;
  set timerStringTwo(String value) {
    _timerStringTwo = value;
    notifyListeners();
  }

  String get timerStringThree => _timerStringThree;
  set timerStringThree(String value) {
    _timerStringThree = value;
    notifyListeners();
  }

  bool get timerOneExpanded => _timerOneExpanded;
  set timerOneExpanded(bool value) {
    _timerOneExpanded = value;
    notifyListeners();
  }

  bool get timerTwoExpanded => _timerTwoExpanded;
  set timerTwoExpanded(bool value) {
    _timerTwoExpanded = value;
    notifyListeners();
  }

  bool get timerThreeExpanded => _timerThreeExpanded;
  set timerThreeExpanded(bool value) {
    _timerThreeExpanded = value;
    notifyListeners();
  }

  LoadingState get loadingState => _loadingState;
  set loadingState(LoadingState value) {
    _loadingState = value;
    notifyListeners();
  }

  LoadingState get sendToElnState => _sendToElnState;
  set sendToElnState(LoadingState value) {
    _sendToElnState = value;
    notifyListeners();
  }

  LoadingState get transcriptionState => _transcriptionState;
  set transcriptionState(LoadingState value) {
    _transcriptionState = value;
    notifyListeners();
  }

  LoadingState get summarizingState => _summarizingState;
  set summarizingState(LoadingState value) {
    _summarizingState = value;
    notifyListeners();
  }

  SelectingState get selectingState => _selectingState;
  set selectingState(SelectingState value) {
    _selectingState = value;
    notifyListeners();
  }

  LoadingState get protocolizingState => _protocolizingState;
  set protocolizingState(LoadingState value) {
    _protocolizingState = value;
    notifyListeners();
  }

  bool get spinnerState => _spinnerState;
  set spinnerState(bool value) {
    _spinnerState = value;
    notifyListeners();
  }

  bool get stopButton => _stopButton;
  set stopButton(bool value) {
    _stopButton = value;
    notifyListeners();
  }

  bool get speechActive => _speechActive;
  set speechActive(bool value) {
    _speechActive = value;
    notifyListeners();
  }

  Map<String, dynamic> toJson() {
    return {
      'wasStepNote': wasStepNote,
      'screenLocked': screenLocked,
      'didModifyExperiment': didModifyExperiment,
      'notesAreTranscribed': notesAreTranscribed,
      'untranscribedNotesCount': untranscribedNotesCount,
      'lastIntent': lastIntent,
      'intentFilter': intentFilter,
      'selectedIndex': selectedIndex,
      'selectedStep': selectedStep,
      'isMultiView': isMultiView,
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
      'experimentModel': experimentModel.toJson(),
      'tables': tables.map((table) => table.toJson()).toList(),
      'protocolModel': protocolModel.toJson(),
      'samples': samples.map((sample) => sample.toJson()).toList(),
      'excelExpJournalID': excelExpJournalID,
      'protocolNamesList': protocolNamesList,
      'tablesNamesList': tablesNamesList,
      'currentStepID': currentStepID,
      'currentStepLabOperator': currentStepLabOperator,
      'currentSubStep': currentSubStep,
      'timerTimeTwo': timerTimeTwo,
      'timerTimeThree': timerTimeThree,
      'timerStringTwo': timerStringTwo,
      'timerStringThree': timerStringThree,
      'timerOneExpanded': timerOneExpanded,
      'timerTwoExpanded': timerTwoExpanded,
      'timerThreeExpanded': timerThreeExpanded,
      'loadingState': loadingState.index,
      'sendToElnState': sendToElnState.index,
      'transcriptionState': transcriptionState.index,
      'summarizingState': summarizingState.index,
      'selectingState': selectingState.index,
      'protocolizingState': protocolizingState.index,
      'spinnerState': spinnerState,
      'stopButton': stopButton,
      'speechActive': speechActive,
    };
  }

  static ExperimentControllerState fromJson(Map<String, dynamic> json) {
    print("fromJSON called with $json");
    return ExperimentControllerState()
      ..wasStepNote = json['wasStepNote']!
      ..screenLocked = json['screenLocked']!
      ..didModifyExperiment = json['didModifyExperiment']!
      ..notesAreTranscribed = json['notesAreTranscribed']!
      ..untranscribedNotesCount = json['untranscribedNotesCount']!
      ..lastIntent = json['lastIntent']!
      ..intentFilter = json['intentFilter']!
      ..selectedIndex = json['selectedIndex']!
      ..selectedStep = json['selectedStep']!
      ..isMultiView = json['isMultiView']!
      ..experimentModel = ExperimentModel.fromJson(json['experimentModel']!)
      .._protocolModel = ProtocolModel.fromJson(json['protocolModel']!)
      ..untranscribedNotesBadge = json['untranscribedNotesBadge']!
      ..singleView = json['singleView']!
      ..timerTime = json['timerTime']!
      ..timerString = json['timerString']!
      ..experimentName = json['experimentName']!
      ..currentAPI = json['currentAPI']!
      ..protocolIndex = json['protocolIndex']!
      ..available = json['available']!
      ..hasTables = json['hasTables']!
      ..hasCustomSections = json['hasCustomSections']!
      ..emptyProtocol = json['emptyProtocol']!
      ..voiceModeActive = json['voiceModeActive']!
      ..hasCalculatedValues = json['hasCalculatedValues']!
      ..experimentUploaded = json['experimentUploaded']!
      ..originalProtocolUrl = json['originalProtocolUrl']!
      ..tables = (json['tables'] as List<dynamic>)
          .map((e) => TableModel.fromJson(e as Map<String, dynamic>))
          .toList()
      ..samples = (json['samples'] as List<dynamic>)
          .map((e) => SampleModel.fromJSON(e as Map<String, dynamic>))
          .toList()
      ..excelExpJournalID = List<String>.from(json['excelExpJournalID']!)
      ..protocolNamesList = List<String>.from(json['protocolNamesList']!)
      ..tablesNamesList = List<String>.from(json['tablesNamesList']!)
      ..currentStepID = json['currentStepID']!
      ..currentStepLabOperator = json['currentStepLabOperator']!
      ..currentSubStep = json['currentSubStep']!
      ..timerTimeTwo = json['timerTimeTwo']!
      ..timerTimeThree = json['timerTimeThree']!
      ..timerStringTwo = json['timerStringTwo']!
      ..timerStringThree = json['timerStringThree']!
      ..timerOneExpanded = json['timerOneExpanded']!
      ..timerTwoExpanded = json['timerTwoExpanded']!
      ..timerThreeExpanded = json['timerThreeExpanded']!
      ..loadingState = LoadingState.values[json['loadingState']!]
      ..sendToElnState = LoadingState.values[json['sendToElnState']!]
      ..transcriptionState = LoadingState.values[json['transcriptionState']!]
      ..summarizingState = LoadingState.values[json['summarizingState']!]
      ..selectingState = SelectingState.values[json['selectingState']!]
      ..protocolizingState = LoadingState.values[json['protocolizingState']!]
      ..spinnerState = json['spinnerState']!
      ..stopButton = json['stopButton']!
      ..speechActive = json['speechActive']!;
  }
}
