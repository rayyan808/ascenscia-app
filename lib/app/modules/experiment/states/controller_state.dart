import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/models/protocol_model.dart';
import 'package:ascenscia/app/data/models/sample_model.dart';
import 'package:ascenscia/app/data/models/table_model.dart';

class ExperimentControllerState {
  /*=============== STATE VARIABLES ===========*/
  bool wasStepNote = false;
  bool speechActive = false;
  bool didModifyExperiment = false;
  bool spinnerState = false;
  bool notesAreTranscribed = true;
  bool stopButton = false;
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
  List<TableModel> tables = [];
  late ProtocolModel protocolModel;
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

  Map<String, dynamic> toJson() {
    return {
      'selectedIndex': selectedIndex,
      'selectedStep': selectedStep,
      'isMultiView': isMultiView,
      'wasStepNote': wasStepNote,
      'speechActive': speechActive,
      'didModifyExperiment': didModifyExperiment,
      'spinnerState': spinnerState,
      'notesAreTranscribed': notesAreTranscribed,
      'stopButton': stopButton,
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
      'summarizingState': summarizingState.index,
      'selectingState': selectingState.index,
    };
  }

  static ExperimentControllerState fromJson(Map<String, dynamic> json) {
    return ExperimentControllerState()
      ..selectedIndex = json['selectedIndex']
      ..selectedStep = json['selectedStep']
      ..isMultiView = json['isMultiView']
      ..wasStepNote = json['wasStepNote']
      ..speechActive = json['speechActive']
      ..didModifyExperiment = json['didModifyExperiment']
      ..spinnerState = json['spinnerState']
      ..notesAreTranscribed = json['notesAreTranscribed']
      ..stopButton = json['stopButton']
      ..untranscribedNotesCount = json['untranscribedNotesCount']
      ..untranscribedNotesBadge = json['untranscribedNotesBadge']
      ..singleView = json['singleView']
      ..timerTime = json['timerTime']
      ..timerString = json['timerString']
      ..experimentName = json['experimentName']
      ..currentAPI = json['currentAPI']
      ..protocolIndex = json['protocolIndex']
      ..available = json['available']
      ..hasTables = json['hasTables']
      ..hasCustomSections = json['hasCustomSections']
      ..emptyProtocol = json['emptyProtocol']
      ..voiceModeActive = json['voiceModeActive']
      ..hasCalculatedValues = json['hasCalculatedValues']
      ..experimentUploaded = json['experimentUploaded']
      ..originalProtocolUrl = json['originalProtocolUrl']
      ..tables = (json['tables'] as List)
          .map((table) => TableModel.fromJson(table))
          .toList()
      ..protocolModel = ProtocolModel.fromJson(json['protocolModel'])
      ..samples = (json['samples'] as List)
          .map((sample) => SampleModel.fromJSON(sample))
          .toList()
      ..excelExpJournalID = List<String>.from(json['excelExpJournalID'])
      ..protocolNamesList = List<String>.from(json['protocolNamesList'])
      ..tablesNamesList = List<String>.from(json['tablesNamesList'])
      ..currentStepID = json['currentStepID']
      ..currentStepLabOperator = json['currentStepLabOperator']
      ..currentSubStep = json['currentSubStep']
      ..loadingState = LoadingState.values[json['loadingState']]
      ..sendToElnState = LoadingState.values[json['sendToElnState']]
      ..transcriptionState = LoadingState.values[json['transcriptionState']]
      ..summarizingState = LoadingState.values[json['summarizingState']]
      ..selectingState = SelectingState.values[json['selectingState']];
  }
}
