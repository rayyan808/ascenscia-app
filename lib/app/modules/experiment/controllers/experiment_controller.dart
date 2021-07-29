import 'dart:async';
import 'dart:math';
import 'package:flutter/services.dart';
import 'dart:ui';
import 'package:elementa/app/app_constants.dart';
import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/data/api/protocol_api.dart';
import 'package:elementa/app/data/models/experiment_model.dart';
import 'package:elementa/app/services/notes_service.dart';
import 'package:elementa/app/services/voice_assistant_service.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:flutter_sound/public/flutter_sound_recorder.dart';
import 'package:get_storage/get_storage.dart';
import 'package:media_info/media_info.dart';
import 'package:path_provider/path_provider.dart';
import 'package:elementa/app/data/models/note_model.dart';
import 'package:elementa/app/data/models/protocol_model.dart';
import 'package:elementa/app/modules/experiment/views/components/confirm_eln.dart';
import 'package:elementa/app/modules/experiment/views/components/confirm_go_back.dart';
import 'package:elementa/app/routes/app_pages.dart';
import 'package:get/get.dart';
import 'package:picovoice/picovoice_error.dart';

class ExperimentController extends GetxController {
  VoiceAssistantService voiceAssistantService =
      Get.find<VoiceAssistantService>();
  NotesService notesService = Get.find<NotesService>();
  ProtocolApi protocolApi = Get.find<ProtocolApi>();
  int selectedIndex = 0;
  int selected_StepNumber = -1;
  FlutterSoundRecorder _myRecorder = FlutterSoundRecorder();
  bool available = false;
  StreamSubscription<NoteModel> notesServiceStream;

  String targetAudioFilePath;
  List<NoteModel> get notes => notesService.notes;
  List<ProtocolModel> protocols = [];
  ExperimentModel experimentModel;
  LoadingState loadingState = LoadingState.waiting;
  LoadingState sendToElnState = LoadingState.done;
  bool wasStepNote = false;
  final MediaInfo _mediaInfo = MediaInfo();
   static const activityChannel = const MethodChannel('elementa.api/spokestack');
   static const bufferChannel = const MethodChannel('elementa.api/audioBuffer');
  @override
  void onReady() async {
    experimentModel = Get.arguments as ExperimentModel;
    getProtocols();
    activityChannel.setMethodCallHandler(activityMethodCallHandler);
    bufferChannel.setMethodCallHandler(bufferMethodCallHandler);
    await initVoiceAssistant();
    notesService.reset();
    notesServiceStream = notesService.controller.stream.listen((event) {
      update();
    });
    loadExperiment();
  }

  @override
  void onClose() {
    activityChannel.invokeMethod("closeSpokestack");
    voiceAssistantService.stop();
    notesServiceStream.cancel();
    super.onClose();
  }

  void notifyClient(String s) async
  {
    await Future.delayed(Duration(seconds: 1));
      Get.snackbar("Elmenta info", s,
          backgroundColor: UiConstants.primaryColor,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM);
  } 
  void getProtocols() async {
    try {
      protocols = await protocolApi.getAll(experimentModel.experimentID);
      if (protocols.length > 0)
        loadingState = LoadingState.done;
      else
        loadingState = LoadingState.empty;
    } catch (ex) {
      loadingState = LoadingState.error;
    } finally {
      update();
    }
  } 
  /*================================================= METHOD HANDLERS FOR API ========================================================== */
  /*This function handles the Callback between Native Code and Dart  */
  Future<dynamic> activityMethodCallHandler(MethodCall methodCall) async {
    switch (methodCall.method) {
      case "wakeword_detected" :
        notifyClient("Wakeword detected.");
        break;
      case "notifyClient":
        notifyClient(methodCall.arguments);
        break;
      case "invokeProtocol":
        notifyClient("Protocol: " + methodCall.arguments);
        print("[FLUTTER] invokeProtocol called with argument: " + methodCall.arguments);
        _performProtocolCommand(methodCall.arguments);
        break;
      case "makeANote":
        notifyClient("Making Note");
        //startRecording();
        break;
      default:
        return "Nothing";
        break;
    }
  }
  /*This function handles the Callback between Native Code and Dart  */
  Future<dynamic> bufferMethodCallHandler(MethodCall methodCall) async {
    print('Buffer call invoked!');
    switch (methodCall.method) {
      case "getNoteAudio" :
        notifyClient("Flutter recieved Audio");
        var buffer = methodCall.arguments("audio");
        addNote(buffer);
        break;
      case "getNoteText":
        notifyClient("Flutter recieved ASR Data");
        var data = methodCall.arguments[0] as String;
        addNote(data);
        break;
      default:
        return "Nothing";
        break;
    }
  }
  /*=============================================================================================================================================*/
  /*  Start up spokestack */
  Future<void> initVoiceAssistant() async {
     try {
      final String result = await activityChannel.invokeMethod('iniSpokestack');
      if(result == "spokestack_built"){
        print("[DEBUG]: Spokestack was built successfuly.");
      await Future.delayed(Duration(seconds: 1));
      notifyClient("Spokestack activated.");
      } else {

        print("[BUILD-ERROR]: Spokestack build response was not successful");
        await Future.delayed(Duration(seconds: 1));
        notifyClient("Invalid spokestack response.");
     // voiceAssistantService.startAssistant(
       //   _wakeWordCallback, _inferenceCallback);
    }
    } on PlatformException catch (err) {
      print(err.message);
      notifyClient(err.message);
    }
  }
  void sendToEln() async {
    try {
      sendToElnState = LoadingState.waiting;
      update();
      bool result =
          await notesService.sendToServer(experimentModel.experimentID);
      if (result == true) Get.dialog(ConfirmEln());
    } catch (ex) {
      print(ex);
    } finally {
      sendToElnState = LoadingState.done;
      update();
    }
  }

  Future<void> willExitExperiment() async {
    if (protocolHaveStarted()) {
      var result = await Get.dialog(ConfirmGoBack());
      if (result == true) {
        saveExperiment();
        await Future.delayed(Duration(milliseconds: 300));
        Get.back();
      } else if (result == false) {
        Get.back();
      }
    } else
      Get.back();
  }

  void onNoteTap(NoteModel note) async {
    voiceAssistantService.pauseAssistant();
    await Get.toNamed(Routes.NOTE, arguments: note);
    voiceAssistantService.resumeAssistant();
    update();
  }

  void changeTab(int index) {
    selectedIndex = index;
    update();
  }
  /* This function contains the ASR output */
  _asrCallback() async {
    //@TODO: Implement
  }
  /* This funThe wake word has been detected, */
  _wakeWordCallback() async {
    // print(keywordIndex);
    voiceAssistantService.pauseAssistant();
    if (_myRecorder.isRecording == true) {
      voiceAssistantService.resetAssistant();
      await stopRecordingAndAddNote();
      wasStepNote = false;
    } else {
      //await voiceAssistantService.speak(_getRandomSenctenceForConfrimation());
      activityChannel.invokeMethod("TTS",_getRandomSenctenceForConfrimation());
    }
    voiceAssistantService.resumeAssistant();
  }
/* Voice Assisant throws this function when speech has been parsed
In our case, this method should be called after ASR data is passed back to the device
and has been run through our own NLU
  _inferenceCallback(Map<String, dynamic> inference) {
    print(inference);
    if (inference['isUnderstood']) {
      Map<String, String> slots = inference['slots'];
      if (inference['intent'] == 'steps') {
        _performStepsCommand(slots);
      }
      if (inference['intent'] == 'manageNotes') {
        _performNotesCommand(slots);
      }
      if (inference['intent'] == 'protcol') {
        _performProtocolCommand(slots);
      }
    } else {
      voiceAssistantService.speak(_getDeniedSencetnce());
    }
  }*/

  // This is for the make the note on a specific step
  void _performNotesCommand(Map<String, String> slots) async {
    String action = slots['note'];
    if (action == 'make') {
      //await voiceAssistantService.speak("What is your note?");
      activityChannel.invokeMethod("TTS", "What is your note?");
      startRecording();
    }
    if (action == 'make step') {
      if (selected_StepNumber < 0) {
        //await voiceAssistantService.speak("You cant make step note until you start the protocol");
        activityChannel.invokeMethod("TTS", "You can't make a step note until you start the protocol.");
        return;
      }
      wasStepNote = true;
      //await voiceAssistantService.speak("What is your step note?");
      activityChannel.invokeMethod("TTS", "What is your step note?");
      startRecording();
    }
  }

  // This is for the invokeProtocol intent (so basically starting the experiment)
  void _performProtocolCommand(String slotValue) async {
    if (slotValue == 'Start') {
      selected_StepNumber = 0;
      if(protocols.isNotEmpty) {
        //voiceAssistantService.speak(protocols[selected_StepNumber].description);
        activityChannel.invokeMethod("TTS", protocols[selected_StepNumber].description);
        update();
      } else {
        notifyClient("There are no protocols.");
      }
    } else if(slotValue == 'Stop'){
      notifyClient("Stop Protocol not implemented.");
      //@TODO: Implement Stop Protocol
    }
  }

  // This is  for the steps protocol (navigating through protocol steps)
  void _performStepsCommand(Map<String, String> slots) {
    String action = slots['step'];
    if (action == 'next') {
      selected_StepNumber++;
      if (selected_StepNumber >= protocols.length) {
        selected_StepNumber = protocols.length - 1;
        //voiceAssistantService.speak("No more steps.");
        activityChannel.invokeMethod("TTS", "No more steps.");
        update();
        return;
      }

      update();
      if (protocols[selected_StepNumber].description != null)
        //voiceAssistantService.speak(protocols[selected_StepNumber].description);
      activityChannel.invokeMethod("TTS", protocols[selected_StepNumber].description);
    }
    if (action == 'previous') {
      selected_StepNumber--;
      update();
      if (selected_StepNumber < -1)
        selected_StepNumber = -1;
      else {
        if (protocols[selected_StepNumber].description != null)
          //voiceAssistantService.speak(protocols[selected_StepNumber].description);
          activityChannel.invokeMethod("TTS",protocols[selected_StepNumber].description );
      }
    }
    if (action == 'repeat') {
      if (protocols[selected_StepNumber].description != null)
        //voiceAssistantService.speak(protocols[selected_StepNumber].description);
        activityChannel.invokeMethod("TTS",protocols[selected_StepNumber].description );
    }
  }

  // This is for the making a note intent, because it needs to start the ASR again.
  Future<bool> startRecording() async {
    try {
      var path = await getApplicationDocumentsDirectory();
      /* We initialize a new Audio Session and define the properties */
      await _myRecorder.openAudioSession(
          audioFlags: allowBlueTooth |
              allowBlueToothA2DP |
              iosMixWithOthers |
              outputToSpeaker);
      targetAudioFilePath = path.path +
          '/elemnta-note-${DateTime.now().millisecondsSinceEpoch.toString()}.wav';
      /* We can now start recording and assign the target File path and the encoding method (16-bit WAV) */
      await _myRecorder.startRecorder(
        toFile: targetAudioFilePath,
        codec: Codec.pcm16WAV,
      );
      return true;
    } catch (ex) {
      return false;
    }
  }

  Future<String> stopRecording() async {
    /* Close the recorder and then the audio session*/
    targetAudioFilePath = await _myRecorder.stopRecorder();
    await _myRecorder.closeAudioSession();
    /* Obtain metadeta about the newly ended session*/
    /*var info = await _mediaInfo.getMediaInfo(targetAudioFilePath);
    /* Calculate the duration that the session lasted for*/
    double newDuration = (int.parse(info['durationMs'].toString()) / 1000) - 1;
    /* Write this duration of audio to the targetAudioFilePath */
    await _myRecorder.cutRecorder(targetAudioFilePath, newDuration);
    _myRecorder.*/
    return targetAudioFilePath;
  }

  /* Finish recording, Create a new note, Append the Produced Audio File's PATH to the node */
  Future<void> stopRecordingAndAddNote() async {
    var file = await stopRecording();
    await voiceAssistantService.reInitializeAudioSession();
    String selected_StepDescription;
    if (selected_StepNumber > -1) {
      selected_StepDescription = protocols[selected_StepNumber]?.description;
    }
    notesService.addNote(new NoteModel(
        audioFile: file,
        isStepNote: wasStepNote,
        stepNumber: selected_StepNumber,
        stepDescription: selected_StepDescription));
    //await voiceAssistantService.speak("Your note is added.");
    activityChannel.invokeMethod("TTS","Your note is added");
    update();
  }
  /* Recieves the ASR data from Spokestack and creates a new Note Model, consequently adding it to the Notes Service Provider for Journal Upload*/
  void addNote(String asrData) async {
    String selected_StepDescription;
    if (selected_StepNumber > -1) {
      selected_StepDescription = protocols[selected_StepNumber]?.description;
    }
    notesService.addNote(new NoteModel(
        audioFile: asrData,
        isStepNote: wasStepNote,
        stepNumber: selected_StepNumber,
        stepDescription: selected_StepDescription));
  }
  String _getRandomSenctenceForConfrimation() {
    int maxNumber = AppConstants.sentences.length - 1;
    var index = (new Random()).nextInt(maxNumber);
    return AppConstants.sentences.elementAt(index);
  }

  String _getDeniedSencetnce() {
    int maxNumber = AppConstants.didntUnderstnadsentences.length - 1;
    var index = (new Random()).nextInt(maxNumber);
    return AppConstants.didntUnderstnadsentences.elementAt(index);
  }

  bool protocolHaveStarted() {
    if ((notes?.length ?? 0) > 0 || selected_StepNumber != -1) {
      return true;
    }
    return false;
  }

  void saveExperiment() {
    GetStorage box = GetStorage();
    var notesJson = notes.map((e) {
      return e.toJson();
    }).toList();
    box.write(
        "${AppConstants.expirementStorage}-${experimentModel.experimentID}",
        {"selectedProtcol": selected_StepNumber, "notes": notesJson});
  }

  void loadExperiment() {
    GetStorage box = GetStorage();
    Map<String, dynamic> expirement = box.read(
        "${AppConstants.expirementStorage}-${experimentModel.experimentID}");
    if (expirement != null) {
      selected_StepNumber = expirement["selectedProtcol"];
      notesService.notes = (expirement["notes"] as List)
          .map((e) => NoteModel.fromJson(e))
          .toList();
    }
    update();
  }
}
