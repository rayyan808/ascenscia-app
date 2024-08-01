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
        debugPrint("Flutter got ${methodCall.arguments["audioFile"]}");
        var filePath = methodCall.arguments["audioFile"] as String;
        filePath = io.Platform.isIOS ? filePath.substring(7) : filePath;
        NoteModel note = NoteModel(audioFile: filePath, description: "");
        var isStepNote = experimentController.wasStepNote;
        debugPrint("READING AUDIO FILE FOR LENGTH..");
        final player = AudioPlayer(); // Create a player
        await player.setSourceDeviceFile(// Load a URL
            filePath);
        final duration = player.getDuration();

        note.audioLength = duration.toString();
        note.timeStamp = DateTime.now().toString();
        note.stepNumber = isStepNote ? experimentController.selectedStep : -2;
        note.protocolNumber = experimentController.protocolIndex;
        note.protocolName = experimentController
            .protocolNamesList[experimentController.protocolIndex];
        note.isStepNote = isStepNote;

        note.transcriptState = NoteModelTranscriptState.waiting;
        notesService.addNote(note);
        experimentController.update();

        if (settingsService.getAPI() == "SciNote") {
          note.protocolID = experimentController.protocolModel.id;
        } else if (settingsService.getAPI() == "LabOperator") {
          note.labOperatorStepID =
              int.parse(experimentController.currentStepID);
          notesService.getNoteTranscript(note);
        }
        experimentController.untranscribedNotesBadge++;
        timelineService.noteComplete(note.stepNumber + 1);
        experimentController.wasStepNote = false;
        experimentController.update();
        break;

      case "fallback":
        return "Nothing";
      default:
        return "Nothing";
    }
  }
}
