import 'dart:async';
import 'dart:convert';
import 'dart:core';
import 'dart:io' as io;
import 'dart:io';
import 'dart:math';
import 'package:ascenscia/app/modules/experiment/views/components/calculation_overlay.dart';
import 'package:ascenscia/app/modules/experiment/views/components/cycle_tracker_overlay.dart';
import 'package:http/http.dart' as http;

import 'package:ascenscia/app/app_config.dart';
import 'package:ascenscia/app/app_constants.dart';
import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/app_errors.dart';
import 'package:ascenscia/app/data/api/notebook_api.dart';
import 'package:ascenscia/app/data/api/notebooks/laboperator/constants.dart';
import 'package:ascenscia/app/data/models/note_model.dart';
import 'package:ascenscia/app/data/models/table_model.dart';
import 'package:ascenscia/app/data/models/timeline_event_model.dart';
import 'package:ascenscia/app/modules/experiment/controllers/helpers/helper.dart';
import 'package:ascenscia/app/modules/experiment/state/experiment_state.dart';
import 'package:ascenscia/app/modules/experiment/views/components/confirm_eln.dart';
import 'package:ascenscia/app/modules/experiment/views/components/confirm_go_back.dart';
import 'package:ascenscia/app/modules/experiment/views/components/photo_note_overlay.dart';
import 'package:ascenscia/app/routes/app_routes.dart';
import 'package:ascenscia/app/services/activity_service.dart';
import 'package:ascenscia/app/services/audio_service.dart';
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
import 'package:get_storage/get_storage.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:sprintf/sprintf.dart';
import 'package:ascenscia/app/services/cycle_tracker_service.dart';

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
  CycleTrackerService cycleTrackerService = getIt<CycleTrackerService>();
  AudioService audioService = getIt<AudioService>();
  GetStorage audioSession = GetStorage('AudioSession');
  LabOperatorInterceptor labOperatorInterceptor = new LabOperatorInterceptor();
  final ItemScrollController itemScrollController = ItemScrollController();
  late NotebookAPI notebookAPI;
  late StreamSubscription<InternetStatus> listener;

  late RestorableExperimentState experimentState;
  late BuildContext context;
  bool needsInitialization = false;
  String currentSource = "";
  String currentSink = "";

  ExperimentController(BuildContext context,
      RestorableExperimentState _experimentState, bool needsInitialization) {
    this.context = context;
    this.experimentState = _experimentState;
    this.needsInitialization = needsInitialization;
    notebookAPI = getIt<NotebookAPI>();
    notebookAPI.loadAPI(settingsService.getAPI(),
        settingsService.getSavedRootURL(), settingsService.getAccessToken());
    experimentState.value.loadingState = LoadingState.waiting;
    notifyListeners();
    experimentState.addListener(() {
      notifyListeners();
    });

    /*================== Internet Listener Stream =============================*/
    listener = InternetConnection()
        .onStatusChange
        .listen((InternetStatus status) async {
      switch (status) {
        case InternetStatus.connected:
          print("INTERNET CONNECTED");
          _handleInternetConnected();
          break;
        case InternetStatus.disconnected:
          print("INTERNET DISCONNECTED");
          _handleInternetDisconnected();
          break;
      }
    });
    /*===============================================*/

    audioSession.listenKey(
        'currentSource',
        (v) => {
              currentSource = v,
              this.notifyListeners(),
              print("[Experiment Controller] Got source $v")
            });
    audioSession.listenKey(
        'currentSink',
        (v) => {
              currentSink = v,
              this.notifyListeners(),
              print("[Experiment Controller] Got sink: $v")
            });

    if (experimentState.value.experimentModel.protocols.isEmpty) {
      experimentState.value.loadingState = LoadingState.empty;
      notifyListeners();
      return;
    }

    onReady();
  }
  Future<void> _handleInternetConnected() async {
    if (experimentState.value.loadingState == LoadingState.noInternet) {
      experimentState.value.loadingState = LoadingState.done;

      notifyListeners();
    }
    platformService.setIsInternetAvailable(true);
    await enablePipeline();
    if (experimentState.value.selectedIndex == 0 ||
        experimentState.value.selectedIndex == 1) {
      audioService.assignAssetAudioForPlayback('internetrestored.wav');
      audioService.playAssignedAudio();
    }
  }

  Future<void> _handleInternetDisconnected() async {
    experimentState.value.loadingState = LoadingState.noInternet;
    notifyListeners();
    if (experimentState.value.selectedIndex == 0 ||
        experimentState.value.selectedIndex == 1) {
      saveExperiment();
      audioService.assignAssetAudioForPlayback('nointernet.wav');
      audioService.playAssignedAudio();
    }
    platformService.setIsInternetAvailable(false);
    await disablePipeline();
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

  Future<void> initializeVoiceLibrary() async {
    if (io.Platform.isAndroid) {
      bool serviceStarted = await platformService.startService();
      if (!serviceStarted) {
        throw "Service failed to start.";
      }
      debugPrint("Platform service await complete.");
    }

    voiceService.invokeMethod("setVoiceSpeed", settingsService.getVoiceSpeed());
    await voiceService.invokeMethod("setAzureConfig", packAzureConfig());
    var setWakeword = await voiceService.invokeMethod(
        "setWakeword", settingsService.getWakeword());
    if (!setWakeword)
      notificationService.notifyClient(
          context, 'Error loading wakeword, trigger with button only');
  }

  void onReady() async {
    print("ON READY IS CALLED");
    experimentState.value.loadingState = LoadingState.waiting;
    notifyListeners();

    notesService.assignExperimentController(this);
    notesService.reset();
    // timelineService.reset()

    voiceService.latchExperimentController(this);
    protocolAPIService.latchExperimentController(this);
    flutterUIService.latchExperimentController(this);

    await initializeVoiceLibrary();

    // Only load protocol if experiment has protocols
    if (experimentState.value.experimentModel.protocols.isNotEmpty) {
      await loadProtocol(experimentState.value.protocolIndex);
    }

    if (needsInitialization) {
      experimentState.value.currentAPI = settingsService.getAPI();

      elementaService.incrementExperimentViews();
      await getSamples();
      await getTables();

      if (settingsService.getAPI() == "ElabJournal") {
        await getOriginalUrl();
        await getCustomSections();
      }
    }

    if (settingsService.getAPI() == "LabOperator") {
      updateStepLabOperator();
      settingsService.setLuisAppID(LuisAppIDs().labOperatorAppID);
    }
    loadExperiment();

    // Only start protocol mode if experiment has protocols
    if (experimentState.value.experimentModel.protocols.isNotEmpty) {
      await startProtocolMode();
      print("Voice mode turned on!");
    } else {
      print("Voice mode not started - no protocols available");
    }

    experimentState.value.loadingState = LoadingState.done;
    notifyListeners();
  }

  void onClose() {
    try {
      listener.cancel();
    } catch (e) {
      print("Error canceling listener: $e");
    }
  }

  TableModel getTableModel(int index) {
    return experimentState.value.experimentModel.tables[index];
  }

  openNormalTable(int index) async {
    experimentState.value.selectedTableIndex = index;
    experimentState.value.selectedTableIsNormalTable = true;
    changeTab(5);
  }

  openProtocolStepTable() async {
    print("OPEN PROTOCOLSTEPTABLE");
    print(experimentState.value.selectedStep);
    experimentState.value.selectedTableIndex =
        experimentState.value.selectedStep;
    experimentState.value.selectedTableIsNormalTable = false;
    changeTab(5);
  }

  Future<bool> disablePipeline() async {
    print("Disabling pipeline...");
    //Stop Pipeline
    //Set wakeword to untriggerable
    //Start Pipeline (To maintain hold on OS Resource Priority)
    var result = false;
    var stopped = await stopProtocolMode();
    if (stopped) {
      String nonTriggerableWakeword;
      io.Platform.isAndroid
          ? nonTriggerableWakeword = "secret.table"
          : nonTriggerableWakeword = ""; //@TODO: Lirry add the value here
      var wakewordDisabled = await voiceService.invokeMethod(
          "setWakeword", nonTriggerableWakeword);
      if (wakewordDisabled) {
        result = await startProtocolMode(true);
      }
    }
    return result;
  }

  Future<bool> enablePipeline() async {
    //Stop Pipeline
    //Set wakeword to Triggerable
    //Start Pipeline
    var result = false;
    var stopped = await stopProtocolMode(true);
    var wakewordEnabled = await voiceService.invokeMethod(
        "setWakeword", settingsService.getWakeword());
    if (wakewordEnabled) {
      result = await startProtocolMode();
    }
    return result;
  }

  getSamples() async {
    try {
      debugPrint("Loading experimentState.value.samples from Notebook API");
      experimentState.value.samples =
          await notebookAPI.getSamples(experimentState.value.experimentModel);
    } on ELNInvalidPermissions catch (e) {
      notificationService.notifyClient(context, "${e.action}:${e.message}");
    } on FormatException catch (e) {
      experimentState.value.loadingState = LoadingState.error;
      ErrorConfig.errorMessage = e.message;
    } on Exception catch (e) {
      //experimentState.value.loadingState = LoadingState.empty;
      ErrorConfig.errorMessage = e.toString();
      notificationService.notifyClient(context, e.toString());
    } catch (_) {
      experimentState.value.loadingState = LoadingState.empty;
      ErrorConfig.errorMessage = e.toString();
      notificationService.notifyClient(context, e.toString());
    }
  }

  getTables() async {
    try {
      experimentState.value.experimentModel.tables =
          await notebookAPI.getTables(experimentState.value.experimentModel);
    } on ELNTableLoadingException catch (e) {
      experimentState.value.loadingState = LoadingState.error;
      ErrorConfig.errorMessage = e.message;
    } on FormatException catch (e) {
      experimentState.value.loadingState = LoadingState.error;
      ErrorConfig.errorMessage = e.message;
    } on Exception catch (e) {
      experimentState.value.loadingState = LoadingState.empty;
      ErrorConfig.errorMessage = e.toString();
      notificationService.notifyClient(context, e.toString());
    } catch (e) {
      //experimentState.value.loadingState = LoadingState.empty;
      ErrorConfig.errorMessage = e.toString();
      notificationService.notifyClient(context, e.toString());
    }
    if (experimentState.value.experimentModel.tables.length > 0) {
      debugPrint("tables loaded!");
      experimentState.value.hasTables = true;
    }
    notifyListeners();
  }

  getCustomSections() async {
    try {
      experimentState.value.excelExpJournalID = await notebookAPI
          .notebookInterface
          .getCustomSections(experimentState.value.experimentModel);
    } on FormatException catch (e) {
      experimentState.value.loadingState = LoadingState.error;
      ErrorConfig.errorMessage = e.message;
    } on Exception catch (e) {
      experimentState.value.loadingState = LoadingState.empty;
      ErrorConfig.errorMessage = e.toString();
      notificationService.notifyClient(context, e.toString());
    } catch (_) {
      //experimentState.value.loadingState = LoadingState.empty;
      ErrorConfig.errorMessage = e.toString();
      notificationService.notifyClient(context, e.toString());
    }
    if (experimentState.value.excelExpJournalID.length > 0) {
      debugPrint("custom excel loaded!");
      experimentState.value.hasCustomSections = true;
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
            ["${experimentState.value.experimentModel.projectID}"]),
        headers: {'Authorization': 'Bearer ' + settingsService.getToken()});
    // inside response(workflow steps -> data) --> loop over list, take all 'id's and find the highest, this is the last step
    var idList = [];
    rawResponse.data['data']['relationships']['workflow_steps']['data']
        .forEach((element) => idList.add(element['id']));
    idList.sort((b, a) => a.compareTo(b));
    experimentState.value.currentStepID = idList[0];
    debugPrint('THE CURRENTSTEP ID');
    print(experimentState.value.currentStepID);

    // USE THE WORKFLOW STEP ID TO GET THE CURRENT SUBSTEP
    dynamic response = await labOperatorInterceptor.get(
        sprintf(
            settingsService.currentSettings.rootURL +
                LabOperatorAPI.workflowStep,
            ["${experimentState.value.currentStepID}"]),
        headers: {'Authorization': 'Bearer ' + settingsService.getToken()});
    experimentState.value.currentSubStep =
        response.data['data']['attributes']['current_substep'];
    experimentState.value.currentStepLabOperator =
        '${idList.length}.${response.data['data']['attributes']['current_substep'] + 1}';

    // FIND INDEX THAT MATCHES THE SUBSTEP ON LABOPERATOR, UPDATE UI AND ANDROID STATE
    var newStep = experimentState.value.protocolModel.descriptions.indexWhere(
        (item) => item.textContent
            .contains(experimentState.value.currentStepLabOperator));
    experimentState.value.selectedStep = newStep;
    experimentState.value.loadingState = LoadingState.done;
    notifyListeners();
  }

  // @TODO: Rayyan if you want to refactor this is where i places the code
  // Here we send the trigger to laboperator to execute the command
  performLabOperatorCommand(String command) async {
    // SEND API REQUEST WITH THE COMMAND
    await labOperatorInterceptor.post(
        sprintf(
            settingsService.currentSettings.rootURL +
                LabOperatorAPI.workflowStepTrigger,
            [experimentState.value.currentStepID]),
        headers: {
          'Authorization': 'Bearer ' + settingsService.getToken()
        },
        body: {
          "data": {
            "type": "manual",
            "substep": experimentState.value.currentSubStep,
            "key": command
          }
        });
    // UPDATE STEP ON ELEMENTA SIDE
    updateStepLabOperator();
  }

  // USED FOR PAUSING AND STARTING WORKFLOW RUNS ON LABOPERATOR
  Future<bool> setWorkflowStatus(bool state) async {
    try {
      state
          ? experimentState.value.loadingState = LoadingState.done
          : experimentState.value.loadingState = LoadingState.paused;
      notifyListeners();
      Map<String, Map<String, dynamic>> params = LabOperatorAPI.statusObject;
      params['data']!['attributes']['state'] = state ? "active" : "paused";

      await labOperatorInterceptor.patch(
          sprintf(
              settingsService.currentSettings.rootURL +
                  LabOperatorAPI.workflowStatus,
              ["${experimentState.value.experimentModel.projectID}"]),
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
      experimentState.value.originalProtocolUrl = await notebookAPI
          .notebookInterface
          .getOriginalProtocol(experimentState.value.experimentModel);
    } on FormatException catch (e) {
      experimentState.value.loadingState = LoadingState.error;
      ErrorConfig.errorMessage = e.message;
    } on Exception catch (e) {
      //experimentState.value.loadingState = LoadingState.empty;
      ErrorConfig.errorMessage = e.toString();
      notificationService.notifyClient(context, e.toString());
    } catch (_) {
      experimentState.value.loadingState = LoadingState.empty;
      ErrorConfig.errorMessage = e.toString();
      notificationService.notifyClient(context, e.toString());
    }
    if (experimentState.value.originalProtocolUrl != "") {
      experimentState.value.hasCalculatedValues = true;
      notifyListeners();
    }
  }

  /* Traverse through the ExperimentModel to obtain the correct Protocol, either the first (and only) element or at the index provided*/
  Future<void> loadProtocol([int? index]) async {
    if (index != null) experimentState.value.protocolIndex = index;

    // Check if protocols list is empty
    if (experimentState.value.experimentModel.protocols.isEmpty) {
      experimentState.value.loadingState = LoadingState.protocolError;
      notifyListeners();
      return;
    }

    // Check if protocol index is valid
    if (experimentState.value.protocolIndex >=
        experimentState.value.experimentModel.protocols.length) {
      experimentState.value.protocolIndex = 0; // Reset to first protocol
    }

    experimentState.value.protocolModel = experimentState
        .value.experimentModel.protocols[experimentState.value.protocolIndex];
    if (experimentState.value.protocolModel.descriptions.isEmpty) {
      experimentState.value.loadingState = LoadingState.protocolError;
      notifyListeners();
    } else {
      experimentState.value.emptyProtocol =
          experimentState.value.protocolModel.descriptions[0].textContent ==
              "NO PROTOCOL FOUND";
      protocolAPIService.invokeMethod(
          "setNoProtocolMode", experimentState.value.emptyProtocol);

      experimentState.value.selectedStep =
          experimentState.value.protocolModel.selectedProtocolStep;
    }
  }

  void saveableQueryExecuted(bool value) async {
    this.experimentState.value.didModifyExperiment = true;
    await saveExperiment();
  }

  void onLongPressProtocolStep(int step) async {
    if (settingsService.getAPI() != "LabOperator") {
      experimentState.value.selectedStep = step;
      if (experimentState.value.isMultiView == true) {
        scrollToStep();
        saveableQueryExecuted(true);
      }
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

  Future<bool> willExitExperiment() async {
    experimentState.value.loadingState = LoadingState.waiting;
    notifyListeners();

    // Upload activity and handle potential failure
    await _uploadActivity();

    // Handle experiment modification state
    if (experimentState.value.didModifyExperiment) {
      return await _handleModifiedExperiment();
    }

    // Direct exit if no modifications
    return _exitExperiment();
  }

  Future<void> _uploadActivity() async {
    try {
      var response = await elementaService.uploadActivity();
      experimentState.value.experimentUploaded = response.statusCode == 201;
    } catch (e) {
      print("Failed to Upload Activity. Saving locally..");
      // TODO: Implement local storage system
    }
  }

  Future<bool> _handleModifiedExperiment() async {
    var result = await showConfirmGoBackDialog(context);

    if (result == true) {
      // Save & Exit
      await saveExperiment();
      return _exitExperiment();
    } else if (result == false) {
      // Direct Exit
      return _exitExperiment();
    } else {
      // Cancel
      _cancelExit();
      return false;
    }
  }

  Future<bool> _exitExperiment() async {
    // WAS IN TABLE MODE
    if (experimentState.value.selectedIndex == 5) {
      await platformService.stopTableMode();
    }
    await stopProtocolMode(true);
    releaseExperimentResources();
    onClose();
    Navigator.restorablePushNamedAndRemoveUntil(
      context,
      Routes.HOME,
      (Route<dynamic> route) => false, // Remove all previous routes
    );
    return true;
  }

  void _cancelExit() {
    experimentState.value.loadingState = LoadingState.done;
    notifyListeners();
  }

  void releaseExperimentResources() {
    timelineService.reset();
    experimentState.value.experimentModel.protocols = [];
  }

  void onMicTap() {
    experimentState.value.spinnerState = true;
    notifyListeners();
    voiceService.invokeMethod("overrideWakeword", null);
    elementaService.createEvent('override_wakeword', {});
  }

  void onStopButtonTap() {
    experimentState.value.stopButton = false;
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
  * Index 3 => Timeline
    Index 4 => Original protocol (not always there)
    Index 5 => Table */
  Future<void> changeTab(int index) async {
    int previousIndex = experimentState.value.selectedIndex;
    if (experimentState.value.tableModeActive == true && index != 5) {
      await platformService.stopTableMode();
      experimentState.value.tableModeActive = false;
    }
    if (experimentState.value.selectedIndex == 2 &&
        index != experimentState.value.selectedIndex) {
      //Exiting notes
      audioService.stopAssignedAudio();
      //audioChannel.invokeMethod("stopAudio");
    }
    experimentState.value.selectedIndex = index;
    notifyListeners();
    if (experimentState.value.selectedIndex == 0) {
      if (previousIndex != 1) {
        // was already enabled
        await enablePipeline();
      }
      notifyListeners();
    } else if (experimentState.value.selectedIndex == 2) {
      experimentState.value.isMultiView = true;
      notifyListeners();
      notesService.untranscribedNotesAmount =
          experimentState.value.untranscribedNotesBadge;
      experimentState.value.untranscribedNotesBadge = 0;
      //await stopProtocolMode();
      await disablePipeline();
      experimentState.value.notesAreTranscribed =
          await notesService.checkIfNotesAreTranscribed();
      if (experimentState.value.notesAreTranscribed == false) {
        experimentState.value.transcriptionState = LoadingState.waiting;
        await notesService.transcribeAllNotes();
        experimentState.value.notesAreTranscribed = true;
      } else {
        experimentState.value.transcriptionState = LoadingState.done;
      }
      //@TODO: Add callback/result.succcess callbacks for confirmation + Throw
    } else if (experimentState.value.selectedIndex == 1) {
      if (previousIndex != 0) {
        // was already enabled
        await enablePipeline();
      }
      experimentState.value.isMultiView = true;
      notifyListeners();
    } else if (experimentState.value.selectedIndex == 3) {
      //await stopProtocolMode();
      await disablePipeline();
      experimentState.value.isMultiView = true;
      notifyListeners();
    } else if (experimentState.value.selectedIndex == 5) {
      await stopProtocolMode();
      //await disablePipeline();
      notifyListeners();
    }
  }

  Future<bool> startProtocolMode([bool? hideNotification]) async {
    debugPrint("Starting Voice Assistant..");
    experimentState.value.loadingState = LoadingState.waiting;

    setupLanguageValues();
    var res =
        await platformService.startProtocolMode(settingsService.getLuisAppID());
    if (hideNotification != true) {
      notificationService.notifyClientSuccess(context, "Voice mode turned on!");
    }
    experimentState.value.voiceModeActive = true;
    experimentState.value.loadingState = LoadingState.done;
    return res;
  }

  Future<bool> stopProtocolMode([bool? hideNotification]) async {
    if (experimentState.value.voiceModeActive) {
      debugPrint("Stopping Voice Assisant..");
      var result = await platformService.stopProtocolMode();

      if (!result) {
        notificationService.notifyClientError(
            context, "Voice System failed, try restarting.");
        print("[Experiment Controller] stopProtocolMode failed");
      } else {
        if (hideNotification != true) {
          notificationService.notifyClientError(
              context, "Voice mode turned off!");
        }
        return true;
      }
      experimentState.value.voiceModeActive = false;
      return result;
    } else {
      print("Voice mode is not active!");
      return false;
    }
  }

  Future<void> voiceAssistantSwitcher(bool turnOn) async {
    if (turnOn == true) {
      if (!experimentState.value.voiceModeActive) {
        notifyListeners();
      }
    } else {
      if (experimentState.value.voiceModeActive) {}
    }
  }

  Future<void> saveExperiment() async {
    var experimentReference = await settingsService.getAPI() == "Google"
        ? experimentState.value.experimentModel.studyID
        : experimentState.value.experimentModel.experimentID;
    GetStorage box = GetStorage();
    var notesJson = notesService.notes.map((e) {
      return e.toJson();
    }).toList();
    var timelineJson = timelineService.events.map((e) {
      return e.toJson();
    }).toList();
    await box.write("${AppConstants.expirementStorage}-$experimentReference", {
      "protocolStep": experimentState.value.selectedStep,
      "notes": notesJson,
      "timeline": timelineJson,
      "uploaded": experimentState.value.experimentUploaded
    });
  }

  void loadExperiment() async {
    GetStorage box = GetStorage();
    var experimentReference = await settingsService.getAPI() == "Google"
        ? experimentState.value.experimentModel.studyID
        : experimentState.value.experimentModel.experimentID;
    Map<String, dynamic>? experiment =
        box.read("${AppConstants.expirementStorage}-$experimentReference");
    if (experiment != null) {
      experimentState.value.selectedStep = experiment["protocolStep"];

      notesService.notes = (experiment["notes"] as List)
          .map((e) => NoteModel.fromJson(e))
          .toList();
      timelineService.events = (experiment["timeline"] as List)
          .map((e) => TimelineEventModel.fromJson(e))
          .toList();
      experimentState.value.experimentUploaded =
          (experiment["uploaded"] as bool);
      notifyListeners();
      if (!experimentState.value.experimentUploaded) {
        debugPrint("Previous experiment failed to upload, Retrying Upload...");
        await elementaService.uploadActivity();
      }
    } else {
      debugPrint("Experiment has never been saved before");
    }
  }

  void multiSelectedNote(NoteModel note) {
    experimentState.value.selectingState = SelectingState.multi;
    notifyListeners();
  }

  void switchProtocols(int index) async {
    if (index == -1 ||
        experimentState.value.experimentModel.protocols.length < 2) {
      return;
    } else {
      experimentState.value.loadingState = LoadingState.waiting;
      // Save old selected step in protocol model
      experimentState
          .value
          .experimentModel
          .protocols[experimentState.value.protocolIndex]
          .selectedProtocolStep = experimentState.value.selectedStep;
      loadProtocol(index);

      experimentState.value.loadingState = LoadingState.done;
      notifyListeners();
    }
  }

  void cancelMultiSelect() {
    notesService.notes.forEach((n) => n.isMultiSelected = false);
    experimentState.value.selectingState = SelectingState.single;
    notifyListeners();
  }

  void flipView() {
    experimentState.value.singleView = !experimentState.value.singleView;
    notifyListeners();
  }

  void scrollToStep() async {
    await Future.delayed(Duration(milliseconds: 100), () {
      itemScrollController.scrollTo(
          index: experimentState.value.selectedStep,
          duration: Duration(milliseconds: 300));
    });
  }

  void manuallyStopIntentRecognizer() {
    ActivityService.activityChannel.invokeMethod("stopASR");
  }

  void syncProtocolsWithServer() async {
    try {
      experimentState.value.protocolSyncedState = LoadingState.syncing;
      notifyListeners();
      bool jobDone = await notebookAPI
          .syncProtocolsWithServer(experimentState.value.experimentModel);
      if (jobDone == true) {
        print("DONE");
        experimentState.value.protocolSyncedState = LoadingState.done;
        notificationService.notifyClientSuccess(context, "Protocol synced!");
      } else {
        print("Failed to upload..");
        experimentState.value.protocolSyncedState = LoadingState.error;
        notificationService.notifyClientError(
            context, "Protocol failed syncing!");
      }
    } on PlatformException catch (ex) {
      print(ex.message);
      experimentState.value.protocolSyncedState = LoadingState.error;
      notificationService.notifyClientError(
          context, "Protocol failed syncing!");
    } finally {
      notifyListeners();
    }
  }

  void sendToEln() async {
    var allNotesSent = notesService.checkIfAllNotesSent();
    if (!allNotesSent) {
      try {
        experimentState.value.sendToElnState = LoadingState.waiting;
        notesService.countNoteWords();
        notifyListeners();
        bool jobDone = await notebookAPI
            .sendNotesToServer(experimentState.value.experimentModel);
        if (jobDone == true) {
          userStatsService.incrementTimeSaved(notesService.timeSaved);
          userStatsService.incrementPaperSaved(notesService.paperSaved);
          //@TODO: Inject tableController into confirmEln widget using context
          settingsService.getAPI() == "LabOperator"
              ? print('job done')
              : showDialog(
                  context: context,
                  builder: (context) => ConfirmEln(experimentController: this));
          saveableQueryExecuted(true);
        } else {
          print("Failed to upload..");
        }
      } on PlatformException catch (ex) {
        print(ex.message);
      } finally {
        experimentState.value.sendToElnState = LoadingState.done;
        notifyListeners();
      }
    } else {
      notificationService.notifyClientSuccess(
          context, "All notes already sent!");
    }
  }

  bool showNotesFab() {
    if (experimentState.value.selectingState == SelectingState.multi) {
      return false;
    } else if (experimentState.value.sendToElnState == LoadingState.waiting) {
      return false;
    } else {
      return true;
    }
  }

  openCalculationOverlay(String text) async {
    showDialog(
        context: context,
        builder: (context) => CalculationOverlay(
            experimentController: this, calculationText: text));
  }

  Future<void> willMakePhoto() async {
    var response = await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => PhotoNoteOverlay(key: UniqueKey()),
    );
    if (response != "fail") {
      debugPrint("Picture captured.");
      saveableQueryExecuted(true);
      var imageNote = NoteModel.fromImage(response);
      if (settingsService.getAPI() == "SciNote") {
        imageNote.protocolID = experimentState.value.protocolModel.id;
        print(
            "CURRENT PROTOCOL ID! ${experimentState.value.protocolModel.id};");
      }
      notesService.notes.add(imageNote);
      // CHECK FOR OCR NOTE
      if (response[2] == true) {
        experimentState.value.genericNotesLoadingState = LoadingState.waiting;
        notifyListeners();
        debugPrint("Scanning for text with OCR..");
        var rawOcr = await analyzeImageWithAzure(response[0]);
        if (rawOcr['data'] != '') {
          print(rawOcr['data']);
          var ocrNote = NoteModel.fromText(rawOcr['data']);
          ocrNote.isOcrNote = true;
          notesService.notes.add(ocrNote);
        }
      }
    }
    timelineService.photoTaken();
    elementaService.createEvent('photo_note', {});
    experimentState.value.genericNotesLoadingState = LoadingState.done;
    update();
  }

  Future<Map<String, dynamic>> analyzeImageWithAzure(String filePath) async {
    String apiKey = EnvironmentVariables.azureOcrKey;
    String endpoint =
        'https://elementa-ocr.cognitiveservices.azure.com/'; // Replace with your endpoint
    String ocrUrl =
        '$endpoint/computervision/imageanalysis:analyze?api-version=2024-02-01&features=read,'; // Ensure the API version matches your Azure setup

    try {
      final file = File(filePath);
      final bytes = await file.readAsBytes();
      final response = await http.post(
        Uri.parse(ocrUrl),
        headers: {
          'Content-Type': 'application/octet-stream', // Binary image data
          'Ocp-Apim-Subscription-Key': apiKey, // Azure Vision API Key
        },
        body: bytes,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> result = jsonDecode(response.body);
        var cleanText = extractAllText(result);
        return {
          'success': true,
          'data': cleanText,
        };
      } else {
        print('Error: ${response.statusCode} - ${response.body}');
        return {
          'success': false,
          'message': 'Error: ${response.statusCode} - ${response.body}',
        };
      }
    } catch (e) {
      print('Error during Vision API call: $e');
      return {
        'success': false,
        'message': 'Exception: $e',
      };
    }
  }

  String extractAllText(Map<String, dynamic> azureResponse) {
    // Check if the readResult exists
    if (!azureResponse.containsKey('readResult') ||
        azureResponse['readResult'] == null ||
        !azureResponse['readResult'].containsKey('blocks')) {
      return '';
    }
    // Extract blocks from the readResult
    final blocks = azureResponse['readResult']['blocks'] as List;

    // Flatten lines and join all text
    final allText = blocks.expand((block) {
      final lines = block['lines'] as List;
      return lines.map((line) => line['text']);
    }).join(' ');

    return allText;
  }

  Future<bool?> showConfirmGoBackDialog(BuildContext context) async {
    return await showDialog<bool>(
      context: context,
      barrierDismissible: false, // Prevents dismissing by tapping outside
      builder: (BuildContext context) => ConfirmGoBack(),
    );
  }

  void openCycleTrackerOverlay() {
    showDialog(
      context: context,
      builder: (context) => const CycleTrackerOverlay(),
    );
  }

  void closeCycleTrackerOverlay() {
    if (cycleTrackerService.overlayOpen) {
      cycleTrackerService.reset();
      Navigator.of(context).pop();
    }
  }
}
