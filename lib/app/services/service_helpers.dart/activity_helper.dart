import 'dart:convert';
import 'dart:io' as io;

import 'package:ascenscia/app/app_config.dart';
import 'package:ascenscia/app/app_constants.dart';
import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/models/note_model.dart';
import 'package:ascenscia/app/modules/tutorial/controllers/tutorial_controller.dart';
import 'package:ascenscia/app/services/activity_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';

extension ActivityHelper on ActivityService {
  /*================================================= METHOD HANDLERS FOR API ========================================================== */
  /*This function handles the Callback between Native Code and Dart  */
  Future<dynamic> activityMethodCallHandler(
    MethodCall methodCall,
  ) async {
    switch (methodCall.method) {
      case "predictLUIS":
        print("PREDICT LUIS FLUTTER");
        print(methodCall.arguments);
        var map = io.Platform.isIOS
            ? methodCall.arguments
            : (jsonDecode(methodCall.arguments)) as Map<String, dynamic>;
        print(map);
        print(map["query"]);
        print(map["luisAppID"]);
        return await predictLUIS(
            map["query"] as String, map["luisAppID"] as String);
      case "wakewordActivated":
        if (tutorialController.currentIndex == 1) {
          tutorialController.firstStepSuccess = true;
          tutorialController.update();
          await Future.delayed(Duration(seconds: 2));
          tutorialController.goToTab(2);
          tutorialController.update();
        } else if (tutorialController.currentIndex == 2) {
          tutorialController.succesFullActivations++;
          if (tutorialController.succesFullActivations == 1) {
            tutorialController.secondStepFirstActivation = true;
            speakTTS('${tutorialController.succesFullActivations.toString()}');
            tutorialController.update();
            setWakewordCatcher(false);
            setWakewordCatcher(true);
          } else if (tutorialController.succesFullActivations == 2) {
            tutorialController.secondStepSecondActivation = true;
            speakTTS('${tutorialController.succesFullActivations.toString()}');
            tutorialController.update();
            setWakewordCatcher(false);
            setWakewordCatcher(true);
          } else {
            tutorialController.secondStepThirdActivation = true;
            speakTTS('${tutorialController.succesFullActivations.toString()}');
            tutorialController.update();
            await Future.delayed(Duration(seconds: 2));
            setWakewordCatcher(false);
            tutorialController.update();
            tutorialController.goToTab(3);
          }
        }
        break;
      case "intentCaught":
        if (tutorialController.currentIndex == 4) {
          tutorialController.fourthStepSuccess = true;
          tutorialController.fourthStepSelectedStep = 0;
          tutorialController.update();
          speakTTS(
              'Awesome! Now I will narrate your first protocol step to you. In this case that would be "Practice with Ascenscia"');
          await Future.delayed(Duration(seconds: 8));
          setWakewordCatcher(false);
          tutorialController.goToTab(5);
          tutorialController.update();
        } else if (tutorialController.currentIndex == 5) {
          tutorialController.fifthStepSuccess = true;
          tutorialController.fifthStepSelectedStep = 1;
          tutorialController.update();
          speakTTS(
              'Amazing! In a real experiment I would say: Step 2: Learn more commands');
          await Future.delayed(Duration(seconds: 7));
          setWakewordCatcher(false);
          tutorialController.goToTab(6);
          tutorialController.update();
        } else if (tutorialController.currentIndex == 6) {
          tutorialController.sixthStepSuccess = true;
          tutorialController.sixthStepSelectedStep = 2;
          tutorialController.update();
          speakTTS(
              'You rock! In a real experiment I would say: Step 3: Make my life in the lab easy!');
          await Future.delayed(Duration(seconds: 7));
          setWakewordCatcher(false);
          tutorialController.goToTab(7);
          tutorialController.update();
        } else if (tutorialController.currentIndex == 9) {
          tutorialController.showNoteStopButton = true;
          tutorialController.update();
        }
        break;
      case "isInternetAvailable":
        var val = methodCall.arguments as bool;
        if (val == false) {
          experimentController.loadingState = LoadingState.noInternet;
          ErrorConfig.errorMessage = "You are not connected to the internet";
          experimentController.update();
        } else {
          experimentController.loadingState = LoadingState.done;
          experimentController.update();
        }
        break;
      case "toggleSpeechActive":
        var toggleVal = methodCall.arguments as bool;
        experimentController.speechActive = toggleVal;
        experimentController.update();
        break;
      case "toggleSpinner":
        var toggleVal = methodCall.arguments as bool;
        experimentController.spinnerState = toggleVal;
        experimentController.update();
        break;
      case "toggleStopButton":
        var toggleVal = methodCall.arguments as bool;
        experimentController.stopButton = toggleVal;
        experimentController.update();
        break;
      case "updateTimer":
        experimentController.timerTime = methodCall.arguments as int;
        experimentController.timerString =
            formatMinutesSeconds(experimentController.timerTime);
        experimentController.update();
        break;
      case "getNoteText":
        var data = methodCall.arguments as String;
        experimentController.currentNote.description = data;
        break;
      case "notifyClient":
        experimentController.notifyClient(methodCall.arguments.toString());
        break;
      case "selectedStep":
        var old = experimentController.selectedStep;
        experimentController.selectedStep = methodCall.arguments;
        if (io.Platform.isAndroid)
          experimentController.androidState.selectedStep =
              experimentController.selectedStep;
        experimentController.saveableQueryExecuted(true);
        userStatsService.addProtocolStepCount();
        experimentController.update();
        break;
      case "makeNoteWithAudioPath":
        bool tutorial = Get.isRegistered<TutorialController>();
        if (tutorial && tutorialController.currentIndex == 9) {
          tutorialController.tutorialNote.audioFile =
              methodCall.arguments["audioFile"] as String;
          await tutorialController
              .getNoteTranscript(tutorialController.tutorialNote);
          tutorialController.ninthStepSuccess = true;
          tutorialController.showNoteStopButton = false;
          tutorialController.update();
          speakTTS(
              "Success! Your note is transcribed and ready to see! Just click the button to continue.");
          tutorialController.audioPathReady = true;
          tutorialController.update();
        } else {
          var filePath = methodCall.arguments["audioFile"] as String;
          experimentController.currentNote.audioFile = filePath.substring(7);
          print("Flutter got ${methodCall.arguments["audioFile"]}");
          debugPrint("READING AUDIO FILE FOR LENGTH..");
          final player = AudioPlayer(); // Create a player
          final duration = await player.setUrl(// Load a URL
              filePath);
          experimentController.currentNote.audioLength = duration.toString();
          if (io.Platform.isAndroid) {
            //If user has an android device, the values are passed from the backend state object
            bool? isStepVal = methodCall.arguments["isStepNote"];
            experimentController.currentNote.timeStamp =
                methodCall.arguments["timeStamp"];
            if (isStepVal != null && isStepVal == true) {
              experimentController.currentNote.isStepNote = isStepVal;
              experimentController.currentNote.stepNumber =
                  methodCall.arguments["stepNumber"];
              experimentController.currentNote.protocolNumber =
                  experimentController.protocolIndex;
              experimentController.currentNote.protocolName =
                  experimentController
                      .protocolNamesList[experimentController.protocolIndex];

              // Add currentStepID to note for laboperator
              if (settingsService.getAPI() == "LabOperator") {
                experimentController.currentNote.labOperatorStepID =
                    int.parse(experimentController.currentStepID);
                experimentController.saveableQueryExecuted(
                    true); //Incase of failure during transcript
                notesService
                    .getNoteTranscript(experimentController.currentNote);
                experimentController.update();
              }
            } else {
              experimentController.currentNote.stepNumber = -2;
            }
          } else {
            //If user has an iOS device, the values are stored within the flutter variables
            experimentController.currentNote.timeStamp =
                DateTime.now().toString();
            experimentController.currentNote.stepNumber =
                experimentController.wasStepNote
                    ? experimentController.selectedStep
                    : -2;
            experimentController.currentNote.protocolNumber =
                experimentController.protocolIndex;
            experimentController.currentNote.protocolName = experimentController
                .protocolNamesList[experimentController.protocolIndex];
            experimentController.currentNote.isStepNote =
                experimentController.wasStepNote;
          }

          debugPrint("GOT STEP NR: \n");
          debugPrint(" ${experimentController.currentNote.stepNumber}");
          if (settingsService.getAPI() == "LabOperator") {
            experimentController.currentNote.labOperatorStepID =
                int.parse(experimentController.currentStepID);
            notesService.getNoteTranscript(experimentController.currentNote);
            experimentController.update();
          }

          experimentController.currentNote.description = "";
          experimentController.currentNote.transcriptState =
              NoteModelTranscriptState.waiting;
          notesService.addNote(experimentController.currentNote);
          experimentController.untranscribedNotesBadge++;
          io.Platform.isIOS
              ? timelineService
                  .noteComplete(experimentController.currentNote.stepNumber + 1)
              : timelineService.noteComplete(
                  experimentController.currentNote.stepNumber + 1);
          experimentController.update();
          experimentController.resetNote();
        }
        break;
      case "sampleSearch": //iOS only
        return _performSampleSearch(methodCall.arguments as int);
      case "switchProtocol":
        io.Platform.isIOS
            ? _performSwitchProtocol(methodCall.arguments as int)
            : experimentController.switchProtocols(methodCall.arguments as int);
        break;
      case "updateTranscript":
        var x = methodCall.arguments["description"] as String;
        var path = methodCall.arguments["audioFile"] as String;
        debugPrint("Updating transcript of $path with $x");
        NoteModel y = notesService.notes
            .firstWhere((element) => element.audioFile == path);
        y.description = x;
        y.transcriptState = NoteModelTranscriptState.done;
        notesService.sendToElementa(y.audioFile, y.description);
        if (notesService.notes.last.transcriptState ==
            NoteModelTranscriptState.done) {
          experimentController.transcriptionState = LoadingState.done;
        }
        experimentController.update();
        break;
      case "updateState":
        experimentController.updateState(methodCall.arguments);
        break;
      case "labOperatorSendNotes":
        debugPrint('sendingnotes');
        experimentController.sendToEln();
        break;
      case "startProtocol":
        return _performProtocolCommand();
      case "getNoteAudioPath":
        var audioPath = methodCall.arguments;
        if (io.Platform.isIOS) {
          final io.Directory? directory =
              await getApplicationDocumentsDirectory();
          var filename = audioPath
              .substring(audioPath.lastIndexOf(io.Platform.pathSeparator));
          audioPath = directory!.path + io.Platform.pathSeparator + filename;
          audioPath = audioPath.substring(1);
        }
        experimentController.currentNote.audioFile = audioPath;
        experimentController.saveableQueryExecuted(true);
        break;
      case "finishNote":
        return experimentController.addNote();
      case "makeANote":
        return _performMakeANote();
      case "makeAStepNote":
        return _performMakeAStepNote();
      case "jump":
        return _performJump(methodCall.arguments as int);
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
            extractIntentValue(methodCall.arguments as String));
      case "labOperatorCommand":
        String command = methodCall.arguments;
        return experimentController.performLabOperatorCommand(command);
      case "labOperatorWorkflowRunStatePatch":
        bool state = methodCall.arguments;
        debugPrint('This (LabOperator) workflow is now $state');
        return experimentController.setWorkflowStatus(state);
      case "fallback":
        return "Nothing";
      default:
        return "Nothing";
    }
  }

  /*============== SAMPLE SEARCH ==============*/
  void _performSwitchProtocol(int index) async {
    print(experimentController.protocolNamesList.length);
    if (experimentController.protocolNamesList.length <= 1) {
      speakTTS(AppConstants
          .there_are_no_other_protocols[settingsService.getTTSLanguage()]!
          .toString());
    }
    if (index > -1 && index <= experimentController.protocolNamesList.length) {
      speakTTS("Switching to ${experimentController.protocolNamesList[index]}");
      experimentController.switchProtocols(index);
    } else {
      speakTTS(AppConstants
          .invalid_protocol_number[settingsService.getTTSLanguage()]!
          .toString());
    }
  }

  /*============== SAMPLE SEARCH ==============*/
  Future<String> _performSampleSearch(int index) async {
    if (experimentController.samples.length == 0) {
      return AppConstants
          .invalid_sample_number[settingsService.getTTSLanguage()]!
          .toString();
    }
    if (index > -1 && index <= experimentController.samples.length) {
      timelineService.sampleSearched(index);
      String nameString = AppConstants.your_sample_with_name[
                  experimentController
                      .settingsService.currentSettings.ttsLanguage]!
              .toString() +
          experimentController.samples[index].name +
          AppConstants.is_located_at[experimentController
                  .settingsService.currentSettings.ttsLanguage]!
              .toString();
      String locationString =
          experimentController.samples[index].location != "Location undefined"
              ? experimentController.samples[index].location
              : " ";
      String locationDrawerString =
          experimentController.samples[index].locationDrawer !=
                  "Drawer undefined"
              ? experimentController.samples[index].locationDrawer
              : " ";
      String locationBoxString =
          experimentController.samples[index].locationBox != "Box undefined"
              ? experimentController.samples[index].locationBox
              : " ";
      dynamic locationPositionString =
          experimentController.samples[index].locationPosition != -1
              ? " position " +
                  experimentController.samples[index].locationPosition
                      .toString()
              : "";
      return "$nameString $locationString $locationDrawerString $locationBoxString ${locationPositionString.toString()}";
    } else {
      return AppConstants
          .invalid_sample_number[settingsService.getTTSLanguage()]!
          .toString();
    }
  }

  /*============== MAKE A NOTE ================*/
  Future<String> _performMakeANote() async {
    return AppConstants.what_is_your_note[settingsService.getTTSLanguage()]!
        .toString();
  }

  /*============== MAKE A STEP NOTE ================*/
  Future<String> _performMakeAStepNote() async {
    if (experimentController.selectedStep < 0) {
      return AppConstants
          .you_cant_make_a_step_note[settingsService.getTTSLanguage()]
          .toString();
    }
    experimentController.wasStepNote = true;
    return AppConstants
        .what_is_your_step_note[settingsService.getTTSLanguage()]!
        .toString();
  }

  /*================ PERFORM JUMP TO STEP ===================*/
  Future<String> _performJump(int? slotValue) async {
    experimentController.saveableQueryExecuted(true);
    var old = experimentController.selectedStep;
    int len = experimentController.protocolModel.descriptions.length;
    if (slotValue == null) {
      debugPrint("SLOT VALUE WAS NULL");
      return AppConstants.invalid_step_number[settingsService.getTTSLanguage()]!
          .toString();
    } else {
      if (slotValue > len || slotValue - 1 < 0) {
        return AppConstants.invalid_step_number[experimentController
                .settingsService.currentSettings.ttsLanguage]!
            .toString();
      } else if (experimentController.selectedStep < 0) {
        return AppConstants.you_did_not_start_the_protocol[experimentController
                .settingsService.currentSettings.ttsLanguage]!
            .toString();
      }
      experimentController.selectedStep = slotValue - 1;
      userStatsService.addProtocolStepCount();
      io.Platform.isIOS
          ? timelineService.stepComplete(
              old + 1, experimentController.selectedStep + 1)
          : timelineService.stepComplete(
              old, experimentController.selectedStep);
      if (experimentController.isMultiView == true) {
        experimentController.scrollToStep();
      }
      experimentController.update();
      return experimentController
          .protocolModel.descriptions[experimentController.selectedStep];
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

  /*================ PERFORM SET TIMER iOS ONLY ===================*/
  Future<String> _performSetTimer(int? slotValue) async {
    if (slotValue == null) {
      return "I can't recognize this number.";
    } else {
      timelineService.timerSet("Timer set for $slotValue");
      var alarm = await countDown(slotValue);
      return alarm;
    }
  }

  Future<String> countDown(int timerSeconds) {
    // Imagine that this function is more complex and slow.
    return Future.delayed(
        Duration(minutes: timerSeconds),
        () => AppConstants.your_timer_has_ended[experimentController
                .settingsService.currentSettings.ttsLanguage]!
            .toString());
  }

  // This is for the startProtocol intent (so basically starting the experiment)
  Future<String> _performProtocolCommand() async {
    experimentController.saveableQueryExecuted(true);
    experimentController.selectedStep = 0;
    if (experimentController.protocolModel.descriptions.isNotEmpty) {
      timelineService.protocolStarted();
      ActivityService.activityChannel.invokeMethod("protocolStarted");
      return experimentController
          .protocolModel.descriptions[experimentController.selectedStep];
    } else {
      experimentController
          .notifyClient("This experiment doesn't have a protocol.");
      return "No experiment";
    }
  }

  /*======= NAVIGATE TO NEXT STEP IN PROTOCOL iOS ONLY =============*/
  Future<String> _performNextStep() async {
    if (experimentController.selectedStep < 0) {
      return AppConstants
          .you_did_not_start_the_protocol[settingsService.getTTSLanguage()]!
          .toString();
    }
    experimentController.saveableQueryExecuted(true);
    experimentController.selectedStep++;
    experimentController.userStatsService.addProtocolStepCount();
    experimentController.update();
    if (experimentController.selectedStep >=
        experimentController.protocolModel.descriptions.length) {
      experimentController.selectedStep =
          experimentController.protocolModel.descriptions.length - 1;
      return AppConstants
          .there_are_no_steps_after[settingsService.getTTSLanguage()]!
          .toString();
    } else {
      io.Platform.isIOS
          ? timelineService.stepComplete(
              (experimentController.selectedStep + 1) - 1,
              experimentController.selectedStep + 1)
          : timelineService.stepComplete(experimentController.selectedStep - 1,
              experimentController.selectedStep);
      if (experimentController.isMultiView == true) {
        experimentController.scrollToStep();
      }
      experimentController.update();
      return experimentController
          .protocolModel.descriptions[experimentController.selectedStep];
    }
  }

  /*======= NAVIGATE TO PREVIOUS STEP IN PROTOCOL iOS ONLY =============*/
  Future<String> _performPreviousStep() async {
    if (experimentController.selectedStep < 0) {
      return AppConstants
          .you_did_not_start_the_protocol[settingsService.getTTSLanguage()]!
          .toString();
    }
    experimentController.saveableQueryExecuted(true);
    var returnVal = "";
    if (experimentController.selectedStep == 0) {
      returnVal = AppConstants
          .there_are_no_steps_before[settingsService.getTTSLanguage()]!
          .toString();
    } else {
      experimentController.selectedStep--;
      userStatsService.addProtocolStepCount();
      io.Platform.isIOS
          ? timelineService.stepComplete(
              (experimentController.selectedStep + 1) + 1,
              experimentController.selectedStep + 1)
          : timelineService.stepComplete(experimentController.selectedStep + 1,
              experimentController.selectedStep);
      if (experimentController.isMultiView == true) {
        experimentController.scrollToStep();
      }
      experimentController.update();
      returnVal = experimentController
          .protocolModel.descriptions[experimentController.selectedStep];
    }
    return returnVal;
  }

  /*======= REPEAT STEP IN PROTOCOL =============*/
  Future<String> _performRepeatStep() async {
    if (experimentController.selectedStep < 0) {
      return AppConstants
          .you_did_not_start_the_protocol[settingsService.getTTSLanguage()]!
          .toString();
    }
    return experimentController
        .protocolModel.descriptions[experimentController.selectedStep];
  }

  /*======= HELP COMMAND =============*/
  Future<String> _performHelp() async {
    return "I can help you in a lot of ways.. First you have to start your experiment by saying Start Protocol.. Navigate your protocol with the commands Next Previous and Repeat.. You can also jump to a step by saying Jump to.. followed by the step you want to navigate to.. Make notes by saying Make a note... or Make a note on a certain step by saying make a step note..   You can always check the help section, which is on the top right of this screen. I hope you have a wonderful experiment!";
  }

  int? extractIntentValue(dynamic argument) {
    final body = json.decode(argument);
    var entity = List<dynamic>.from(body['entities']);
    debugPrint("ENTITY is : $entity");
    if (entity.isEmpty) {
      debugPrint("No values found in extraction!");
      return null;
    } else {
      var valueFound = entity[0]['resolution']['value'].toString();
      return int.parse(valueFound);
    }
  }

  void stopVoiceAssistant() {
    ActivityService.activityChannel.invokeMethod("stopVoiceAssistant");
    io.Platform.isAndroid
        ? ActivityService.activityChannel.invokeMethod("releaseAzure", null)
        : ActivityService.activityChannel
            .invokeMethod("releaseResources", null);
  }

  void startVoiceAssisant() {
    //If android, the service should be started first
    if (io.Platform.isAndroid) platformService.startService();
    ActivityService.activityChannel.invokeMethod("startVoiceAssistant");
  }
}
