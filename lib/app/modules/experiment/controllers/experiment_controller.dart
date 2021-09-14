import 'dart:async';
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
import 'package:elementa/app/data/models/protocol_model.dart';
import 'package:elementa/app/modules/experiment/views/components/confirm_eln.dart';
import 'package:elementa/app/modules/experiment/views/components/confirm_go_back.dart';
import 'package:elementa/app/routes/app_pages.dart';
import 'package:get/get.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

class ExperimentController extends GetxController {
  NotesService notesService = Get.find<NotesService>();
  ProtocolApi protocolApi = Get.find<ProtocolApi>();
  int selectedIndex = 0;
  int selectedStep = -1;
  bool available = false;
  late StreamSubscription<NoteModel> notesServiceStream;
  bool spokestackState = false;
  late String targetAudioFilePath;
  List<NoteModel> get notes => notesService.notes;
  late NoteModel currentNote =
      new NoteModel(audioFile: "initial", description: "initial");
  List<ProtocolModel> protocols = [];
  late ExperimentModel experimentModel;
  LoadingState loadingState = LoadingState.waiting;
  LoadingState sendToElnState = LoadingState.done;
  bool wasStepNote = false;
  var noteAudio;
  static const activityChannel = const MethodChannel('elementa.api/spokestack');
  static const bufferChannel = const BasicMessageChannel(
      'elementa.api/audioBuffer', const BinaryCodec());
  @override
  void onReady() async {
    experimentModel = Get.arguments as ExperimentModel;
    getProtocols();
    activityChannel.setMethodCallHandler(activityMethodCallHandler);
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
        print("[FLUTTER] invokeProtocol called with argument: " +
            methodCall.arguments);
        return _performProtocolCommand(methodCall.arguments.toString());
      case "makeANote":
        print("makeanote not implemented");
        //@TODO: Connect with Lirrys AudioCache-er
        break;
      case "getNoteAudioPath":
        print("[FLUTTER] Audio Path given by Native: " + methodCall.arguments);
        currentNote.audioFile = methodCall.arguments;
        break;
      case "finishNote":
        print("Writing Note with text: " +
            currentNote.description +
            "and file path: " +
            currentNote.audioFile);
        return addNote();
      case "makeAStepNote":
        return _performMakeAStepNote();
      case "jump":
        print("Flutter JUMP receieved: " + methodCall.arguments as String);
        return _performJump(methodCall.arguments as String);
      case "steps":
        print("[FLUTTER] This function fires the step case");
        return _performNavigateStep(methodCall.arguments);
      case "fallback":
        //@TODO: Implement fallback Flutter
        return "Nothing";
      default:
        return "Nothing";
    }
  }

  /*=============================================================================================================================================*/
  /*  Start up spokestack */
  Future<void> initVoiceAssistant() async {
    try {
      final String result = await activityChannel.invokeMethod('iniSpokestack');
      if (result == "spokestack_built") {
        print("[DEBUG]: Spokestack was built successfuly.");
        spokestackState = true;
        notifyClient("Spokestack activated.");
      } else {
        print("[BUILD-ERROR]: Spokestack build response was not successful");
        spokestackState = false;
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
    activityChannel.invokeMethod("closeSpokestack", null);
    print("Spokestack closed.");
    if (protocolHaveStarted()) {
      //@TODO: Refactor this shit
      var result = await Get.dialog(ConfirmGoBack());
      print("value of result: " + result.toString());
      if (result == true) {
        saveExperiment();
        //@TODO: Code smell: Replace this with an await saveExperiment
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
  void changeTab(int index) async {
    selectedIndex = index;
    if (selectedIndex == 0 && spokestackState == false) {
      notifyClient("Entering Speech Region");
      activityChannel.invokeMethod("startSpokestack", null);
      spokestackState = true;
      try {
        var x = 0 / 0;
      } catch (exception, stackTrace) {
        await Sentry.captureException(
          exception,
          stackTrace: stackTrace,
        );
      }
    } else if (selectedIndex == 1 && spokestackState == true) {
      notifyClient("Entering Non-Speech Region");
      activityChannel.invokeMethod("closeSpokestack", null);
      spokestackState = false;
    }
    update();
  }

  /*============== MAKE A STEP NOTE ================*/
  Future<String> _performMakeAStepNote() async {
    if (selectedStep < 0) {
      return ("You can't make a step note until you start the protocol.");
    }
    wasStepNote = true;
    return "What is your step note?";
  }

  /*================ PERFORM JUMP TO STEP ===================*/
  Future<String> _performJump(String? slotValue) async {
    if (slotValue == null) {
      print("[FLUTTER] Recieved UNDEFINED JUMP VALUE");
      notifyClient("Did not recognize your jump value.");
      return "Did not recognize your jump value.";
    } else {
      print("[Flutter] Recieved jump: " + slotValue);
      var stepValue = convertStringToInt(slotValue);
      if (stepValue == -1) {
        return "Invalid step number";
      }
      selectedStep = stepValue;
      update();
      return protocols[selectedStep].description.toString();
    }
  }

  // This is for the invokeProtocol intent (so basically starting the experiment)
  Future<String> _performProtocolCommand(String? slotValue) async {
    var returnVal = "error in perform protocol";
    if (slotValue == null) {
      return "Protocol was null.";
    } else if (slotValue == 'start') {
      selectedStep = 0;
      if (protocols.isNotEmpty) {
        update();
        returnVal = protocols[selectedStep].description.toString();
      } else {
        notifyClient("There are no protocols.");
        returnVal = "There are no protocols";
      }
    } else if (slotValue == 'stop') {
      notifyClient("Stop Protocol not implemented.");
      returnVal = "Stop not implemented";
      //@TODO: Implement Stop Protocol
    }
    return returnVal;
  }

  /*======= NAVIGATE TO A STEP IN PROTOCOL =============*/
  Future<String> _performNavigateStep(String? navigations) async {
    var returnVal = "Navigation step was not valid";
    if (navigations == null) {
      return "Navigation step was null.";
    } else if (navigations == 'next') {
      selectedStep++;
      if (selectedStep >= protocols.length) {
        selectedStep = protocols.length - 1;
        update();
        returnVal = "No more steps.";
      }
      update();
      returnVal = protocols[selectedStep].description.toString();
    } else if (navigations == 'previous') {
      selectedStep--;
      update();
      if (selectedStep < -1) {
        selectedStep = -1;
        returnVal = "No protocol selected.";
      } else {
        returnVal = protocols[selectedStep].description.toString();
      }
    } else if (navigations == 'repeat') {
      returnVal = protocols[selectedStep].description.toString();
    }
    return returnVal;
  }

  /* Append the current note into list of notes */
  Future<String> addNote() async {
    /* if (selected_StepNumber > -1) {
      descrip = protocols[selected_StepNumber].description;
    }*/
    currentNote.isStepNote = wasStepNote;
    currentNote.stepNumber = selectedStep;
    notesService.addNote(currentNote);
    update();
    resetNote();
    return ("Your note was added.");
  }

  resetNote() {
    currentNote = new NoteModel(audioFile: "initial", description: "initial");
    wasStepNote = false;
  }

  bool protocolHaveStarted() {
    if ((notes.length) > 0 || selectedStep != -1) {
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
        {"selectedProtcol": selectedStep, "notes": notesJson});
  }

  void loadExperiment() {
    GetStorage box = GetStorage();
    Map<String, dynamic>? experiment = box.read(
        "${AppConstants.expirementStorage}-${experimentModel.experimentID}");
    if (experiment != null) {
      selectedStep = experiment["selectedProtcol"];
      notesService.notes = (experiment["notes"] as List)
          .map((e) => NoteModel.fromJson(e))
          .toList();
    }
    update();
  }

  int convertStringToInt(String str) {
    var list2 = [
      'zero',
      'one',
      'two',
      'three',
      'four',
      'five',
      'six',
      'seven',
      'eight',
      'nine',
      'ten'
    ];
    // var result = list.indexOf(str);
    // if(result == -1) {
    var list = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '10', '0'];
    var result = list2.indexOf(str) - 1;
    // }
    return result;
  }
}
