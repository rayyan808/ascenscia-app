import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:elementa/app/app_constants.dart';
import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/data/api/protocol_api.dart';
import 'package:elementa/app/data/models/experiment_model.dart';
import 'package:elementa/app/services/notes_service.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:get_storage/get_storage.dart';
import 'package:media_info/media_info.dart';
import 'package:path_provider/path_provider.dart';
import 'package:elementa/app/data/models/note_model.dart';
import 'package:elementa/app/data/models/protocol_model.dart';
import 'package:elementa/app/modules/experiment/views/components/confirm_eln.dart';
import 'package:elementa/app/modules/experiment/views/components/confirm_go_back.dart';
import 'package:elementa/app/routes/app_pages.dart';
import 'package:elementa/app/utilities/audioConvertor.dart';
import 'package:get/get.dart';

class ExperimentController extends GetxController {
  NotesService notesService = Get.find<NotesService>();
  ProtocolApi protocolApi = Get.find<ProtocolApi>();
  int selectedIndex = 0;
  int selected_StepNumber = -1;
  FlutterSoundRecorder _myRecorder = FlutterSoundRecorder();
  bool available = false;
  late StreamSubscription<NoteModel> notesServiceStream;
  bool spokestackState = false;
  late String targetAudioFilePath;
  List<NoteModel> get notes => notesService.notes;
  late NoteModel currentNote = new NoteModel(audioFile: "initial", description: "initial");
  List<ProtocolModel> protocols = [];
  late ExperimentModel experimentModel;
  LoadingState loadingState = LoadingState.waiting;
  LoadingState sendToElnState = LoadingState.done;
  bool wasStepNote = false;
  var noteAudio;
  final MediaInfo _mediaInfo = MediaInfo();
   static const activityChannel = const MethodChannel('elementa.api/spokestack');
   static const bufferChannel = const BasicMessageChannel('elementa.api/audioBuffer', const BinaryCodec());
  @override
  void onReady() async {
    experimentModel = Get.arguments as ExperimentModel;
    getProtocols();
    activityChannel.setMethodCallHandler(activityMethodCallHandler);
   // bufferChannel.setMessageHandler(bufferHandler);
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
    spokestackState = false;
    notesServiceStream.cancel();
    super.onClose();
  }
  void speakTTS(String s) async
  {
    try {
      activityChannel.invokeMethod("TTS", s);
    } on PlatformException catch (e) {
      print("[TTS] ERROR INVOKING TTS CHANNEL: "+ e.message.toString());
    }
  }
  void notifyClient(String s) async
  {
    await Future.delayed(Duration(seconds: 1));
      Get.snackbar("Elementa info", s,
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
      case "getNoteText":
        notifyClient("Flutter received ASR Data");
        var data = methodCall.arguments as String;
        print("[FLUTTER] Adding Text to Note: " + data);
        currentNote.description = data;
        break;
      case "notifyClient":
        notifyClient(methodCall.arguments.toString());
        break;
      case "invokeProtocol":
        notifyClient("Protocol: " + methodCall.arguments.toString());
        print("[FLUTTER] invokeProtocol called with argument: " + methodCall.arguments);
        return _performProtocolCommand(methodCall.arguments.toString()); //@TODO: We return a string for TTS to play on success

      case "getNoteAudioPath":
        print("[FLUTTER] Audio Path given by Native: " + methodCall.arguments);
        currentNote.audioFile = methodCall.arguments;
        break;
      case "finishNote":
        print("Writing Note with text: " + currentNote.description + "and file path: " + currentNote.audioFile);
        return addNote();
        //startRecording();

      case "makeAStepNote":
        //@TODO: Connect makeAStepNote Flutter
        //_performMakeAStepNote();
        break;
      case "jump":
       return  _performJump(methodCall.arguments);
      case "steps":
        print("[FLUTTER] This function fires the step case");
        return _performNavigateStep(methodCall.arguments);
        break;
      case "fallback":
        //@TODO: Implement fallback Flutter
        return "Nothing";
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
        spokestackState = true;
      await Future.delayed(Duration(seconds: 1));
      notifyClient("Spokestack activated.");
      } else {

        print("[BUILD-ERROR]: Spokestack build response was not successful");
        spokestackState = false;
        await Future.delayed(Duration(seconds: 1));
        notifyClient("Invalid spokestack response.");
    }
    } on PlatformException catch (err) {
      print(err.message);
      notifyClient(err.message!);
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
    await activityChannel.invokeMethod("closeSpokestack", null);
    print("Spokestack closed.");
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
    await Get.toNamed(Routes.NOTE, arguments: note);
    update(); //@TODO: what does this update function do?
  }
  /* Experiment View toggles the selected experiment
  * Index 0 => Experiment
  * Index 1 => Notes */
  void changeTab(int index) {
    selectedIndex = index;
    if(selectedIndex == 0 && spokestackState == false){
        notifyClient("Entering Speech Region");
        activityChannel.invokeMethod("startSpokestack", null);
        spokestackState = true;
    } else if(selectedIndex == 1 && spokestackState == true){
      notifyClient("Entering Non-Speech Region");
      activityChannel.invokeMethod("closeSpokestack", null);
      spokestackState = false;
    }
    update();
  }
  /*========== */
  void _performNotesCommand(String slotValue) async {
    String action = slotValue;
    if (action == 'make') {
      speakTTS("What is your note?");
      //@TODO: Handle what is your note
    }
  }
  /*============== MAKE A STEP NOTE ================*/
  void _performMakeAStepNote() {
      if (selected_StepNumber < 0) {
        speakTTS("You can't make a step note until you start the protocol.");
        return;
      }
      wasStepNote = true;
      speakTTS("What is your step note?");
      //@TODO: Handle what is your step note
    }
  /*================ PERFORM JUMP TO STEP ===================*/
  Future<String> _performJump(int stepValue) async{
    if(stepValue == null){
      print("[FLUTTER] Recieved UNDEFINED JUMP VALUE");
    } else {
      selected_StepNumber = stepValue;
      update();
    }
    return "You jumped to " + stepValue.toString();
  }
  // This is for the invokeProtocol intent (so basically starting the experiment)
  Future<String> _performProtocolCommand(String slotValue) async {
    var returnVal = "error in perform protocol";
    if (slotValue == 'start') {
      selected_StepNumber = 0;
      if(protocols.isNotEmpty) {
        update();
        returnVal = protocols[selected_StepNumber].description.toString();
      } else {
        notifyClient("There are no protocols.");
        returnVal =  "There are no protocols";
      }
    } else if(slotValue == 'stop'){
      notifyClient("Stop Protocol not implemented.");
      returnVal =  "Stop not implemented";
      //@TODO: Implement Stop Protocol
    }
    return returnVal;
  }

  /*======= NAVIGATE TO A STEP IN PROTOCOL =============*/
  Future<String> _performNavigateStep(String navigations) async {
    var returnVal = "error in navigation step";
    if (navigations == 'Next') {
      selected_StepNumber++;
      if (selected_StepNumber >= protocols.length) {
        selected_StepNumber = protocols.length - 1;
        update();
        returnVal =  "No more steps.";
      }

      update();
      if (protocols[selected_StepNumber].description != null)
        //voiceAssistantService.speak(protocols[selected_StepNumber].description);
      returnVal =  protocols[selected_StepNumber].description.toString();
    }
    if (navigations == 'Previous') {
      selected_StepNumber--;
      update();
      if (selected_StepNumber < -1) {
        selected_StepNumber = -1;
        returnVal =  "No protocol selected.";
      } else {
        if (protocols[selected_StepNumber].description != null)
          returnVal = protocols[selected_StepNumber].description.toString();
      }
    }
    if (navigations == 'Repeat') {
      if (protocols[selected_StepNumber].description != null)
        returnVal = protocols[selected_StepNumber].description.toString();
    }
    return returnVal;
  }

  /* Append the current note into list of notes */
  Future<String> addNote() async {
   /* if (selected_StepNumber > -1) {
      descrip = protocols[selected_StepNumber].description;
    }*/
    currentNote.isStepNote = wasStepNote;
    currentNote.stepNumber = selected_StepNumber;
    notesService.addNote(currentNote);
    update();
    currentNote = new NoteModel(audioFile: "initial", description: "initial");
    return("Your note was added.");
  }
  bool protocolHaveStarted() {
    if ((notes.length ?? 0) > 0 || selected_StepNumber != -1) {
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
    Map<String, dynamic>? experiment = box.read(
        "${AppConstants.expirementStorage}-${experimentModel.experimentID}");
    if (experiment != null) {
      selected_StepNumber = experiment["selectedProtcol"];
      notesService.notes = (experiment["notes"] as List)
          .map((e) => NoteModel.fromJson(e))
          .toList();
    }
    update();
  }
}
