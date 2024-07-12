import 'dart:io' as io;
import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/services/activity_service.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

extension ActivityHelper on ActivityService {
  /*================================================= METHOD HANDLERS FOR API ========================================================== */
  /*This function handles the Callback between Native Code and Dart  */
  Future<dynamic> activityMethodCallHandler(
    MethodCall methodCall,
  ) async {
    switch (methodCall.method) {
      case "finishNote":
        return experimentController.addNote();
      case "toggleSpeechActive":
        var toggleVal = methodCall.arguments as bool;
        experimentControllerState.speechActive = toggleVal;
        experimentController.update();
        tableController.speechActive = toggleVal;
        tableController.update();
        break;
      //Android only
      case "updateState":
        experimentController.updateState(methodCall.arguments);
        break;
      //REFACTOR THIS TO GENERAL PURPOSE USAGE, NOT NOTE SPECIFIC
      case "makeNoteWithAudioPath":
        var filePath = methodCall.arguments["audioFile"] as String;
        experimentController.currentNote.audioFile = filePath;
        print("Flutter got ${methodCall.arguments["audioFile"]}");
        debugPrint("READING AUDIO FILE FOR LENGTH..");
        final player = AudioPlayer(); // Create a player
        await player.setSourceDeviceFile(// Load a URL
            filePath);
        final duration = player.getDuration();
        if (io.Platform.isIOS) {
          experimentController.currentNote.audioFile = filePath.substring(7);
        }
        experimentController.currentNote.audioLength = duration.toString();

        if (io.Platform.isAndroid) {
          //If user has an android device, the values are passed from the backend state object
          bool? isStepVal = methodCall.arguments["isStepNote"];
          experimentController.currentNote.timeStamp =
              methodCall.arguments["timeStamp"];
          // Add add current protocol ID for SciNote
          if (settingsService.getAPI() == "SciNote") {
            experimentController.currentNote.protocolID =
                experimentControllerState.protocolModel.id;
          }
          if (isStepVal != null && isStepVal == true) {
            experimentController.currentNote.isStepNote = isStepVal;
            experimentController.currentNote.stepNumber =
                methodCall.arguments["stepNumber"];
            experimentController.currentNote.protocolNumber =
                experimentControllerState.protocolIndex;
            experimentController.currentNote.protocolName =
                experimentControllerState
                    .protocolNamesList[experimentControllerState.protocolIndex];

            // Add currentStepID to note for laboperator
            if (settingsService.getAPI() == "LabOperator") {
              experimentController.currentNote.labOperatorStepID =
                  int.parse(experimentControllerState.currentStepID);
              experimentController.saveableQueryExecuted(
                  true); //Incase of failure during transcript
              notesService.getNoteTranscript(experimentController.currentNote);
              experimentController.update();
            }
            // Add add current protocol ID for SciNote
            if (settingsService.getAPI() == "SciNote") {
              experimentController.currentNote.protocolID =
                  experimentControllerState.protocolModel.id;
            }
          } else {
            experimentController.currentNote.stepNumber = -2;
          }
        } else {
          //If user has an iOS device, the values are stored within the flutter variables
          experimentController.currentNote.timeStamp =
              DateTime.now().toString();
          experimentController.currentNote.stepNumber =
              experimentControllerState.wasStepNote
                  ? experimentControllerState.selectedStep
                  : -2;
          experimentController.currentNote.protocolNumber =
              experimentControllerState.protocolIndex;
          experimentController.currentNote.protocolName =
              experimentControllerState
                  .protocolNamesList[experimentControllerState.protocolIndex];
          experimentController.currentNote.isStepNote =
              experimentControllerState.wasStepNote;
          // Add add current protocol ID for SciNote
          if (settingsService.getAPI() == "SciNote") {
            experimentController.currentNote.protocolID =
                experimentControllerState.protocolModel.id;
          }
        }
        debugPrint("GOT STEP NR: \n");
        debugPrint(" ${experimentController.currentNote.stepNumber}");
        if (settingsService.getAPI() == "LabOperator") {
          experimentController.currentNote.labOperatorStepID =
              int.parse(experimentControllerState.currentStepID);
          notesService.getNoteTranscript(experimentController.currentNote);
          experimentController.update();
        }

        experimentController.currentNote.description = "";
        experimentController.currentNote.transcriptState =
            NoteModelTranscriptState.waiting;
        notesService.addNote(experimentController.currentNote);
        experimentControllerState.untranscribedNotesBadge++;
        io.Platform.isIOS
            ? timelineService
                .noteComplete(experimentController.currentNote.stepNumber + 1)
            : timelineService
                .noteComplete(experimentController.currentNote.stepNumber + 1);
        experimentController.update();
        experimentController.resetNote();
        break;
      case "fallback":
        return "Nothing";
      default:
        return "Nothing";
    }
  }
}
