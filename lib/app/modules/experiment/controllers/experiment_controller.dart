import 'dart:async';
import 'dart:convert' as JSON;
import 'dart:convert';
import 'dart:io' as io;
import 'dart:math';
import 'package:elementa/app/app_config.dart';
import 'package:elementa/app/data/api/notebook_api.dart';
import 'package:elementa/app/data/models/protocol_model.dart';
import 'package:elementa/app/data/models/sample_model.dart';
import 'package:elementa/app/data/models/state_model.dart';
import 'package:elementa/app/data/models/timeline_event_model.dart';
import 'package:elementa/app/modules/experiment/views/components/photo_note_overlay.dart';
import 'package:elementa/app/modules/home/controllers/home_controller.dart';
import 'package:elementa/app/services/elementa_service.dart';
import 'package:elementa/app/services/notification_service.dart';
import 'package:elementa/app/services/platform_service.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:elementa/app/services/timeline_service.dart';
import 'package:elementa/app/services/user_stats_service.dart';
import 'package:flutter/services.dart';
import 'package:elementa/app/app_constants.dart';
import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/data/api/protocol_api.dart';
import 'package:elementa/app/data/models/experiment_model.dart';
import 'package:elementa/app/services/notes_service.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:elementa/app/data/models/note_model.dart';
import 'package:elementa/app/modules/experiment/views/components/confirm_eln.dart';
import 'package:elementa/app/modules/experiment/views/components/confirm_go_back.dart';
import 'package:elementa/app/routes/app_pages.dart';
import 'package:get/get.dart';
import 'package:elementa/app/services/network_service.dart';
import 'package:path_provider/path_provider.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

class ExperimentController extends GetxController {
  UserStatsService userStatsService = Get.find<UserStatsService>();
  PlatformService platformService = Get.find<PlatformService>();
  NotesService notesService = Get.find<NotesService>();
  NetworkService networkService = Get.find<NetworkService>();
  NotificationService notificationService = Get.find<NotificationService>();
  SettingsService settingsService = Get.find<SettingsService>();
  TimelineService timelineService = Get.put(TimelineService());
  HomeController homeController = Get.find<HomeController>();
  ElementaService elementaService = Get.find<ElementaService>();
  NotebookAPI notebookAPI = Get.find<NotebookAPI>();
  ProtocolApi protocolApi = Get.put(ProtocolApi());
  int selectedIndex = 0;
  int selectedStep = -1;
  int transcribeCount = 1;
  int untranscribedNotesBadge = 0;
  bool singleView = false;
  int timerTime = 0;
  String timerString = "";
  String experimentName = "";
  int protocolIndex = 0;
  bool isMultiView = true;
  double confidence = 0;
  bool available = false;
  late StreamSubscription<NoteModel> notesServiceStream;
  late String targetAudioFilePath;
  List<NoteModel> get notes => notesService.notes;
  late ProtocolModel protocolModel;
  List<SampleModel> samples = [];
  late NoteModel currentNote = new NoteModel(
      audioFile: "initial", description: "initial", confidence: 0);
  late StateModel androidState = new StateModel(
      selectedStep: -1,
      didModifyExperiment: false,
      protocol: new ProtocolModel(descriptions: []),
      samples: []);
  late ExperimentModel experimentModel;
  final ItemScrollController itemScrollController = ItemScrollController();
  LoadingState loadingState = LoadingState.waiting;
  LoadingState sendToElnState = LoadingState.done;
  LoadingState transcriptionState = LoadingState.waiting;
  SelectingState selectingState = SelectingState.single;
  /*=============== STATE VARIABLES ===========*/
  bool wasStepNote = false;
  bool speechActive = false;
  bool didModifyExperiment = false;
  bool spinnerState = false;
  bool notesAreTranscribed = true;
  bool stopButton = false;
  int untranscribedNotesCount = 0;
  /*==============================================*/
  var noteAudio;
  static const activityChannel = const MethodChannel('elementa.api/spokestack');
  static const bufferChannel = const BasicMessageChannel(
      'elementa.api/audioBuffer', const BinaryCodec());
  @override
  void onReady() async {
    notesService.reset();
    // timelineService.reset()
    activityChannel.setMethodCallHandler(activityMethodCallHandler);
    experimentModel = Get.arguments as ExperimentModel;
    protocolModel = experimentModel.protocols[protocolIndex];
    loadProtocol(protocolIndex);
    experimentName = experimentModel.name;
    // Set the wakeword model
    String wakeword = settingsService.getWakeword();
    var x = await activityChannel.invokeMethod("setWakeword", wakeword);
    if (x == false) {
      notifyClient('Error loading wakeword, trigger with button only');
    }
    // Set the language through the activity channel
    activityChannel.invokeMethod("setLanguage", settingsService.getLanguage());
    activityChannel.invokeMapMethod(
        "setLanguageTTS", settingsService.getTTSLanguage());
    await getSamples();
    loadExperiment();
    notesServiceStream = notesService.controller.stream.listen((event) {
      update();
    });
  }

  @override
  void onClose() {
    notesServiceStream
        .cancel(); //@TODO: Add check to see if notesServiceStream was initialized, otherwise no need to cancel null object
    super.onClose();
  }

  void speakTTS(String s) async {
    try {
      activityChannel.invokeMethod("TTS", s);
    } on PlatformException catch (e) {
      print("[TTS] ERROR INVOKING TTS CHANNEL: " + e.message.toString());
    }
  }

  void notifyClient(String s) async {
    await Future.delayed(Duration(seconds: 1));
    Get.snackbar("Elementa info", s,
        backgroundColor: UiConstants.primaryColor,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM);
  }

  getSamples() async {
    try {
      samples =
          await notebookAPI.notebookInterface!.getSamples(experimentModel);
    } on FormatException catch (e) {
      loadingState = LoadingState.error;
      ErrorConfig.errorMessage = e.message;
    } on Exception catch (e) {
      loadingState = LoadingState.empty;
      ErrorConfig.errorMessage = e.toString();
      notifyClient(e.toString());
    } catch (_) {
      loadingState = LoadingState.empty;
      ErrorConfig.errorMessage = e.toString();
      notifyClient(e.toString());
    }
    if (samples.length > 0) {
      androidState.samples = samples;
      print("Samples loaded!");
    }
  }

  /* Traverse through the ExperimentModel to obtain the correct Protocol, either the first (and only) element or at the index provided*/
  void loadProtocol([int? index]) async {
    loadingState = LoadingState.waiting;
    update();
    if (Get.parameters['index'] != null) {
      protocolIndex = int.parse(Get.parameters['index']!);
      print("LOADED INDEX: $protocolIndex");
    }
    protocolModel = experimentModel.protocols[protocolIndex];
    loadingState = LoadingState.done;
    initVoiceAssistant(protocolModel);
    update();
    if (io.Platform.isAndroid) {
      platformService.startService();
      androidState = StateModel(
          selectedStep: -1,
          didModifyExperiment: false,
          protocol: protocolModel,
          samples: []);
    }
    /*else {
      //We entered the controller through singular protocol selection
      protocolApi
          .getAll(experimentModel)
          .then(
              (value) => {
                    if (value.descriptions.length > 0) //Protocol API returned a valid model
                      {
                        loadingState = LoadingState.done,
                        protocolModel = value,
                        // LANGUAGE SETTINGS
                        initVoiceAssistant(value)
                      }
                    else
                      {loadingState = LoadingState.empty}
                  },
              onError: (error) => {
                    loadingState = error is io.SocketException
                        ? LoadingState.noInternet
                        : LoadingState.error,
                    ErrorConfig.errorMessage = error.toString()
                  })
          .whenComplete(() => update());
    }*/
  }

  void saveableQueryExecuted(bool value) {
    this.didModifyExperiment = true;
  }

  void resetBackend() async {
    androidState.selectedStep = selectedStep;
    androidState.pendingNotes = [];
    androidState.didModifyExperiment = didModifyExperiment;
    await activityChannel.invokeMethod(
        "loadState", jsonEncode(androidState.toJson()));
  }

  /* State Management Front-End Updater ANDROID ONLY
  Recieves the current state model from the back-end and updates the UI state accordingly. */
  void updateState(state) {
    var decode = jsonDecode(state);
    didModifyExperiment = decode['didModifyExperiment'];
    selectedStep = decode['selectedStep'];
    print("DECODING BACKEND TIMELINE EVENTS..");
    dynamic backendTimelineEvents = decode['timelineEvents'];
    timelineService.updateTimeline(backendTimelineEvents);
    // Also update the state for saving
    androidState.selectedStep = selectedStep;
    if (selectedStep > 0) {
      scrollToStep();
    }
    update();
    List<dynamic> pendingNotes = decode['pendingNotes'];
    var len = pendingNotes.length;
    print("New untranscribed count: $len PENDINGNOTES: $pendingNotes");
    untranscribedNotesBadge += pendingNotes.length;
    for (var i = 0; i < len; i++) {
      var x = decode['pendingNotes'][i];
      NoteModel newNote = NoteModel.fromNativeJson(x);
      notesService.addNote(newNote);
      update();
    }
    update();
    resetBackend();
  }

  /*================================================= METHOD HANDLERS FOR API ========================================================== */
  /*This function handles the Callback between Native Code and Dart  */
  Future<dynamic> activityMethodCallHandler(MethodCall methodCall) async {
    switch (methodCall.method) {
      case "isInternetAvailable":
        var val = methodCall.arguments as bool;
        if (val == false) {
          loadingState = LoadingState.noInternet;
          ErrorConfig.errorMessage = "You are not connected to the internet";
          update();
        } else {
          loadingState = LoadingState.done;
          update();
        }
        break;
      case "toggleSpeechActive":
        var toggleVal = methodCall.arguments as bool;
        speechActive = toggleVal;
        update();
        break;
      case "toggleSpinner":
        var toggleVal = methodCall.arguments as bool;
        spinnerState = toggleVal;
        update();
        break;
      case "toggleStopButton":
        var toggleVal = methodCall.arguments as bool;
        stopButton = toggleVal;
        update();
        break;
      case "updateTimer":
        timerTime = methodCall.arguments as int;
        timerString = formatMinutesSeconds(timerTime);
        update();
        break;
      case "getNoteText":
        var data = methodCall.arguments as String;
        currentNote.description = data;
        break;
      case "notifyClient":
        notifyClient(methodCall.arguments.toString());
        break;
      case "selectedStep":
        var old = selectedStep;
        selectedStep = methodCall.arguments;
        if (io.Platform.isAndroid) androidState.selectedStep = selectedStep;
        didModifyExperiment = true;
        userStatsService.addProtocolStepCount();
        update();
        break;
      case "makeNoteWithAudioPath":
        currentNote.audioFile = methodCall.arguments["audioFile"] as String;
        print("HJBFwiufkaj0");
        if (io.Platform.isAndroid) {
          //If user has an android device, the values are passed from the backend state object
          bool? isStepVal = methodCall.arguments["isStepNote"];
          currentNote.timeStamp = methodCall.arguments["timeStamp"];
          if (isStepVal != null && isStepVal == true) {
            currentNote.isStepNote = isStepVal;
            currentNote.stepNumber = methodCall.arguments["stepNumber"];
          } else {
            currentNote.stepNumber = -2;
          }
        } else {
          //If user has an iOS device, the values are stored within the flutter variables
          currentNote.timeStamp = DateTime.now().toString();
          currentNote.stepNumber = wasStepNote ? selectedStep : -2;
          currentNote.isStepNote = wasStepNote;
        }
        print("GOT STEP NR: \n");
        print(" ${currentNote.stepNumber}");
        currentNote.description = "";
        currentNote.transcriptState = NoteModelTranscriptState.waiting;
        notesService.addNote(currentNote);
        untranscribedNotesBadge++;
        io.Platform.isIOS
            ? timelineService.noteComplete(
                currentNote.stepNumber, currentNote.timeStamp)
            : timelineService.noteComplete(
                currentNote.stepNumber + 1, currentNote.timeStamp);
        update();
        resetNote();
        break;
      case "sampleSearch": //iOS only
        return _performSampleSearch(methodCall.arguments as int);
      case "updateTranscript":
        var x = methodCall.arguments["description"] as String;
        var path = methodCall.arguments["audioFile"] as String;
        print("Updating transcript of $path with $x");
        NoteModel y = notesService.notes
            .firstWhere((element) => element.audioFile == path);
        y.description = x;
        y.transcriptState = NoteModelTranscriptState.done;
        notesService.sendToElementa(y.audioFile, y.description);
        if (notesService.notes.last.transcriptState ==
            NoteModelTranscriptState.done) {
          transcriptionState = LoadingState.done;
        }
        update();
        break;
      case "updateState":
        updateState(methodCall.arguments);
        break;
      case "startProtocol":
        return _performProtocolCommand();
      case "getNoteAudioPath":
        currentNote.audioFile = methodCall.arguments;
        io.Platform.isAndroid
            ? androidState.didModifyExperiment = true
            : didModifyExperiment = true;
        break;
      case "finishNote":
        return addNote();
      case "getConf":
        if (methodCall.arguments.toString() != "iOS") {
          getNoteConfidence(methodCall.arguments.toString());
          currentNote.confidence = confidence;
        } else {
          currentNote.confidence = 0.8;
        }
        break;
      case "makeANote":
        return _performMakeANote();
      case "makeAStepNote":
        return _performMakeAStepNote();
      case "jump":
        return _performJump(extractJumpValue(methodCall.arguments as String));
      case "next":
        return _performNextStep();
      case "help":
        return _performHelp();
      case "previous":
        return _performPreviousStep();
      case "repeat":
        return _performRepeatStep();
      case "setTimer":
        return _performSetTimer(
            extractJumpValue(methodCall.arguments as String));
      case "fallback":
        return "Nothing";
      default:
        return "Nothing";
    }
  }

  /*=============================================================================================================================================*/
  /*  Start up assisant */
  Future<void> initVoiceAssistant(ProtocolModel procs) async {
    try {
      if (io.Platform.isAndroid) {
        androidState = StateModel(
            didModifyExperiment: false,
            protocol: procs,
            selectedStep: selectedStep,
            samples: samples);
        var json = androidState.toJson();
        print("Loading State Model..");
        activityChannel.invokeMethod("loadState", jsonEncode(json));
      } else {
        print("Loading Protocol Models..");
        protocolModel = procs;
        samples = samples;
      }
      activityChannel.invokeMethod("startVoiceAssistant");
    } on PlatformException catch (err) {
      print(err.message);
      notifyClient(err.message!);
    }
  }

  String formatMinutesSeconds(int totalSeconds) {
    final duration = Duration(seconds: totalSeconds);
    final minutes = duration.inMinutes;
    final seconds = totalSeconds % 60;

    final minutesString = '$minutes'.padLeft(2, '0');
    final secondsString = '$seconds'.padLeft(2, '0');
    return '$minutesString:$secondsString';
  }

  transcribeAllNotes() async {
    transcribeCount = 1;
    // var untranscribedNotes = notes
    //     .where((note) => note.transcriptState != NoteModelTranscriptState.done);
    // untranscribedNotesCount = untranscribedNotes.length;
    for (var i = 0; i < notes.length; i++) {
      if (notes[i].isImage == false) {
        if (notes[i].transcriptState != NoteModelTranscriptState.done) {
          print(notes[i]);
          print('note ${i}');
          await getNoteTranscript(notes[i]);
        }
      }
    }
    // untranscribedNotes.forEach((element) async {
    //   await getNoteTranscript(element);
    // });
  }

  Future<bool> checkIfNotesAreTranscribed() async {
    for (var note in notes) {
      if (note.isImage == false) {
        if (note.transcriptState == NoteModelTranscriptState.waiting) {
          print('some notes are not transcribed yet..');
          return false;
        }
      }
    }
    return true;
  }

  void sendToEln() async {
    try {
      sendToElnState = LoadingState.waiting;
      update();
      switch (await settingsService.getAPI()) {
        case "RSpace":
          bool jobDone = await notesService
              .sendNotesToServerRSpace(experimentModel.experimentID);
          if (jobDone == true) Get.dialog(ConfirmEln());
          break;
        case "ElabJournal":
          bool jobDone =
              await notesService.sendToServer(experimentModel.experimentID);
          if (jobDone == true) Get.dialog(ConfirmEln());
          break;
        case "LabFolder":
          bool jobDone =
              await notesService.sendToServerLabFolder(experimentModel);
          if (jobDone == true) Get.dialog(ConfirmEln());
          break;
        case "Google":
          bool jobDone =
              await notesService.sendToServerGoogleDrive(experimentModel);
          if (jobDone == true) Get.dialog(ConfirmEln());
          break;
        default:
      }
    } catch (ex) {
      print(ex);
    } finally {
      sendToElnState = LoadingState.done;
      elementaService.createEvent('send_to_eln', {});
      update();
    }
  }

  Future<void> willMakePhoto() async {
    var response = await Get.dialog(
        PhotoNoteOverlay()); //Confirm Return value syntax of getm.dialog
    if (response != "fail") {
      print("Picture captured.");
      didModifyExperiment = true;
      notes.add(NoteModel.fromImage(response));
    }
    timelineService.photoTaken(DateTime.now().toString());
    elementaService.createEvent('photo_note', {});
    update();
  }

  Future<void> willExitExperiment() async {
    loadingState = LoadingState.waiting;
    update();

    if (androidState.didModifyExperiment || didModifyExperiment) {
      var result = await Get.dialog(
          ConfirmGoBack()); //Confirm Return value syntax of getm.dialog
      if (result == true) {
        //Save & Exit
        await saveExperiment();
        stopVoiceAssisant();
        releaseExperimentResources();
        Get.offAndToNamed(Routes.HOME);
      } else if (result == false) {
        //Exit
        stopVoiceAssisant();
        releaseExperimentResources();
        Get.offAndToNamed(Routes.HOME);
      } else {
        //Cancel
        loadingState = LoadingState.done;
        update();
      }
    } else {
      //Exit
      stopVoiceAssisant();
      releaseExperimentResources();
      Get.offAndToNamed(Routes.HOME);
    }
  }

  void releaseExperimentResources() {
    timelineService.reset();
    experimentModel.protocols = [];
  }

  //@TODO: Add native callback confirmation on resource release
  void stopVoiceAssisant() async {
    activityChannel.invokeMethod("stopVoiceAssistant", null);
    io.Platform.isAndroid
        ? activityChannel.invokeMethod("releaseAzure", null)
        : activityChannel.invokeMethod("releaseResources", null);
  }

  Future<void> getNoteTranscript(NoteModel noteModel) async {
    io.Platform.isAndroid
        ? androidState.didModifyExperiment = true
        : didModifyExperiment = true;
    noteModel.transcriptState = NoteModelTranscriptState.loading;
    var audioPath = noteModel.audioFile;
    if (io.Platform.isIOS) {
      final io.Directory? directory = await getApplicationDocumentsDirectory();
      var filename = noteModel.audioFile.substring(
          noteModel.audioFile.lastIndexOf(io.Platform.pathSeparator));
      audioPath = directory!.path + io.Platform.pathSeparator + filename;
      audioPath = audioPath.substring(1);
    }
    var result =
        await activityChannel.invokeMethod("transcribeNote", audioPath);
    print("Note Transcription Response.");
    untranscribedNotesCount--;
    var x = result as String;
    noteModel.description = x;
    noteModel.transcriptState = NoteModelTranscriptState.done;
    notesService.sendToElementa(noteModel.audioFile, noteModel.description);
    if (notesService.notes.last.transcriptState ==
        NoteModelTranscriptState.done) {
      transcriptionState = LoadingState.done;
    }
    transcribeCount++;
    update();
  }

  void onMicTap() {
    spinnerState = true;
    update();
    activityChannel.invokeMethod("overrideWakeword", null);
    elementaService.createEvent('override_wakeword', {});
  }

  void onStopButtonTap() {
    stopButton = false;
    update();
    activityChannel.invokeMethod("stopNote", null);
    elementaService.createEvent('stop_note_manually', {});
  }

  void onStopTTSTap() {
    activityChannel.invokeMethod("stopTTS", null);
    update();
  }

  void onNoteTap(NoteModel note) async {
    await Get.toNamed(Routes.NOTE, arguments: note);
    update();
  }

  /* Experiment View toggles the selected experiment
  * Index 0 => Experiment
  * Index 1 => Samples
  * Index 2 => Notes
  * Index 3 => Timeline */
  Future<void> changeTab(int index) async {
    if (selectedIndex == 2 && index != selectedIndex) {
      //Exiting notes
      AppConstants.exoPlayerChannel.invokeMethod("stopAudio");
    }
    selectedIndex = index;
    update();
    if (selectedIndex == 0) {
      print("Starting Voice Assistant..");
      activityChannel.invokeMethod("startVoiceAssistant", null);
      //@TODO: Add callback/result.succcess callbacks for confirmation + Throw
    } else if (selectedIndex == 2) {
      isMultiView = true;
      update();
      untranscribedNotesBadge = 0;
      print("Stopping Voice Assisant..");
      activityChannel.invokeMethod("stopVoiceAssistant", null);
      notesAreTranscribed = await checkIfNotesAreTranscribed();
      if (notesAreTranscribed == false) {
        transcriptionState = LoadingState.waiting;
        await transcribeAllNotes();
        notesAreTranscribed = true;
      } else {
        transcriptionState = LoadingState.done;
      }
      //@TODO: Add callback/result.succcess callbacks for confirmation + Throw
    } else if (selectedIndex == 1 || selectedIndex == 3) {
      isMultiView = true;
      update();
      //willExitExperiment();
    }
  }

  /*============== SAMPLE SEARCH ==============*/
  Future<String> _performSampleSearch(int index) async {
    if (samples.length == 0) {
      return "I can't find any samples for this experiment";
    }
    if (index > -1 && index <= samples.length) {
      timelineService.sampleSearched(index, DateTime.now().toString());
      return "Your sample with name ${samples[index].name} is in ${samples[index].location}, ${samples[index].locationBox}, ${samples[index].locationDrawer}, position ${samples[index].locationPosition}";
    } else {
      return "Invalid sample number";
    }
  }

  /*============== MAKE A NOTE ================*/
  Future<String> _performMakeANote() async {
    return "What is your note?";
  }

  /*============== MAKE A STEP NOTE ================*/
  Future<String> _performMakeAStepNote() async {
    if (selectedStep < 0) {
      return "You can't make a step note until you start the protocol.";
    }
    wasStepNote = true;
    return "What is your step note?";
  }

  /*================ PERFORM JUMP TO STEP ===================*/
  Future<String> _performJump(int? slotValue) async {
    saveableQueryExecuted(true);
    var old = selectedStep;
    int len = protocolModel.descriptions.length;
    if (slotValue == null) {
      return "I can't recognize this number.";
    } else {
      if (slotValue > len || slotValue - 1 < 0) {
        return "I can't find a step with this number";
      } else if (selectedStep < 0) {
        return "You did not start the protocol yet.";
      }
      selectedStep = slotValue - 1;
      userStatsService.addProtocolStepCount();
      io.Platform.isIOS
          ? timelineService.stepComplete(
              old + 1, selectedStep + 1, DateTime.now().toString())
          : timelineService.stepComplete(
              old, selectedStep, DateTime.now().toString());
      if (isMultiView == true) {
        scrollToStep();
      }
      update();
      return protocolModel.descriptions[selectedStep];
    }
  }

  void onLongPressProtocolStep(int step) async {
    selectedStep = step;
    if (isMultiView == true) {
      scrollToStep();
      saveableQueryExecuted(true);
    }
    update();
    if (io.Platform.isAndroid) {
      androidState.selectedStep = step;
      await activityChannel.invokeMethod(
          "loadState", jsonEncode(androidState.toJson()));
    }
    // TODO: WHEN ITS ANDROID, LET THE STATEMODEL KNOW
    update();
    print(step);
  }

  /*================ PERFORM SET TIMER iOS ONLY ===================*/
  Future<String> _performSetTimer(int? slotValue) async {
    if (slotValue == null) {
      return "I can't recognize this number.";
    } else {
      timelineService.timerSet(
          "Timer set for $slotValue", DateTime.now().toString());
      var alarm = await countDown(slotValue);
      return alarm;
    }
  }

  Future<String> countDown(int timerSeconds) {
    // Imagine that this function is more complex and slow.
    return Future.delayed(
        Duration(minutes: timerSeconds), () => 'Your timer has finished');
  }

  // This is for the startProtocol intent (so basically starting the experiment)
  Future<String> _performProtocolCommand() async {
    saveableQueryExecuted(true);
    selectedStep = 0;
    if (protocolModel.descriptions.isNotEmpty) {
      timelineService.protocolStarted(DateTime.now().toString());
      activityChannel.invokeMethod("protocolStarted");
      return protocolModel.descriptions[selectedStep];
    } else {
      notifyClient("This experiment doesn't have a protocol.");
      return "This experiment doesn't have a protocol.";
    }
  }

  /*======= NAVIGATE TO NEXT STEP IN PROTOCOL iOS ONLY =============*/
  Future<String> _performNextStep() async {
    if (selectedStep < 0) {
      return "You did not start the protocol yet.";
    }
    saveableQueryExecuted(true);
    selectedStep++;
    userStatsService.addProtocolStepCount();
    update();
    if (selectedStep >= protocolModel.descriptions.length) {
      selectedStep = protocolModel.descriptions.length - 1;
      return "There are no steps after this one.";
    } else {
      io.Platform.isIOS
          ? timelineService.stepComplete((selectedStep + 1) - 1,
              selectedStep + 1, DateTime.now().toString())
          : timelineService.stepComplete(
              selectedStep - 1, selectedStep, DateTime.now().toString());
      if (isMultiView == true) {
        scrollToStep();
      }
      update();
      return protocolModel.descriptions[selectedStep];
    }
  }

  /*======= NAVIGATE TO PREVIOUS STEP IN PROTOCOL iOS ONLY =============*/
  Future<String> _performPreviousStep() async {
    if (selectedStep < 0) {
      return "You did not start the protocol yet.";
    }
    saveableQueryExecuted(true);
    var returnVal = "";
    if (selectedStep == 0) {
      returnVal = "There are no steps before this one.";
    } else {
      selectedStep--;
      userStatsService.addProtocolStepCount();
      io.Platform.isIOS
          ? timelineService.stepComplete((selectedStep + 1) + 1,
              selectedStep + 1, DateTime.now().toString())
          : timelineService.stepComplete(
              selectedStep + 1, selectedStep, DateTime.now().toString());
      if (isMultiView == true) {
        scrollToStep();
      }
      update();
      returnVal = protocolModel.descriptions[selectedStep];
    }
    return returnVal;
  }

  /*======= REPEAT STEP IN PROTOCOL =============*/
  Future<String> _performRepeatStep() async {
    if (selectedStep < 0) {
      return "You did not start the protocol yet.";
    }
    return protocolModel.descriptions[selectedStep];
  }

  /*======= HELP COMMAND =============*/
  Future<String> _performHelp() async {
    return "I can help you in a lot of ways.. First you have to start your experiment by saying Start Protocol.. Navigate your protocol with the commands Next Previous and Repeat.. You can also jump to a step by saying Jump to.. followed by the step you want to navigate to.. Make notes by saying Make a note... or Make a note on a certain step by saying make a step note..   You can always check the help section, which is on the top right of this screen. I hope you have a wonderful experiment!";
  }

  /* Append the current note into list of notes iOS ONLY */
  Future<String> addNote() async {
    saveableQueryExecuted(true);
    print("in the add note statement the confidence was" +
        currentNote.confidence.toString());
    currentNote.isStepNote = wasStepNote;
    //currentNote.stepNumber = androidState.selectedStep;
    notesService.addNote(currentNote);
    //networkService.uploadFile(currentNote.audioFile, currentNote.description);
    update();
    resetNote();
    return ("Your note was added.");
  }

  resetNote() {
    currentNote = new NoteModel(
        audioFile: "initial", description: "initial", confidence: 0);
    wasStepNote = false;
  }

  void clearAllNotes() {
    notesService.clearAllNotes();
    update();
  }

  getNoteConfidence(String? rawString) {
    Map<String, dynamic> jsonConf = JSON.jsonDecode(rawString!);
    var conf1 = jsonConf['NBest'][0]['Confidence'];
    var conf2 = jsonConf['NBest'][1]['Confidence'];
    var conf3 = jsonConf['NBest'][2]['Confidence'];
    var conf4 = jsonConf['NBest'][3]['Confidence'];
    var conf5 = jsonConf['NBest'][4]['Confidence'];
    var conf = roundDouble(((conf1 + conf2 + conf3 + conf4 + conf5) / 5), 3);
    confidence = conf;
    print("in the note confidence,the value of confidence is" +
        confidence.toString());
    update();
    return conf;
  }

  // Used to keep the decimals to 3 max in the confidence levels
  double roundDouble(double value, int places) {
    num mod = pow(10.0, places);
    return ((value * mod).round().toDouble() / mod);
  }

  // IF INDEX OF NOTES IS INCREASED, OR PROTOCOL STEPS HAVE CHANGED IN COMPARISON TO THE START SET TO TRUE
  // bool didModifyExperiment(){
  //   if (){
  //     return true;
  //   }
  //   return false;
  // }

  Future<void> saveExperiment() async {
    var experimentReference = await settingsService.getAPI() == "Google"
        ? experimentModel.studyID
        : experimentModel.experimentID;
    GetStorage box = GetStorage();
    var notesJson = notes.map((e) {
      return e.toJson();
    }).toList();
    var timelineJson = timelineService.events.map((e) {
      return e.toJson();
    }).toList();
    await box.write("${AppConstants.expirementStorage}-$experimentReference", {
      "protocolStep":
          io.Platform.isAndroid ? androidState.selectedStep : selectedStep,
      "notes": notesJson,
      "timeline": timelineJson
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
      update();
    } else {
      print("Experiment has never been saved before");
    }
  }

  void multiSelectedNote(NoteModel note) {
    note.isMultiSelected = !note.isMultiSelected;
    selectingState = SelectingState.multi;
    update();
  }

  void cancelMultiSelect() {
    for (var note in notes) {
      note.isMultiSelected = false;
    }
    selectingState = SelectingState.single;
    update();
  }

  void deleteMultipleNotes() {
    notes.removeWhere((element) => element.isMultiSelected);
    selectingState = SelectingState.single;
    update();
  }

  void flipView() {
    singleView = !singleView;
    update();
  }

  void scrollToStep() {
    itemScrollController.scrollTo(
        index: selectedStep, duration: Duration(milliseconds: 400));
  }

// TAKES THE JSON AND FINDS AND CONVERTS THE STEP NR TO AN INT //

  int? extractJumpValue(argument) {
    final body = json.decode(argument);
    var stepNrString = body['entities'][0]['resolution']['value'].toString();
    var stepNr = int.parse(stepNrString);
    return stepNr;
  }
}
