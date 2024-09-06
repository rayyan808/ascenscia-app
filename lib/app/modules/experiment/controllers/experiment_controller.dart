import 'dart:async';
import 'dart:convert';
import 'dart:io' as io;
import 'dart:math';

import 'package:ascenscia/app/app_config.dart';
import 'package:ascenscia/app/app_constants.dart';
import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/app_errors.dart';
import 'package:ascenscia/app/data/api/notebook_api.dart';
import 'package:ascenscia/app/data/api/notebooks/laboperator/constants.dart';
import 'package:ascenscia/app/data/models/experiment_model.dart';
import 'package:ascenscia/app/data/models/note_model.dart';
import 'package:ascenscia/app/data/models/protocol_model.dart';
import 'package:ascenscia/app/data/models/table_model.dart';
import 'package:ascenscia/app/data/models/timeline_event_model.dart';
import 'package:ascenscia/app/interfaces/managed_state.dart';
import 'package:ascenscia/app/modules/experiment/controllers/helpers/helper.dart';
import 'package:ascenscia/app/modules/experiment/states/controller_state.dart';
import 'package:ascenscia/app/modules/experiment/views/components/confirm_eln.dart';
import 'package:ascenscia/app/modules/experiment/views/components/confirm_go_back.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/services/activity_service.dart';
import 'package:ascenscia/app/services/elementa_service.dart';
import 'package:ascenscia/app/services/flutter_ui_api_service.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notes_service.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/platform_service.dart';
import 'package:ascenscia/app/services/protocol_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/services/timeline_service.dart';
import 'package:ascenscia/app/services/user_stats_service.dart';
import 'package:ascenscia/app/utilities/networking/LabOperatorInterceptor.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:sprintf/sprintf.dart';

class ExperimentController extends GetxController implements ManagedState {
  ActivityService voiceService = Get.find<ActivityService>();
  ExperimentControllerState state = ExperimentControllerState();
  ProtocolAPIService protocolAPIService = Get.find<ProtocolAPIService>();

  UserStatsService userStatsService = Get.find<UserStatsService>();
  PlatformService platformService = Get.find<PlatformService>();
  NotesService notesService = Get.find<NotesService>();
  NetworkService networkService = Get.find<NetworkService>();
  NotificationService notificationService = Get.find<NotificationService>();
  SettingsService settingsService = Get.find<SettingsService>();
  TimelineService timelineService = Get.find<TimelineService>();
  ElementaService elementaService = Get.find<ElementaService>();
  FlutterUIService flutterUIService = Get.find<FlutterUIService>();
  LabOperatorInterceptor labOperatorInterceptor = new LabOperatorInterceptor();

  NotebookAPI notebookAPI = Get.find<NotebookAPI>();
  late StreamSubscription<InternetStatus> listener;
  int selectedIndex = 0;
  int selectedStep = -1;
  int untranscribedNotesBadge = 0;
  bool singleView = false;
  int timerTime = 0;
  int timerTimeTwo = 0;
  int timerTimeThree = 0;
  String timerString = "";
  String timerStringTwo = "";
  String timerStringThree = "";
  String experimentName = "";
  String currentAPI = "";
  int protocolIndex = 0;
  bool isMultiView = true;
  bool available = false;
  bool hasTables = false;
  bool hasCustomSections = false;
  bool emptyProtocol = false;
  bool voiceModeActive = false;
  bool hasCalculatedValues = false;
  bool experimentUploaded = false;
  String originalProtocolUrl = "";
  List<TableModel> tables = [];
  List<String> excelExpJournalID = [];
  List<String> protocolNamesList = [];
  List<String> tablesNamesList = [];
  String currentStepID = "";
  String currentStepLabOperator = "";
  int currentSubStep = 0;
  late StreamSubscription<NoteModel> notesServiceStream;
  late String targetAudioFilePath;
  late NoteModel currentNote =
      new NoteModel(audioFile: "initial", description: "initial");
  late ExperimentModel experimentModel;
  final ItemScrollController itemScrollController = ItemScrollController();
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

  bool timerOneExpanded = false;
  bool timerTwoExpanded = false;
  bool timerThreeExpanded = false;

  /*==============================================*/

  /*===============================================*/
  var noteAudio;
  static const bufferChannel =
      const BasicMessageChannel('ascenscia.api/audio', const BinaryCodec());
  @override
  void onInit() async {
    state.loadingState = LoadingState.waiting;
    update();
    super.onInit();
    /*===============================================*/
  }

  void setupLanguageValues() {
    voiceService.invokeMethod(
        "setVoiceInputLanguage", settingsService.getVoiceInputLanguage());

    voiceService.invokeMethod(
        "setLanguageTTS", settingsService.getTTSLanguage());

    voiceService.invokeMethod(
        "setSSMLLanguage", settingsService.getSSMLLanguage());

    voiceService.invokeMethod(
        "setSSMLSpeaker", settingsService.getSSMLSpeaker());
    voiceService.invokeMethod("setTTSSpeaker", settingsService.getTTSSpeaker());
    settingsService.saveSettings();
  }

  @override
  void onReady() async {
    super.onReady();
  }

  Future<void> initialize(
      ExperimentModel experimentModel, bool? previousState) async {
    this.experimentModel = experimentModel;
    listenForInternet();
    listenForNotes();
    print("[Experiment Controller] Previous State Existed: $previousState");
    if (previousState != null && previousState) {
      loadState();
    }
    if (experimentModel.protocols.isEmpty) {
      state.loadingState = LoadingState.empty;
      update();
      print("RETURNING COS EMPTY");
      return;
    }
    print("WE GOT HERE");
    state.protocolModel = experimentModel.protocols[state.protocolIndex];
    state.loadingState = LoadingState.waiting;
    update();
    notesService.latchExperimentController(this);
    platformService.latchExperimentController(this);
    notesService.reset();
    // timelineService.reset()
    elementaService.incrementExperimentViews();
    state.currentAPI = settingsService.getAPI();
    if (io.Platform.isAndroid) {
      bool serviceStarted = await platformService.startService();
      if (!serviceStarted) {
        throw "Service failed to start.";
      }
      debugPrint("Platform service await complete.");
    }
    // Set the voice speed
    voiceService.invokeMethod("setVoiceSpeed", settingsService.getVoiceSpeed());
    notesService.latchExperimentController(this);
    notesService.reset();
    // timelineService.reset()
    elementaService.incrementExperimentViews();
    currentAPI = settingsService.getAPI();

    debugPrint("setAzureConfig");
    await voiceService.invokeMethod("setAzureConfig", packAzureConfig());

    debugPrint("setWakeword");
    await voiceService
        .invokeMethod("setWakeword", settingsService.getWakeword())
        .then((v) => {
              if (v == false)
                {
                  notificationService.notifyClient(
                      'Error loading wakeword, trigger with button only')
                }
            });
    state.experimentName = experimentModel.name;
    voiceService.latchExperimentController(this);
    protocolAPIService.latchExperimentController(this);
    flutterUIService.latchExperimentController(this);

    // IF THERE IS NO PROTOCOL SECTION
    if (state.protocolModel.descriptions[0] == "NO PROTOCOL FOUND") {
      state.emptyProtocol = true;
      protocolAPIService.invokeMethod("setNoProtocolMode", true);
    } else {
      state.emptyProtocol = false;
      protocolAPIService.invokeMethod("setNoProtocolMode", false);
    }

    await initVoiceAssistant(await loadProtocol(state.protocolIndex));
    notificationService.notifyClientSuccess("Voice mode turned on!");
    await getTables();

    if (settingsService.getAPI() == "ElabJournal") {
      await getOriginalUrl();
      await getCustomSections();
    }
    createProtocolNamesList();
    createTableNamesList();
    loadExperiment();
    // @TODO: Rayyan if you want to refactor this is where i places the code
    // When we open the experiment it should sync with the step active in laboperator, and then make a call to the backend to get the laboperator intents
    if (settingsService.getAPI() == "LabOperator") {
      updateStepLabOperator();
      settingsService.setLuisAppID(LuisAppIDs().labOperatorAppID);
    }
    state.loadingState = LoadingState.done;
    update();
    await platformService.saveManagedStates();
  }

  @override
  void onClose() {
    super.onClose();
    listener.cancel();
    notesServiceStream.cancel();
  }

  void listenForNotes() {
    notesServiceStream = notesService.controller.stream.listen((event) {
      update();
    });
  }

  void listenForInternet() {
    /*================== Internet Listener Stream =============================*/
    listener = InternetConnection()
        .onStatusChange
        .listen((InternetStatus status) async {
      switch (status) {
        case InternetStatus.connected:
          if (state.loadingState == LoadingState.noInternet) {
            initVoiceAssistant(await loadProtocol(state.protocolIndex));
            notificationService.notifyClientSuccess("Internet connected!");
            platformService.setIsInternetAvailable(true);
            if (state.selectedIndex == 0 || state.selectedIndex == 1) {
              notificationService.playLocalAudio('audio/internetrestored.wav');
            }
            state.loadingState = LoadingState.done;
            update();
          }
          break;
        case InternetStatus.disconnected:
          platformService.setIsInternetAvailable(false);
          state.loadingState = LoadingState.noInternet;
          notificationService
              .notifyClientError("Internet failed. Auto-saving progress!");
          saveExperiment();
          platformService.stopProtocolMode();
          update();
          if (state.selectedIndex == 0 || state.selectedIndex == 1) {
            notificationService.playLocalAudio('audio/nointernet.wav');
          }
          break;
      }
    });
  }

  createProtocolNamesList() {
    experimentModel.protocols.forEach((element) {
      state.protocolNamesList.add(element.name.toString());
    });
  }

  createTableNamesList() {
    experimentModel.tables.forEach((element) {
      state.tablesNamesList.add(element.name.toString());
    });
  }

  TableModel getTableModel(int index) {
    return experimentModel.tables[index];
  }

  openTable(TableModel tableModel, bool autoLoad) async {
    await platformService.stopProtocolMode();
    Get.toNamed(Routes.TABLE, arguments: [tableModel, autoLoad]);
  }

  getSamples() async {
    try {
      debugPrint("Loading samples from Notebook API");
      state.samples = await notebookAPI.getSamples(experimentModel);
    } on ELNInvalidPermissions catch (e) {
      notificationService.notifyClient("${e.action}:${e.message}");
    } on FormatException catch (e) {
      state.loadingState = LoadingState.error;
      ErrorConfig.errorMessage = e.message;
    } on Exception catch (e) {
      //state.loadingState = LoadingState.empty;
      ErrorConfig.errorMessage = e.toString();
      notificationService.notifyClient(e.toString());
    } catch (_) {
      state.loadingState = LoadingState.empty;
      ErrorConfig.errorMessage = e.toString();
      notificationService.notifyClient(e.toString());
    }
  }

  getTables() async {
    try {
      experimentModel.tables = await notebookAPI.getTables(experimentModel);
    } on ELNTableLoadingException catch (e) {
      state.loadingState = LoadingState.error;
      ErrorConfig.errorMessage = e.message;
    } on FormatException catch (e) {
      state.loadingState = LoadingState.error;
      ErrorConfig.errorMessage = e.message;
    } on Exception catch (e) {
      state.loadingState = LoadingState.empty;
      ErrorConfig.errorMessage = e.toString();
      notificationService.notifyClient(e.toString());
    } catch (e) {
      //state.loadingState = LoadingState.empty;
      ErrorConfig.errorMessage = e.toString();
      notificationService.notifyClient(e.toString());
    }
    if (experimentModel.tables.length > 0) {
      debugPrint("tables loaded!");
      state.hasTables = true;
    }
    update();
  }

  getCustomSections() async {
    try {
      state.excelExpJournalID = await notebookAPI.notebookInterface!
          .getCustomSections(experimentModel);
    } on FormatException catch (e) {
      state.loadingState = LoadingState.error;
      ErrorConfig.errorMessage = e.message;
    } on Exception catch (e) {
      state.loadingState = LoadingState.empty;
      ErrorConfig.errorMessage = e.toString();
      notificationService.notifyClient(e.toString());
    } catch (_) {
      //state.loadingState = LoadingState.empty;
      ErrorConfig.errorMessage = e.toString();
      notificationService.notifyClient(e.toString());
    }
    if (state.excelExpJournalID.length > 0) {
      debugPrint("custom excel loaded!");
      state.hasCustomSections = true;
      update();
    }
  }

  // @TODO: Rayyan if you want to refactor this is where i places the code
  // This is where we sync with laboperator, so we know which step is active to send the trigger to
  updateStepLabOperator() async {
    await Future.delayed(Duration(seconds: 3));
    dynamic rawResponse = await labOperatorInterceptor.get(
        sprintf(
            settingsService.currentSettings.rootURL + LabOperatorAPI.workflow,
            ["${experimentModel.projectID}"]),
        headers: {'Authorization': 'Bearer ' + settingsService.getToken()});
    // inside response(workflow steps -> data) --> loop over list, take all 'id's and find the highest, this is the last step
    var idList = [];
    rawResponse.data['data']['relationships']['workflow_steps']['data']
        .forEach((element) => idList.add(element['id']));
    idList.sort((b, a) => a.compareTo(b));
    state.currentStepID = idList[0];
    debugPrint('THE CURRENTSTEP ID');
    print(state.currentStepID);

    // USE THE WORKFLOW STEP ID TO GET THE CURRENT SUBSTEP
    dynamic response = await labOperatorInterceptor.get(
        sprintf(
            settingsService.currentSettings.rootURL +
                LabOperatorAPI.workflowStep,
            ["${state.currentStepID}"]),
        headers: {'Authorization': 'Bearer ' + settingsService.getToken()});
    currentSubStep = response.data['data']['attributes']['current_substep'];
    currentStepLabOperator =
        '${idList.length}.${response.data['data']['attributes']['current_substep'] + 1}';

    // FIND INDEX THAT MATCHES THE SUBSTEP ON LABOPERATOR, UPDATE UI AND ANDROID STATE
    var newStep = state.protocolModel.descriptions.indexWhere(
        (item) => item.textContent.contains(state.currentStepLabOperator));
    state.selectedStep = newStep;
    state.loadingState = LoadingState.done;
    update();
  }

  // @TODO: Rayyan if you want to refactor this is where i places the code
  // Here we send the trigger to laboperator to execute the command
  performLabOperatorCommand(String command) async {
    // SEND API REQUEST WITH THE COMMAND
    await labOperatorInterceptor.post(
        sprintf(
            settingsService.currentSettings.rootURL +
                LabOperatorAPI.workflowStepTrigger,
            [state.currentStepID]),
        headers: {
          'Authorization': 'Bearer ' + settingsService.getToken()
        },
        body: {
          "data": {
            "type": "manual",
            "substep": state.currentSubStep,
            "key": command
          }
        });
    // UPDATE STEP ON ELEMENTA SIDE
    updateStepLabOperator();
  }

  // USED FOR PAUSING AND STARTING WORKFLOW RUNS ON LABOPERATOR
  Future<bool> setWorkflowStatus(bool workflowState) async {
    try {
      workflowState
          ? state.loadingState = LoadingState.done
          : state.loadingState = LoadingState.paused;
      update();
      Map<String, Map<String, dynamic>> params = LabOperatorAPI.statusObject;
      params['data']!['attributes']['state'] =
          workflowState ? "active" : "paused";

      await labOperatorInterceptor.patch(
          sprintf(
              settingsService.currentSettings.rootURL +
                  LabOperatorAPI.workflowStatus,
              ["${experimentModel.projectID}"]),
          headers: {'Authorization': 'Bearer ' + settingsService.getToken()},
          body: jsonEncode(params));
    } catch (e) {
      print('error patching status $e');
      return false;
    }
    return true;
  }

  getOriginalUrl() async {
    try {
      state.originalProtocolUrl = await notebookAPI.notebookInterface!
          .getOriginalProtocol(experimentModel);
    } on FormatException catch (e) {
      state.loadingState = LoadingState.error;
      ErrorConfig.errorMessage = e.message;
    } on Exception catch (e) {
      //state.loadingState = LoadingState.empty;
      ErrorConfig.errorMessage = e.toString();
      notificationService.notifyClient(e.toString());
    } catch (_) {
      state.loadingState = LoadingState.empty;
      ErrorConfig.errorMessage = e.toString();
      notificationService.notifyClient(e.toString());
    }
    if (state.originalProtocolUrl != "") {
      state.hasCalculatedValues = true;
      update();
    }
  }

  /* Traverse through the ExperimentModel to obtain the correct Protocol, either the first (and only) element or at the index provided*/
  Future<ProtocolModel> loadProtocol([int? index]) async {
    state.protocolModel = experimentModel.protocols[state.protocolIndex];
    return state.protocolModel;
  }

  void saveableQueryExecuted(bool value) async {
    state.didModifyExperiment = true;
    await saveExperiment();
  }

  /* State Management Front-End Updater ANDROID ONLY
  Recieves the current state model from the back-end and updates the UI state accordingly. */
  void updateState(state) {
    var oldStep = state.selectedStep;
    var decode = jsonDecode(state);
    state.didModifyExperiment = decode['didModifyExperiment'];
    state.selectedStep = decode['state.selectedStep'];
    var newStep = state.selectedStep;
    if (oldStep != newStep) {
      userStatsService.incrementProtocolStepsTaken();
    }
    debugPrint("DECODING BACKEND TIMELINE EVENTS..");
    dynamic backendTimelineEvents = decode['timelineEvents'];
    timelineService.updateTimeline(backendTimelineEvents);

    if (state.selectedStep > 0) {
      scrollToStep();
    }
    update();
    List<dynamic> pendingNotes = decode['pendingNotes'];
    var len = pendingNotes.length;
    debugPrint("New untranscribed count: $len PENDINGNOTES: $pendingNotes");
    state.untranscribedNotesBadge += pendingNotes.length;
    for (var i = 0; i < len; i++) {
      var x = decode['pendingNotes'][i];
      NoteModel newNote = NoteModel.fromNativeJson(x);
      notesService.addNote(newNote);
      update();
    }
    update();
  }

  /*=============================================================================================================================================*/
  /*  Start up assisant */
  Future<void> initVoiceAssistant(ProtocolModel procs) async {
    print("initVoiceAssisant");
    print(state.selectedStep);
    try {
      await getSamples().then((_) => {
            {
              state.protocolModel = procs,
              state.selectedStep = state.selectedStep
            },
            update(),
            platformService
                .startProtocolMode("e76c5d71-abeb-4968-ac13-f92471a2a127"),
            state.voiceModeActive = true,
          });
    } on PlatformException catch (err) {
      print(err.message);
      notificationService.notifyClient(err.message!);
    }
    return;
  }

  void onLongPressProtocolStep(int step) async {
    if (settingsService.getAPI() != "LabOperator") {
      state.selectedStep = step;
      if (state.isMultiView == true) {
        scrollToStep();
        saveableQueryExecuted(true);
      }
      update();
    }
  }

  Future<void> willExitExperiment() async {
    state.loadingState = LoadingState.waiting;
    update();
    elementaService.addTimelineToActivity(timelineService.events);
    try {
      var response = await elementaService.uploadActivity();
      state.experimentUploaded = response.statusCode == 201 ? true : false;
    } catch (e) {
      print("Failed to Upload Activity. Saving locally..");
      //@TODO: Local Storage system
    }
    if (state.didModifyExperiment) {
      var result = await Get.dialog(
          ConfirmGoBack()); //Confirm Return value syntax of getm.dialog
      if (result == true) {
        //Save & Exit
        cancelAllTimers();
        await saveExperiment();
        platformService.stopProtocolMode();
        await releaseExperimentResources();
        Get.offAndToNamed(Routes.HOME);
      } else if (result == false) {
        //Exit
        cancelAllTimers();
        platformService.stopProtocolMode();
        await releaseExperimentResources();
        Get.offAndToNamed(Routes.HOME);
      } else {
        //Cancel
        state.loadingState = LoadingState.done;
        update();
      }
      //@TODO:
    } else {
      //Exit
      cancelAllTimers();
      platformService.stopProtocolMode();
      await releaseExperimentResources();
      Get.offAndToNamed(Routes.HOME);
    }
  }

  Future<void> releaseExperimentResources() async {
    timelineService.reset();
    experimentModel.protocols = [];
    await platformService.removePreviousState();
  }

  void onMicTap() {
    state.spinnerState = true;
    update();
    voiceService.invokeMethod("overrideWakeword", null);
    elementaService.createEvent('override_wakeword', {});
  }

  void onStopButtonTap() {
    state.stopButton = false;
    update();
    voiceService.invokeMethod("stopNote", null);
    elementaService.createEvent('stop_note_manually', {});
  }

  void onStopTTSTap() {
    voiceService.invokeMethod("stopTTS", null);
    state.speechActive = false;
    update();
  }

  /* Experiment View toggles the selected experiment
  * Index 0 => Experiment
  * Index 1 => Samples
  * Index 2 => Notes
  * Index 3 => Timeline */
  Future<void> changeTab(int index) async {
    if (state.selectedIndex == 2 && index != state.selectedIndex) {
      //Exiting notes
      AppConstants.audioChannel.invokeMethod("stopAudio");
    }
    state.selectedIndex = index;
    update();
    if (state.selectedIndex == 0) {
      await voiceAssistantSwitcher(true);
      //@TODO: Add callback/result.succcess callbacks for confirmation + Throw
    } else if (state.selectedIndex == 2) {
      state.isMultiView = true;
      update();

      notesService.untranscribedNotesAmount = state.untranscribedNotesBadge;
      state.untranscribedNotesBadge = 0;
      await voiceAssistantSwitcher(false);
      state.notesAreTranscribed =
          await notesService.checkIfNotesAreTranscribed();
      if (state.notesAreTranscribed == false) {
        state.transcriptionState = LoadingState.waiting;
        await notesService.transcribeAllNotes();
        state.notesAreTranscribed = true;
      } else {
        state.transcriptionState = LoadingState.done;
      }
      //@TODO: Add callback/result.succcess callbacks for confirmation + Throw
    } else if (state.selectedIndex == 1) {
      await voiceAssistantSwitcher(true);
      state.isMultiView = true;
      update();
      //willExitExperiment();
    } else if (state.selectedIndex == 3) {
      await voiceAssistantSwitcher(false);
      state.isMultiView = true;
      update();
      //willExitExperiment();
    }
  }

  Future<void> voiceAssistantSwitcher(bool turnOn) async {
    if (turnOn == true) {
      if (!state.voiceModeActive) {
        debugPrint("Starting Voice Assistant..");
        setupLanguageValues();
        state.loadingState = LoadingState.waiting;
        update();
        await platformService.startProtocolMode(settingsService.getLuisAppID());
        notificationService.notifyClientSuccess("Voice mode turned on!");
        state.voiceModeActive = true;
        state.loadingState = LoadingState.done;
        update();
      }
    } else {
      if (state.voiceModeActive) {
        debugPrint("Stopping Voice Assisant..");
        state.loadingState = LoadingState.waiting;
        update();
        var result = await platformService.stopProtocolMode();
        if (!result) {
          notificationService.notifyClientError("Failed to stop voice system");
          print("[unhandled] Stop Protocol Mode returned FALSE");
        } else {
          notificationService.notifyClientError(
              "Voice mode turned off! Return to the protocol or samples tab to use your voice again.");
        }
        state.voiceModeActive = false;
        state.loadingState = LoadingState.done;
        update();
      }
    }
  }

  void cancelTimer(int index) {
    protocolAPIService
        .invokeMethod("cancelTimer", {"index": index, "silentKill": false});
    switch (index) {
      case 1:
        timerOneExpanded = false;
        break;
      case 2:
        timerTwoExpanded = false;
        break;
      case 3:
        timerThreeExpanded = false;
        break;
      default:
    }
    update();
  }

  void cancelAllTimers() {
    debugPrint("CANCELLING ALL TIMERS..");
    if (timerTime != 0) {
      timerOneExpanded = false;
      protocolAPIService
          .invokeMethod("cancelTimer", {"index": 1, "silentKill": true});
    }
    if (timerTimeTwo != 0) {
      timerOneExpanded = false;
      protocolAPIService
          .invokeMethod("cancelTimer", {"index": 2, "silentKill": true});
    }
    if (timerTimeThree != 0) {
      timerOneExpanded = false;
      protocolAPIService
          .invokeMethod("cancelTimer", {"index": 3, "silentKill": true});
    }
  }

  void setTimerExpansion(int index) {
    switch (index) {
      case 1:
        timerOneExpanded = !timerOneExpanded;
        timerTwoExpanded = false;
        timerThreeExpanded = false;
        update();
        break;
      case 2:
        timerOneExpanded = false;
        timerTwoExpanded = !timerTwoExpanded;
        timerThreeExpanded = false;
        update();
        break;
      case 3:
        timerOneExpanded = false;
        timerTwoExpanded = false;
        timerThreeExpanded = !timerThreeExpanded;
        update();
        break;
      default:
    }
  }

  Future<void> saveExperiment() async {
    var experimentReference = await settingsService.getAPI() == "Google"
        ? experimentModel.studyID
        : experimentModel.experimentID;
    GetStorage box = GetStorage();
    var notesJson = notesService.notes.map((e) {
      return e.toJson();
    }).toList();
    var timelineJson = timelineService.events.map((e) {
      return e.toJson();
    }).toList();
    await box.write("${AppConstants.expirementStorage}-$experimentReference", {
      "protocolStep": state.selectedStep,
      "notes": notesJson,
      "timeline": timelineJson,
      "uploaded": state.experimentUploaded
    });
  }

  void loadExperiment() async {
    GetStorage box = GetStorage();
    var experimentReference = await settingsService.getAPI() == "Google"
        ? experimentModel.studyID
        : experimentModel.experimentID;
    Map<String, dynamic>? experiment =
        box.read("${AppConstants.expirementStorage}-$experimentReference");
    if (experiment != null) {
      state.selectedStep = experiment["protocolStep"];
      notesService.notes = (experiment["notes"] as List)
          .map((e) => NoteModel.fromJson(e))
          .toList();
      timelineService.events = (experiment["timeline"] as List)
          .map((e) => TimelineEventModel.fromJson(e))
          .toList();
      state.experimentUploaded = (experiment["uploaded"] as bool);
      update();
      if (!state.experimentUploaded) {
        debugPrint("Previous experiment failed to upload, Retrying Upload...");
        await elementaService.uploadActivity();
      }
    } else {
      debugPrint("Experiment has never been saved before");
    }
  }

  void multiSelectedNote(NoteModel note) {
    note.isMultiSelected = !note.isMultiSelected;
    state.selectingState = SelectingState.multi;
    update();
  }

  void switchProtocols(int index) async {
    if (index == -1) {
      debugPrint("NO PROTOCOL NUMBER");
      return;
    } else if (experimentModel.protocols.length < 2) {
      return;
    } else {
      state.loadingState = LoadingState.waiting;
      // Save old selected step in protocol model
      experimentModel.protocols[protocolIndex].selectedProtocolStep =
          selectedStep;

      // Switch to new protocol
      state.protocolIndex = index;

      // IF THERE IS NO PROTOCOL SECTION
      if (experimentModel.protocols[index].descriptions[0].textContent ==
          "NO PROTOCOL FOUND") {
        state.emptyProtocol = true;
        protocolAPIService.invokeMethod("setNoProtocolMode", true);
      } else {
        state.emptyProtocol = false;
        protocolAPIService.invokeMethod("setNoProtocolMode", false);
      }
      update();

      //Switch selected step to new protocol step for code clarity
      state.selectedStep =
          experimentModel.protocols[index].selectedProtocolStep;
      initVoiceAssistant(experimentModel.protocols[index]);
      state.loadingState = LoadingState.done;
      update();
    }
  }

  void cancelMultiSelect() {
    notesService.notes.forEach((n) => n.isMultiSelected = false);
    state.selectingState = SelectingState.single;
    update();
  }

  void flipView() {
    state.singleView = !state.singleView;
    update();
  }

  void scrollToStep() {
    itemScrollController.scrollTo(
        index: state.selectedStep, duration: Duration(milliseconds: 400));
  }

  void manuallyStopIntentRecognizer() {
    ActivityService.activityChannel.invokeMethod("stopASR");
  }

  void sendToEln() async {
    var allNotesSent = notesService.checkIfAllNotesSent();
    if (!allNotesSent) {
      try {
        state.sendToElnState = LoadingState.waiting;
        notesService.countNoteWords();
        update();
        bool jobDone = await notebookAPI.sendNotesToServer(experimentModel);
        if (jobDone == true) {
          userStatsService.incrementTimeSaved(notesService.timeSaved);
          userStatsService.incrementPaperSaved(notesService.paperSaved);
          settingsService.getAPI() == "LabOperator"
              ? print('job done')
              : Get.dialog(ConfirmEln());
        } else {
          print("Failed to upload..");
        }
      } on PlatformException catch (ex) {
        print(ex.message);
      } finally {
        state.sendToElnState = LoadingState.done;
        update();
      }
    } else {
      notificationService.notifyClientSuccess("All notes already sent!");
    }
  }

  bool showNotesFab() {
    if (state.selectingState == SelectingState.multi) {
      return false;
    } else if (state.sendToElnState == LoadingState.waiting) {
      return false;
    } else {
      return true;
    }
  }

  @override
  void loadState() {
    // TODO: implement loadState
  }

  @override
  void saveState() {
    // TODO: implement saveState
  }
}
