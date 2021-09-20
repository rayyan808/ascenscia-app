import 'dart:async';
import 'dart:convert' as JSON;
import 'dart:io';
import 'dart:math';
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
  double confidence = 0;
  bool available = false;
  late StreamSubscription<NoteModel> notesServiceStream;
  bool spokestackState = false;
  late String targetAudioFilePath;
  List<NoteModel> get notes => notesService.notes;
  late NoteModel currentNote =
      new NoteModel(audioFile: "initial", description: "initial", confidence: 0);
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
    activityChannel.invokeMethod("shutdownSpokestack");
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
        var data = methodCall.arguments as String;
        currentNote.description = data;
        break;
      case "notifyClient":
        notifyClient(methodCall.arguments.toString());
        break;
      case "invokeProtocol":
        return _performProtocolCommand();
      case "getNoteAudioPath":
        currentNote.audioFile = methodCall.arguments;
        break;
      case "finishNote":
        return addNote();
      case "getConf":
        getNoteConfidence(methodCall.arguments.toString());
        currentNote.confidence = confidence;
        print("in the get Conf" + currentNote.confidence.toString());
        break;
      case "makeANote":
        return _performMakeANote();
      case "makeAStepNote":
        return _performMakeAStepNote();
      case "jump":
        return _performJump(methodCall.arguments as int);
      case "next":
        return _performNextStep();
      case "previous":
        return _performPreviousStep();
      case "repeat":
        return _performRepeatStep();
      case "fallback":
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
      var result = await Get.dialog(
          ConfirmGoBack()); //Confirm Return value syntax of getm.dialog
      print("value of result: " + result.toString());
      if (result == true) {
        await saveExperiment();
        //@TODO: Code smell: Replace this with an await saveExperiment
        //await Future.delayed(Duration(milliseconds: 300)); //Remove this after testing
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
    update();
    if (selectedIndex == 0 && spokestackState == false) {
      notifyClient("Entering Speech Region");
      activityChannel.invokeMethod("startSpokestack", null);
      //@TODO: Add callback/result.succcess callbacks for confirmation + Throw
      spokestackState = true;
    } else if (selectedIndex == 1 && spokestackState == true) {
      notifyClient("Entering Non-Speech Region");
      activityChannel.invokeMethod("closeSpokestack", null);
      //@TODO: Add callback/result.succcess callbacks for confirmation + Throw
      spokestackState = false;
    }
  }

  /*============== MAKE A NOTE ================*/
  Future<String> _performMakeANote() async {
    return "What is your note?";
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
  Future<String> _performJump(int? slotValue) async {
    if (slotValue == null) {
      // //@TODO Link to sentry
      // print("[FLUTTER] Recieved UNDEFINED JUMP VALUE");
      // notifyClient("Did not recognize your jump value.");
      return "Did not recognize your jump value.";
    } else {
      if (slotValue > protocols.length) {
        return "Invalid step number";
      }
      selectedStep = slotValue -1;
      print(selectedStep);
      print(slotValue);
      update();
      return protocols[selectedStep].description.toString();
    }
  }

  // This is for the invokeProtocol intent (so basically starting the experiment)
  Future<String> _performProtocolCommand() async {
    var returnVal = "error in perform protocol";
    selectedStep = 0;
    if (protocols.isNotEmpty) {
      update();
      returnVal = protocols[selectedStep].description.toString();
    } else {
      notifyClient("This protocol is empty");
      returnVal = "This protocol is empty";
    }
    return returnVal;
  }

  /*======= NAVIGATE TO NEXT STEP IN PROTOCOL =============*/
  Future<String> _performNextStep() async {
    var returnVal = "Navigation step was not valid";
    selectedStep++;
    update();
    if (selectedStep >= protocols.length) {
      selectedStep = protocols.length - 1;
      returnVal = "No more steps.";
    } else {
      returnVal = protocols[selectedStep].description.toString();
    }
    return returnVal;
  }

  /*======= NAVIGATE TO PREVIOUS STEP IN PROTOCOL =============*/
  Future<String> _performPreviousStep() async {
    var returnVal = "Navigation step was not valid";
    selectedStep--;
    update();
    if (selectedStep < -1) {
      selectedStep = -1;
      returnVal = "No protocol selected.";
    } else {
      returnVal = protocols[selectedStep].description.toString();
    }
    return returnVal;
  }

  /*======= REPEAT STEP IN PROTOCOL =============*/
  Future<String> _performRepeatStep() async {
    var returnVal = "Navigation step was not valid";
    returnVal = protocols[selectedStep].description.toString();
    return returnVal;
  }

  /* Append the current note into list of notes */
  Future<String> addNote() async {
    /* if (selected_StepNumber > -1) {
      descrip = protocols[selected_StepNumber].description;
    }*/
    print("in the add note statement the confidence was" + currentNote.confidence.toString());
    currentNote.isStepNote = wasStepNote;
    currentNote.stepNumber = selectedStep;
    notesService.addNote(currentNote);
    update();
    resetNote();
    return ("Your note was added.");
  }

  resetNote() {
    currentNote = new NoteModel(audioFile: "initial", description: "initial", confidence: 0);
    wasStepNote = false;
  }

  bool protocolHaveStarted() {
    if ((notes.length) > 0 || selectedStep != -1) {
      return true;
    }
    return false;
  }

 getNoteConfidence(String? rawString){
    Map<String, dynamic> jsonConf = JSON.jsonDecode(rawString!);
    var conf1 = jsonConf['NBest'][0]['Confidence'];
    var conf2 = jsonConf['NBest'][1]['Confidence'];
    var conf3 = jsonConf['NBest'][2]['Confidence'];
    var conf4 = jsonConf['NBest'][3]['Confidence'];
    var conf5 = jsonConf['NBest'][4]['Confidence'];
    print("this is the conf ${jsonConf['NBest']}");
    var conf = roundDouble(((conf1 + conf2 + conf3 + conf4 + conf5) / 5 ), 3);
    print (conf);
    print (conf.runtimeType);
    confidence = conf;
    print(confidence);
    print("in the note confidence,the value of confidence is" + confidence.toString());
    update();
    return conf;
  }

  // Used to keep the decimals to 3 max in the confidence levels
  double roundDouble(double value, int places){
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
    GetStorage box = GetStorage();
    var notesJson = notes.map((e) {
      return e.toJson();
    }).toList();
    await box.write(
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
}


