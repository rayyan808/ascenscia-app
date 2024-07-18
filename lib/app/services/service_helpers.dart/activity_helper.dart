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
        experimentController.speechActive = toggleVal;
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
                experimentController.protocolModel.id;
          }
          if (isStepVal != null && isStepVal == true) {
            experimentController.currentNote.isStepNote = isStepVal;
            experimentController.currentNote.stepNumber =
                methodCall.arguments["stepNumber"];
            experimentController.currentNote.protocolNumber =
                experimentController.protocolIndex;
            experimentController.currentNote.protocolName = experimentController
                .protocolNamesList[experimentController.protocolIndex];

            // Add currentStepID to note for laboperator
            if (settingsService.getAPI() == "LabOperator") {
              experimentController.currentNote.labOperatorStepID =
                  int.parse(experimentController.currentStepID);
              experimentController.saveableQueryExecuted(
                  true); //Incase of failure during transcript
              notesService.getNoteTranscript(experimentController.currentNote);
              experimentController.update();
            }
            // Add add current protocol ID for SciNote
            if (settingsService.getAPI() == "SciNote") {
              experimentController.currentNote.protocolID =
                  experimentController.protocolModel.id;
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
          // Add add current protocol ID for SciNote
          if (settingsService.getAPI() == "SciNote") {
            experimentController.currentNote.protocolID =
                experimentController.protocolModel.id;
          }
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
        // SET BOOL TO TRUE SO THERE IS AN OVERLAY
        experimentController.transcribeSingleNote(experimentController.currentNote);
        io.Platform.isIOS
            ? timelineService
                .noteComplete(experimentController.currentNote.stepNumber + 1)
            : timelineService
                .noteComplete(experimentController.currentNote.stepNumber + 1);
        experimentController.update();
        experimentController.resetNote();
        break;
      case "intermediateNoteText":
        var intermediateNoteText = methodCall.arguments as String;
        print("GOT TEXT $intermediateNoteText");
        experimentController.intermediateNoteText = intermediateNoteText;
        experimentController.update();
        break;
      case "toggleLiveNoteView":
        await Future.delayed(Duration(seconds: 3));
        experimentController.showTranscriptionCheckMark = true;
        experimentController.update();
        await Future.delayed(Duration(seconds: 3));
        experimentController.singleTranscriptionState = LoadingState.done;
        experimentController.update();
        break;
      /*
      UNUSED ENDPOINT, REMOVE IN REFACTOR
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
        break;*/
      /*
        UNUSED, REMOVE IN REFACTOR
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
        break;*/

      /* NO LONGER USED, REMOVE IN REFACTOR
      case "getNoteText":
        var data = methodCall.arguments as String;
        experimentController.currentNote.description = data;
        break;*/
      case "fallback":
        return "Nothing";
      default:
        return "Nothing";
    }
  }
}
