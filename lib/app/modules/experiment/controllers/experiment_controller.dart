import 'dart:async';
import 'dart:async';
import 'dart:convert';
import 'dart:core';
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
import 'package:ascenscia/app/modules/experiment/state/experiment_state.dart';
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
  final ItemScrollController itemScrollController = ItemScrollController();
  NotebookAPI notebookAPI = getIt<NotebookAPI>();
  static const bufferChannel =
      const BasicMessageChannel('ascenscia.api/audio', const BinaryCodec());
  late StreamSubscription<InternetStatus> listener;
  late StreamSubscription<NoteModel> notesServiceStream;

  late RestorableExperimentState experimentState;
  late BuildContext context;

  ExperimentController(
      BuildContext context, RestorableExperimentState _experimentState) {
    this.context = context;
    this.experimentState = _experimentState;
    experimentState.value.loadingState = LoadingState.waiting;
    notifyListeners();
    final experimentData =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    experimentState.value.experimentModel =
        ExperimentModel.fromJson(experimentData);
    experimentState.addListener(() {
      notifyListeners();
    });
    print("IN EXPERIMENT");
    if (experimentState.value.experimentModel.protocols.isEmpty) {
      experimentState.value.loadingState = LoadingState.empty;
      notifyListeners();
      return;
    }
    experimentState.value.protocolModel = experimentState
        .value.experimentModel.protocols[experimentState.value.protocolIndex];
    onReady();
    /*================== Internet Listener Stream =============================*/
    listener = InternetConnection()
        .onStatusChange
        .listen((InternetStatus status) async {
      switch (status) {
        case InternetStatus.connected:
          if (experimentState.value.loadingState == LoadingState.noInternet) {
            initVoiceAssistant(
                await loadProtocol(experimentState.value.protocolIndex));
            notificationService.notifyClientSuccess(
                context, "Internet connected!");
            platformService.setIsInternetAvailable(true);
            if (experimentState.value.selectedIndex == 0 ||
                experimentState.value.selectedIndex == 1) {
              notificationService.playLocalAudio('audio/internetrestored.wav');
            }
            experimentState.value.loadingState = LoadingState.done;
            notifyListeners();
          }
          break;
        case InternetStatus.disconnected:
          platformService.setIsInternetAvailable(false);
          experimentState.value.loadingState = LoadingState.noInternet;
          notificationService.notifyClientError(
              context, "Internet failed. Auto-saving progress!");
          saveExperiment();
          platformService.stopProtocolMode();
          notifyListeners();
          if (experimentState.value.selectedIndex == 0 ||
              experimentState.value.selectedIndex == 1) {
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
    experimentState.value.loadingState = LoadingState.waiting;
    notifyListeners();
    if (io.Platform.isAndroid) {
      bool serviceStarted = await platformService.startService();
      if (!serviceStarted) {
        throw "Service failed to start.";
      }
      debugPrint("Platform service await complete.");
    }
    // Set the voice speed
    voiceService.invokeMethod("setVoiceSpeed", settingsService.getVoiceSpeed());
    notesService.assignExperimentController(this);
    notesService.reset();
    // timelineService.reset()
    elementaService.incrementExperimentViews();
    experimentState.value.currentAPI = settingsService.getAPI();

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
    voiceService.latchExperimentController(this);
    protocolAPIService.latchExperimentController(this);
    flutterUIService.latchExperimentController(this);

    // IF THERE IS NO PROTOCOL SECTION
    if (experimentState.value.protocolModel.descriptions[0].textContent ==
        "NO PROTOCOL FOUND") {
      experimentState.value.emptyProtocol = true;
      protocolAPIService.invokeMethod("setNoProtocolMode", true);
    } else {
      experimentState.value.emptyProtocol = false;
      protocolAPIService.invokeMethod("setNoProtocolMode", false);
    }

    await initVoiceAssistant(
        await loadProtocol(experimentState.value.protocolIndex));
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
    experimentState.value.loadingState = LoadingState.done;
    notifyListeners();
  }

  /*
  void onClose() {
    super.onClose();
    listener.cancel();
    notesServiceStream.cancel();
  }*/

  createProtocolNamesList() {
    experimentState.value.experimentModel.protocols.forEach((element) {
      experimentState.value.protocolNamesList.add(element.name.toString());
    });
  }

  createTableNamesList() {
    experimentState.value.experimentModel.tables.forEach((element) {
      experimentState.value.tablesNamesList.add(element.name.toString());
    });
  }

  TableModel getTableModel(int index) {
    return experimentState.value.experimentModel.tables[index];
  }

  openTable(TableModel tableModel, bool autoLoad, bool lockedScreen) async {
    await platformService.stopProtocolMode();
    Navigator.restorablePushNamed(context, Routes.TABLE,
        arguments: [tableModel, autoLoad, lockedScreen]);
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
  Future<ProtocolModel> loadProtocol([int? index]) async {
    experimentState.value.protocolModel = experimentState
        .value.experimentModel.protocols[experimentState.value.protocolIndex];
    return experimentState.value.protocolModel;
  }

  void saveableQueryExecuted(bool value) async {
    this.experimentState.value.didModifyExperiment = true;
    await saveExperiment();
  }

  /*=============================================================================================================================================*/
  /*  Start up assisant */
  Future<void> initVoiceAssistant(ProtocolModel procs) async {
    debugPrint("initVoiceAssisant");
    try {
      await getSamples().then((_) async => {
            {
              experimentState.value.protocolModel = procs,
              experimentState.value.selectedStep =
                  experimentState.value.selectedStep
            },
            notifyListeners(),
            setupLanguageValues(),
            await platformService
                .startProtocolMode(settingsService.getLuisAppID()),
            experimentState.value.voiceModeActive = true,
          });
    } on PlatformException catch (err) {
      print(err.message);
      notificationService.notifyClient(context, err.message!);
    }
    return;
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

  Future<void> willExitExperiment() async {
    experimentState.value.loadingState = LoadingState.waiting;
    notifyListeners();
    elementaService.addTimelineToActivity(timelineService.events);
    try {
      var response = await elementaService.uploadActivity();
      experimentState.value.experimentUploaded =
          response.statusCode == 201 ? true : false;
    } catch (e) {
      print("Failed to Upload Activity. Saving locally..");
      //@TODO: Local Storage system
    }
    if (experimentState.value.didModifyExperiment) {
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
        experimentState.value.loadingState = LoadingState.done;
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
  * Index 3 => Timeline */
  Future<void> changeTab(int index) async {
    if (experimentState.value.selectedIndex == 2 &&
        index != experimentState.value.selectedIndex) {
      //Exiting notes
      AppConstants.audioChannel.invokeMethod("stopAudio");
    }
    experimentState.value.selectedIndex = index;
    notifyListeners();
    if (experimentState.value.selectedIndex == 0) {
      await voiceAssistantSwitcher(true);
      //@TODO: Add callback/result.succcess callbacks for confirmation + Throw
    } else if (experimentState.value.selectedIndex == 2) {
      experimentState.value.isMultiView = true;
      notifyListeners();

      notesService.untranscribedNotesAmount =
          experimentState.value.untranscribedNotesBadge;
      experimentState.value.untranscribedNotesBadge = 0;
      await voiceAssistantSwitcher(false);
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
      await voiceAssistantSwitcher(true);
      experimentState.value.isMultiView = true;
      notifyListeners();
      //willExitExperiment();
    } else if (experimentState.value.selectedIndex == 3) {
      await voiceAssistantSwitcher(false);
      experimentState.value.isMultiView = true;
      notifyListeners();
      //willExitExperiment();
    }
  }

  Future<void> voiceAssistantSwitcher(bool turnOn) async {
    if (turnOn == true) {
      if (!experimentState.value.voiceModeActive) {
        debugPrint("Starting Voice Assistant..");
        setupLanguageValues();
        experimentState.value.loadingState = LoadingState.waiting;
        notifyListeners();
        await platformService.startProtocolMode(settingsService.getLuisAppID());
        notificationService.notifyClientSuccess(
            context, "Voice mode turned on!");
        experimentState.value.voiceModeActive = true;
        experimentState.value.loadingState = LoadingState.done;
        notifyListeners();
      }
    } else {
      if (experimentState.value.voiceModeActive) {
        debugPrint("Stopping Voice Assisant..");
        experimentState.value.loadingState = LoadingState.waiting;
        notifyListeners();
        var result = await platformService.stopProtocolMode();
        if (!result) {
          notificationService.notifyClientError(
              context, "Failed to stop voice system");
          print("[unhandled] Stop Protocol Mode returned FALSE");
        } else {
          notificationService.notifyClientError(context,
              "Voice mode turned off! Return to the protocol or experimentState.value.samples tab to use your voice again.");
        }
        experimentState.value.voiceModeActive = false;
        experimentState.value.loadingState = LoadingState.done;
        notifyListeners();
      }
    }
  }

  void cancelTimer(int index) {
    protocolAPIService
        .invokeMethod("cancelTimer", {"index": index, "silentKill": false});
    switch (index) {
      case 1:
        experimentState.value.timerOneExpanded = false;
        break;
      case 2:
        experimentState.value.timerTwoExpanded = false;
        break;
      case 3:
        experimentState.value.timerThreeExpanded = false;
        break;
      default:
    }
    notifyListeners();
  }

  void cancelAllTimers() {
    debugPrint("CANCELLING ALL TIMERS..");
    if (experimentState.value.timerTime != 0) {
      experimentState.value.timerOneExpanded = false;
      protocolAPIService
          .invokeMethod("cancelTimer", {"index": 1, "silentKill": true});
    }
    if (experimentState.value.timerTimeTwo != 0) {
      experimentState.value.timerOneExpanded = false;
      protocolAPIService
          .invokeMethod("cancelTimer", {"index": 2, "silentKill": true});
    }
    if (experimentState.value.timerTimeThree != 0) {
      experimentState.value.timerOneExpanded = false;
      protocolAPIService
          .invokeMethod("cancelTimer", {"index": 3, "silentKill": true});
    }
  }

  void setTimerExpansion(int index) {
    switch (index) {
      case 1:
        experimentState.value.timerOneExpanded =
            !experimentState.value.timerOneExpanded;
        experimentState.value.timerTwoExpanded = false;
        experimentState.value.timerThreeExpanded = false;
        notifyListeners();
        break;
      case 2:
        experimentState.value.timerOneExpanded = false;
        experimentState.value.timerTwoExpanded =
            !experimentState.value.timerTwoExpanded;
        experimentState.value.timerThreeExpanded = false;
        notifyListeners();
        break;
      case 3:
        experimentState.value.timerOneExpanded = false;
        experimentState.value.timerTwoExpanded = false;
        experimentState.value.timerThreeExpanded =
            !experimentState.value.timerThreeExpanded;
        notifyListeners();
        break;
      default:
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
    note.isMultiSelected = !note.isMultiSelected;
    experimentState.value.selectingState = SelectingState.multi;
    notifyListeners();
  }

  void switchProtocols(int index) async {
    if (index == -1) {
      debugPrint("NO PROTOCOL NUMBER");
      return;
    } else if (experimentState.value.experimentModel.protocols.length < 2) {
      return;
    } else {
      experimentState.value.loadingState = LoadingState.waiting;
      // Save old selected step in protocol model
      experimentState
          .value
          .experimentModel
          .protocols[experimentState.value.protocolIndex]
          .selectedProtocolStep = experimentState.value.selectedStep;

      // Switch to new protocol
      experimentState.value.protocolIndex = index;

      // IF THERE IS NO PROTOCOL SECTION
      if (experimentState.value.experimentModel.protocols[index].descriptions[0]
              .textContent ==
          "NO PROTOCOL FOUND") {
        experimentState.value.emptyProtocol = true;
        protocolAPIService.invokeMethod("setNoProtocolMode", true);
      } else {
        experimentState.value.emptyProtocol = false;
        protocolAPIService.invokeMethod("setNoProtocolMode", false);
      }
      notifyListeners();

      //Switch selected step to new protocol step for code clarity
      print("SWITCH PROTOCOLS!!");
      experimentState.value.selectedStep = experimentState
          .value.experimentModel.protocols[index].selectedProtocolStep;
      initVoiceAssistant(
          experimentState.value.experimentModel.protocols[index]);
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

  void scrollToStep() {
    itemScrollController.scrollTo(
        index: experimentState.value.selectedStep,
        duration: Duration(milliseconds: 400));
  }

  void manuallyStopIntentRecognizer() {
    ActivityService.activityChannel.invokeMethod("stopASR");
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
          settingsService.getAPI() == "LabOperator"
              ? print('job done')
              : showDialog(
                  context: context, builder: (context) => ConfirmEln());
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
        imageNote.protocolID = experimentState.value.protocolModel.id;
        print(
            "CURRENT PROTOCOL ID! ${experimentState.value.protocolModel.id};");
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

  void onNoteTap(NoteModel note) async {
    Navigator.restorablePushNamed(context, Routes.NOTE,
        arguments: {'note': note, 'experiment_controller': this});
    notifyListeners();
  }
}
