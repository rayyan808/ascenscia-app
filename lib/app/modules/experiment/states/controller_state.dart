import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/models/protocol_model.dart';
import 'package:ascenscia/app/data/models/sample_model.dart';
import 'package:ascenscia/app/data/models/table_model.dart';

class ExperimentControllerState {
  int selectedIndex = 0;
  int selectedStep = -1;
  bool isMultiView = true;
  bool wasStepNote = false;
  bool speechActive = false;
  bool didModifyExperiment = false;
  bool spinnerState = false;
  bool notesAreTranscribed = true;
  bool stopButton = false;
  int untranscribedNotesCount = 0;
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
  /*================= LOADING STATES =============*/
  LoadingState loadingState = LoadingState.waiting;
  LoadingState sendToElnState = LoadingState.done;
  LoadingState transcriptionState = LoadingState.waiting;
  LoadingState summarizingState = LoadingState.done;
  SelectingState selectingState = SelectingState.single;
  /*==============================================*/
}
