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
import 'package:ascenscia/app/data/models/sample_model.dart';
import 'package:ascenscia/app/data/models/state_model.dart';
import 'package:ascenscia/app/data/models/table_model.dart';
import 'package:ascenscia/app/data/models/timeline_event_model.dart';
import 'package:ascenscia/app/modules/experiment/controllers/helpers/helper.dart';
import 'package:ascenscia/app/modules/experiment/views/components/confirm_eln.dart';
import 'package:ascenscia/app/modules/experiment/views/components/confirm_go_back.dart';
import 'package:ascenscia/app/modules/experiment/views/components/photo_note_overlay.dart';
import 'package:ascenscia/app/routes/app_routes.dart';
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
import 'package:ascenscia/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:sprintf/sprintf.dart';

class ExperimentController extends ChangeNotifier {
  ActivityService voiceService = getIt<ActivityService>();

  ProtocolAPIService protocolAPIService = getIt<ProtocolAPIService>();

  UserStatsService userStatsService = getIt<UserStatsService>();
  PlatformService platformService = getIt<PlatformService>();
  NotesService notesService = getIt<NotesService>();
  NetworkService networkService = getIt<NetworkService>();
  NotificationService notificationService = getIt<NotificationService>();
  SettingsService settingsService = getIt<SettingsService>();
  TimelineService timelineService = getIt<TimelineService>();
  ElementaService elementaService = getIt<ElementaService>();
  FlutterUIService flutterUIService = getIt<FlutterUIService>();
  LabOperatorInterceptor labOperatorInterceptor = new LabOperatorInterceptor();

  NotebookAPI notebookAPI = getIt<NotebookAPI>();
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
  late ProtocolModel protocolModel;
  List<SampleModel> samples = [];
  late NoteModel currentNote =
      new NoteModel(audioFile: "initial", description: "initial");
  late StateModel androidState = new StateModel(
      selectedStep: -1,
      didModifyExperiment: false,
      protocol: new ProtocolModel(descriptions: []),
      protocolCount: 0,
      samples: []);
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

  bool screenLocked = false;

  /*==============================================*/
  /*================= LOADING STAES =============*/

  LoadingState loadingState = LoadingState.waiting;
  LoadingState sendToElnState = LoadingState.done;
  LoadingState transcriptionState = LoadingState.waiting;
  LoadingState summarizingState = LoadingState.done;
  LoadingState protocolizingState = LoadingState.done;
  SelectingState selectingState = SelectingState.single;
  /*===============================================*/
  late BuildContext context;
  var noteAudio;
  static const bufferChannel =
      const BasicMessageChannel('ascenscia.api/audio', const BinaryCodec());

  ExperimentController(BuildContext context) {
    this.context = context;
    loadingState = LoadingState.waiting;
    notifyListeners();
    final experimentData = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    experimentModel = ExperimentModel.fromJson(experimentData);
    print("IN EXPERIMENT");
    if (experimentModel.protocols.isEmpty) {
      loadingState = LoadingState.empty;
      notifyListeners();
      return;
    }
    protocolModel = experimentModel.protocols[protocolIndex];
    onReady();
    /*================== Internet Listener Stream =============================*/
    listener = InternetConnection()
        .onStatusChange
        .listen((InternetStatus status) async {
      switch (status) {
        case InternetStatus.connected:
          if (loadingState == LoadingState.noInternet) {
            initVoiceAssistant(await loadProtocol(protocolIndex));
            notificationService.notifyClientSuccess(context, "Internet connected!");
            platformService.setIsInternetAvailable(true);
            if (selectedIndex == 0 || selectedIndex == 1) {
              notificationService.playLocalAudio('audio/internetrestored.wav');
            }
            loadingState = LoadingState.done;
            notifyListeners();
          }
          break;
        case InternetStatus.disconnected:
          platformService.setIsInternetAvailable(false);
          loadingState = LoadingState.noInternet;
          notificationService
              .notifyClientError(context,"Internet failed. Auto-saving progress!");
          saveExperiment();
          platformService.stopProtocolMode();
          notifyListeners();
          if (selectedIndex == 0 || selectedIndex == 1) {
            notificationService.playLocalAudio('audio/nointernet.wav');
          }
          break;
      }
    });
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

  void onReady() async {
    print("ON READY IS CALLED");
    loadingState = LoadingState.waiting;
    notifyListeners();
    if (io.Platform.isAndroid) {
      bool serviceStarted = await platformService.startService();
      if (!serviceStarted) {
        throw "Service failed to start.";
      }
      androidState = StateModel(
          selectedStep: -1,
          didModifyExperiment: false,
          protocol: experimentModel.protocols[0],
          protocolCount: experimentModel.protocols.length,
          samples: samples);
      debugPrint("Platform service await complete.");
    }
    // Set the voice speed
    voiceService.invokeMethod("setVoiceSpeed", settingsService.getVoiceSpeed());
    notesService.assignExperimentController(this);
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
                  notificationService.notifyClient(context,
                      'Error loading wakeword, trigger with button only')
                }
            });
    experimentName = experimentModel.name;
    voiceService.latchExperimentController(this);
    protocolAPIService.latchExperimentController(this);
    flutterUIService.latchExperimentController(this);

    // IF THERE IS NO PROTOCOL SECTION
    if (protocolModel.descriptions[0].textContent == "NO PROTOCOL FOUND") {
      emptyProtocol = true;
      protocolAPIService.invokeMethod("setNoProtocolMode", true);
    } else {
      emptyProtocol = false;
      protocolAPIService.invokeMethod("setNoProtocolMode", false);
    }

    await initVoiceAssistant(await loadProtocol(protocolIndex));
    print("Voice mode turned on!");
    notificationService.notifyClientSuccess(context, "Voice mode turned on!");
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
    notesServiceStream = notesService.controller.stream.listen((event) {
      notifyListeners();
    });
    loadingState = LoadingState.done;
    notifyListeners();
  }

  /*
  void onClose() {
    super.onClose();
    listener.cancel();
    notesServiceStream.cancel();
  }*/

  createProtocolNamesList() {
    experimentModel.protocols.forEach((element) {
      protocolNamesList.add(element.name.toString());
    });
  }

  createTableNamesList() {
    experimentModel.tables.forEach((element) {
      tablesNamesList.add(element.name.toString());
    });
  }

  TableModel getTableModel(int index) {
    return experimentModel.tables[index];
  }

  openTable(TableModel tableModel, bool autoLoad, bool lockedScreen) async {
    await platformService.stopProtocolMode();
    Navigator.restorablePushNamed(context, Routes.TABLE,
        arguments: [tableModel, autoLoad, lockedScreen]);
  }

  getSamples() async {
    try {
      debugPrint("Loading samples from Notebook API");
      samples = await notebookAPI.getSamples(experimentModel);
    } on ELNInvalidPermissions catch (e) {
      notificationService.notifyClient(context,"${e.action}:${e.message}");
    } on FormatException catch (e) {
      loadingState = LoadingState.error;
      ErrorConfig.errorMessage = e.message;
    } on Exception catch (e) {
      //loadingState = LoadingState.empty;
      ErrorConfig.errorMessage = e.toString();
      notificationService.notifyClient(context,e.toString());
    } catch (_) {
      loadingState = LoadingState.empty;
      ErrorConfig.errorMessage = e.toString();
      notificationService.notifyClient(context,e.toString());
    }
  }

  getTables() async {
    try {
      experimentModel.tables = await notebookAPI.getTables(experimentModel);
    } on ELNTableLoadingException catch (e) {
      loadingState = LoadingState.error;
      ErrorConfig.errorMessage = e.message;
    } on FormatException catch (e) {
      loadingState = LoadingState.error;
      ErrorConfig.errorMessage = e.message;
    } on Exception catch (e) {
      loadingState = LoadingState.empty;
      ErrorConfig.errorMessage = e.toString();
      notificationService.notifyClient(context,e.toString());
    } catch (e) {
      //loadingState = LoadingState.empty;
      ErrorConfig.errorMessage = e.toString();
      notificationService.notifyClient(context,e.toString());
    }
    if (experimentModel.tables.length > 0) {
      debugPrint("tables loaded!");
      hasTables = true;
    }
    notifyListeners();
  }

  getCustomSections() async {
    try {
      excelExpJournalID = await notebookAPI.notebookInterface
          .getCustomSections(experimentModel);
    } on FormatException catch (e) {
      loadingState = LoadingState.error;
      ErrorConfig.errorMessage = e.message;
    } on Exception catch (e) {
      loadingState = LoadingState.empty;
      ErrorConfig.errorMessage = e.toString();
      notificationService.notifyClient(context,e.toString());
    } catch (_) {
      //loadingState = LoadingState.empty;
      ErrorConfig.errorMessage = e.toString();
      notificationService.notifyClient(context,e.toString());
    }
    if (excelExpJournalID.length > 0) {
      debugPrint("custom excel loaded!");
      hasCustomSections = true;
      notifyListeners();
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
    currentStepID = idList[0];
    debugPrint('THE CURRENTSTEP ID');
    print(currentStepID);

    // USE THE WORKFLOW STEP ID TO GET THE CURRENT SUBSTEP
    dynamic response = await labOperatorInterceptor.get(
        sprintf(
            settingsService.currentSettings.rootURL +
                LabOperatorAPI.workflowStep,
            ["${currentStepID}"]),
        headers: {'Authorization': 'Bearer ' + settingsService.getToken()});
    currentSubStep = response.data['data']['attributes']['current_substep'];
    currentStepLabOperator =
        '${idList.length}.${response.data['data']['attributes']['current_substep'] + 1}';

    // FIND INDEX THAT MATCHES THE SUBSTEP ON LABOPERATOR, UPDATE UI AND ANDROID STATE
    var newStep = protocolModel.descriptions.indexWhere(
        (item) => item.textContent.contains(currentStepLabOperator));
    selectedStep = newStep;
    loadingState = LoadingState.done;
    notifyListeners();
    if (io.Platform.isAndroid) {
      androidState.selectedStep = selectedStep;
      await voiceService.invokeMethod(
          "loadState", jsonEncode(androidState.toJson()));
    }
  }

  // @TODO: Rayyan if you want to refactor this is where i places the code
  // Here we send the trigger to laboperator to execute the command
  performLabOperatorCommand(String command) async {
    // SEND API REQUEST WITH THE COMMAND
    await labOperatorInterceptor.post(
        sprintf(
            settingsService.currentSettings.rootURL +
                LabOperatorAPI.workflowStepTrigger,
            [currentStepID]),
        headers: {
          'Authorization': 'Bearer ' + settingsService.getToken()
        },
        body: {
          "data": {"type": "manual", "substep": currentSubStep, "key": command}
        });
    // UPDATE STEP ON ELEMENTA SIDE
    updateStepLabOperator();
  }

  // USED FOR PAUSING AND STARTING WORKFLOW RUNS ON LABOPERATOR
  Future<bool> setWorkflowStatus(bool state) async {
    try {
      state
          ? loadingState = LoadingState.done
          : loadingState = LoadingState.paused;
      notifyListeners();
      Map<String, Map<String, dynamic>> params = LabOperatorAPI.statusObject;
      params['data']!['attributes']['state'] = state ? "active" : "paused";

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
      originalProtocolUrl = await notebookAPI.notebookInterface
          .getOriginalProtocol(experimentModel);
    } on FormatException catch (e) {
      loadingState = LoadingState.error;
      ErrorConfig.errorMessage = e.message;
    } on Exception catch (e) {
      //loadingState = LoadingState.empty;
      ErrorConfig.errorMessage = e.toString();
      notificationService.notifyClient(context,e.toString());
    } catch (_) {
      loadingState = LoadingState.empty;
      ErrorConfig.errorMessage = e.toString();
      notificationService.notifyClient(context,e.toString());
    }
    if (originalProtocolUrl != "") {
      hasCalculatedValues = true;
      notifyListeners();
    }
  }

  /* Traverse through the ExperimentModel to obtain the correct Protocol, either the first (and only) element or at the index provided*/
  Future<ProtocolModel> loadProtocol([int? index]) async {
    protocolModel = experimentModel.protocols[protocolIndex];
    return protocolModel;
  }

  void saveableQueryExecuted(bool value) async {
    if (io.Platform.isAndroid) androidState.didModifyExperiment = true;
    this.didModifyExperiment = true;
    await saveExperiment();
  }

  void resetBackend() async {
    androidState.selectedStep = selectedStep;
    androidState.pendingNotes = [];
    androidState.didModifyExperiment = didModifyExperiment;
    await voiceService.invokeMethod(
        "loadState", jsonEncode(androidState.toJson()));
  }

  /* State Management Front-End Updater ANDROID ONLY
  Recieves the current state model from the back-end and updates the UI state accordingly. */
  void updateState(state) {
    var oldStep = selectedStep;
    var decode = jsonDecode(state);
    didModifyExperiment = decode['didModifyExperiment'];
    selectedStep = decode['selectedStep'];
    var newStep = selectedStep;
    if (oldStep != newStep) {
      userStatsService.incrementProtocolStepsTaken();
    }
    debugPrint("DECODING BACKEND TIMELINE EVENTS..");
    dynamic backendTimelineEvents = decode['timelineEvents'];
    timelineService.updateTimeline(backendTimelineEvents);
    // Also update the state for saving
    androidState.selectedStep = selectedStep;
    if (selectedStep > 0) {
      scrollToStep();
    }
    notifyListeners();
    List<dynamic> pendingNotes = decode['pendingNotes'];
    var len = pendingNotes.length;
    print("New untranscribed count: $len PENDINGNOTES: $pendingNotes");
    untranscribedNotesBadge += pendingNotes.length;
    for (var i = 0; i < len; i++) {
      var x = decode['pendingNotes'][i];
      NoteModel newNote = NoteModel.fromNativeJson(x);
      notesService.addNote(newNote);
      notifyListeners();
    }
    notifyListeners();
    resetBackend();
  }

  /*=============================================================================================================================================*/
  /*  Start up assisant */
  Future<void> initVoiceAssistant(ProtocolModel procs) async {
    debugPrint("initVoiceAssisant");
    try {
      await getSamples().then((_) async => {
            if (io.Platform.isAndroid)
              {
                androidState = StateModel(
                    didModifyExperiment: false,
                    protocol: procs,
                    selectedStep: selectedStep,
                    samples: samples,
                    protocolCount: experimentModel.protocols.length),
                debugPrint("Loading State Model.."),
                voiceService.invokeMethod(
                    "loadState", jsonEncode(androidState.toJson())),
                selectedStep = selectedStep,
                protocolModel = procs,
              }
            else
              {protocolModel = procs, selectedStep = selectedStep},
            notifyListeners(),
            setupLanguageValues(),
            await platformService
                .startProtocolMode(settingsService.getLuisAppID()),
            voiceModeActive = true,
          });
    } on PlatformException catch (err) {
      print(err.message);
      notificationService.notifyClient(context,err.message!);
    }
    return;
  }

  void onLongPressProtocolStep(int step) async {
    if (settingsService.getAPI() != "LabOperator") {
      selectedStep = step;
      if (isMultiView == true) {
        scrollToStep();
        saveableQueryExecuted(true);
      }
      notifyListeners();
      if (io.Platform.isAndroid) {
        androidState.selectedStep = step;
        await voiceService.invokeMethod(
            "loadState", jsonEncode(androidState.toJson()));
      }
      // TODO: WHEN ITS ANDROID, LET THE STATEMODEL KNOW
      notifyListeners();
    }
  }

  void deleteTimelineEvents() {
    timelineService.events = [];
    notifyListeners();
  }

  void update() {
    notifyListeners();
  }

  Future<void> willExitExperiment() async {
    loadingState = LoadingState.waiting;
    notifyListeners();
    elementaService.addTimelineToActivity(timelineService.events);
    try {
      var response = await elementaService.uploadActivity();
      experimentUploaded = response.statusCode == 201 ? true : false;
    } catch (e) {
      print("Failed to Upload Activity. Saving locally..");
      //@TODO: Local Storage system
    }
    if (androidState.didModifyExperiment || didModifyExperiment) {
      var result = await showConfirmGoBackDialog(context);
      if (result == true) {
        //Save & Exit
        cancelAllTimers();
        await saveExperiment();
        platformService.stopProtocolMode();
        releaseExperimentResources();
        Navigator.restorablePushNamedAndRemoveUntil(
          context,
          Routes.HOME,
          (Route<dynamic> route) => false, // Remove all previous routes
        );
      } else if (result == false) {
        //Exit
        cancelAllTimers();
        platformService.stopProtocolMode();
        releaseExperimentResources();
        Navigator.restorablePushNamedAndRemoveUntil(
          context,
          Routes.HOME,
          (Route<dynamic> route) => false, // Remove all previous routes
        );
      } else {
        //Cancel
        loadingState = LoadingState.done;
        notifyListeners();
      }
      //@TODO:
    } else {
      //Exit
      cancelAllTimers();
      platformService.stopProtocolMode();
      releaseExperimentResources();
      Navigator.restorablePushNamedAndRemoveUntil(
        context,
        Routes.HOME,
        (Route<dynamic> route) => false, // Remove all previous routes
      );
    }
  }

  void releaseExperimentResources() {
    timelineService.reset();
    experimentModel.protocols = [];
  }

  void onMicTap() {
    spinnerState = true;
    notifyListeners();
    voiceService.invokeMethod("overrideWakeword", null);
    elementaService.createEvent('override_wakeword', {});
  }

  void onStopButtonTap() {
    stopButton = false;
    notifyListeners();
    voiceService.invokeMethod("stopNote", null);
    elementaService.createEvent('stop_note_manually', {});
  }

  void onStopTTSTap() {
    voiceService.invokeMethod("stopTTS", null);
    notifyListeners();
  }

  /* Experiment View toggles the selected experiment
  * Index 0 => Experiment
  * Index 1 => Samples
  * Index 2 => Notes
  * Index 3 => Timeline */
  Future<void> changeTab(int index) async {
    if (selectedIndex == 2 && index != selectedIndex) {
      //Exiting notes
      AppConstants.audioChannel.invokeMethod("stopAudio");
    }
    selectedIndex = index;
    notifyListeners();
    if (selectedIndex == 0) {
      await voiceAssistantSwitcher(true);
      //@TODO: Add callback/result.succcess callbacks for confirmation + Throw
    } else if (selectedIndex == 2) {
      isMultiView = true;
      notifyListeners();

      notesService.untranscribedNotesAmount = untranscribedNotesBadge;
      untranscribedNotesBadge = 0;
      await voiceAssistantSwitcher(false);
      notesAreTranscribed = await notesService.checkIfNotesAreTranscribed();
      if (notesAreTranscribed == false) {
        transcriptionState = LoadingState.waiting;
        await notesService.transcribeAllNotes();
        notesAreTranscribed = true;
      } else {
        transcriptionState = LoadingState.done;
      }
      //@TODO: Add callback/result.succcess callbacks for confirmation + Throw
    } else if (selectedIndex == 1) {
      await voiceAssistantSwitcher(true);
      isMultiView = true;
      notifyListeners();
      //willExitExperiment();
    } else if (selectedIndex == 3) {
      await voiceAssistantSwitcher(false);
      isMultiView = true;
      notifyListeners();
      //willExitExperiment();
    }
  }

  Future<void> voiceAssistantSwitcher(bool turnOn) async {
    if (turnOn == true) {
      if (!voiceModeActive) {
        debugPrint("Starting Voice Assistant..");
        setupLanguageValues();
        loadingState = LoadingState.waiting;
        notifyListeners();
        await platformService.startProtocolMode(settingsService.getLuisAppID());
        notificationService.notifyClientSuccess(context, "Voice mode turned on!");
        voiceModeActive = true;
        loadingState = LoadingState.done;
        notifyListeners();
      }
    } else {
      if (voiceModeActive) {
        debugPrint("Stopping Voice Assisant..");
        loadingState = LoadingState.waiting;
        notifyListeners();
        var result = await platformService.stopProtocolMode();
        if (!result) {
          notificationService.notifyClientError(context,"Failed to stop voice system");
          print("[unhandled] Stop Protocol Mode returned FALSE");
        } else {
          notificationService.notifyClientError(context,
              "Voice mode turned off! Return to the protocol or samples tab to use your voice again.");
        }
        voiceModeActive = false;
        loadingState = LoadingState.done;
        notifyListeners();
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
    notifyListeners();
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
        notifyListeners();
        break;
      case 2:
        timerOneExpanded = false;
        timerTwoExpanded = !timerTwoExpanded;
        timerThreeExpanded = false;
        notifyListeners();
        break;
      case 3:
        timerOneExpanded = false;
        timerTwoExpanded = false;
        timerThreeExpanded = !timerThreeExpanded;
        notifyListeners();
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
      "protocolStep":
          io.Platform.isAndroid ? androidState.selectedStep : selectedStep,
      "notes": notesJson,
      "timeline": timelineJson,
      "uploaded": experimentUploaded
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
      selectedStep = experiment["protocolStep"];
      if (io.Platform.isAndroid) {
        androidState.selectedStep = selectedStep;
      }
      notesService.notes = (experiment["notes"] as List)
          .map((e) => NoteModel.fromJson(e))
          .toList();
      timelineService.events = (experiment["timeline"] as List)
          .map((e) => TimelineEventModel.fromJson(e))
          .toList();
      experimentUploaded = (experiment["uploaded"] as bool);
      notifyListeners();
      if (!experimentUploaded) {
        debugPrint("Previous experiment failed to upload, Retrying Upload...");
        await elementaService.uploadActivity();
      }
    } else {
      debugPrint("Experiment has never been saved before");
    }
  }

  void multiSelectedNote(NoteModel note) {
    note.isMultiSelected = !note.isMultiSelected;
    selectingState = SelectingState.multi;
    notifyListeners();
  }

  void switchProtocols(int index) async {
    if (index == -1) {
      debugPrint("NO PROTOCOL NUMBER");
      return;
    } else if (experimentModel.protocols.length < 2) {
      return;
    } else {
      loadingState = LoadingState.waiting;
      // Save old selected step in protocol model
      experimentModel.protocols[protocolIndex].selectedProtocolStep =
          selectedStep;

      // Switch to new protocol
      protocolIndex = index;

      // IF THERE IS NO PROTOCOL SECTION
      if (experimentModel.protocols[index].descriptions[0].textContent ==
          "NO PROTOCOL FOUND") {
        emptyProtocol = true;
        protocolAPIService.invokeMethod("setNoProtocolMode", true);
      } else {
        emptyProtocol = false;
        protocolAPIService.invokeMethod("setNoProtocolMode", false);
      }
      notifyListeners();

      //Switch selected step to new protocol step for code clarity
      print("SWITCH PROTOCOLS!!");
      selectedStep = experimentModel.protocols[index].selectedProtocolStep;
      initVoiceAssistant(experimentModel.protocols[index]);
      loadingState = LoadingState.done;
      notifyListeners();
    }
  }

  void cancelMultiSelect() {
    notesService.notes.forEach((n) => n.isMultiSelected = false);
    selectingState = SelectingState.single;
    notifyListeners();
  }

  void flipView() {
    singleView = !singleView;
    notifyListeners();
  }

  void scrollToStep() {
    itemScrollController.scrollTo(
        index: selectedStep, duration: Duration(milliseconds: 400));
  }

  void manuallyStopIntentRecognizer() {
    ActivityService.activityChannel.invokeMethod("stopASR");
  }

  void sendToEln() async {
    var allNotesSent = notesService.checkIfAllNotesSent();
    if (!allNotesSent) {
      try {
        sendToElnState = LoadingState.waiting;
        notesService.countNoteWords();
        notifyListeners();
        bool jobDone = await notebookAPI.sendNotesToServer(experimentModel);
        if (jobDone == true) {
          userStatsService.incrementTimeSaved(notesService.timeSaved);
          userStatsService.incrementPaperSaved(notesService.paperSaved);
          settingsService.getAPI() == "LabOperator"
              ? print('job done')
              :     showDialog(
      context: context,
      builder: (context) => ConfirmEln()
      );
        } else {
          print("Failed to upload..");
        }
      } on PlatformException catch (ex) {
        print(ex.message);
      } finally {
        sendToElnState = LoadingState.done;
        notifyListeners();
      }
    } else {
      notificationService.notifyClientSuccess(context, "All notes already sent!");
    }
  }

  bool showNotesFab() {
    if (selectingState == SelectingState.multi) {
      return false;
    } else if (sendToElnState == LoadingState.waiting) {
      return false;
    } else {
      return true;
    }
  }


  Future<void> willMakePhoto() async {
    var response = await showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => PhotoNoteOverlay(),
    );
    if (response != "fail") {
      debugPrint("Picture captured.");
      saveableQueryExecuted(true);
      var imageNote = NoteModel.fromImage(response);
      if (settingsService.getAPI() == "SciNote") {
        imageNote.protocolID = protocolModel.id;
        print("CURRENT PROTOCOL ID! ${protocolModel.id};");
      }
      notesService.notes.add(imageNote);
    }
    timelineService.photoTaken();
    elementaService.createEvent('photo_note', {});
    update();
  }

  Future<bool?> showConfirmGoBackDialog(BuildContext context) async {
  return await showDialog<bool>(
    context: context,
    barrierDismissible: false, // Prevents dismissing by tapping outside
    builder: (BuildContext context) => ConfirmGoBack(),
  );
}
}
