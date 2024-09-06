import 'dart:io' as io;
import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/models/note_model.dart';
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
        filePath = io.Platform.isIOS ? filePath.substring(7) : filePath;
        NoteModel note = NoteModel(audioFile: filePath, description: "");
        var isStepNote = experimentControllerState.wasStepNote;
        debugPrint("READING AUDIO FILE FOR LENGTH..");
        final player = AudioPlayer(); // Create a player
        await player.setSourceDeviceFile(// Load a URL
            filePath);
        final duration = player.getDuration();

        note.audioLength = duration.toString();
        note.timeStamp = DateTime.now().toString();
        note.stepNumber =
            isStepNote ? experimentControllerState.selectedStep : -2;
        note.protocolNumber = experimentControllerState.protocolIndex;
        note.protocolName = experimentControllerState
            .protocolNamesList[experimentControllerState.protocolIndex];
        note.isStepNote = isStepNote;

        note.transcriptState = NoteModelTranscriptState.waiting;
        notesService.addNote(note);
        experimentController.update();

        if (settingsService.getAPI() == "SciNote") {
          note.protocolID = experimentControllerState.protocolModel.id;
        } else if (settingsService.getAPI() == "LabOperator") {
          note.labOperatorStepID =
              int.parse(experimentControllerState.currentStepID);
          notesService.getNoteTranscript(note);
        }
        experimentControllerState.untranscribedNotesBadge++;
        timelineService.noteComplete(note.stepNumber + 1);
        experimentControllerState.wasStepNote = false;
        experimentController.update();
        break;
      case "fallback":
        return "Nothing";
      default:
        return "Nothing";
    }
  }
}
