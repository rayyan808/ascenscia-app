import 'dart:io' as io;
import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/models/note_model.dart';
import 'package:ascenscia/app/services/activity_service.dart';
import 'package:ascenscia/app/services/notes_service.dart';
import 'package:ascenscia/main.dart';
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
        experimentState.value.speechActive = toggleVal;

        tableController.speechActive = toggleVal;
        // tableController.update();
        break;
      //REFACTOR THIS TO GENERAL PURPOSE USAGE, NOT NOTE SPECIFIC
      case "makeNoteWithAudioPath":
        var filePath = methodCall.arguments["audioFile"] as String;
        filePath = io.Platform.isIOS ? filePath.substring(7) : filePath;
        NoteModel note = NoteModel(audioFile: filePath, description: "");
        var isStepNote = experimentState.value.wasStepNote;
        debugPrint("READING AUDIO FILE FOR LENGTH..");
        final player = AudioPlayer(); // Create a player
        await player.setSourceDeviceFile(// Load a URL
            filePath);
        final duration = player.getDuration();

        note.audioLength = duration.toString();
        note.timeStamp = DateTime.now().toString();
        note.stepNumber = isStepNote ? experimentState.value.selectedStep : -2;
        note.protocolNumber = experimentState.value.protocolIndex;
        note.protocolName = experimentState.value.experimentModel
            .protocols[experimentState.value.protocolIndex].name;
        note.isStepNote = isStepNote;

        note.transcriptState = NoteModelTranscriptState.waiting;

        NotesService notesService = getIt<NotesService>();
        notesService.addNote(note);

        if (settingsService.getAPI() == "SciNote") {
          note.protocolID = experimentState.value.protocolModel.id;
        } else if (settingsService.getAPI() == "LabOperator") {
          note.labOperatorStepID =
              int.parse(experimentState.value.currentStepID);
          notesService.getNoteTranscript(note);
        }
        experimentState.value.untranscribedNotesBadge++;
        timelineService.noteComplete(note.stepNumber + 1);
        experimentState.value.wasStepNote = false;

        break;

      case "fallback":
        return "Nothing";
      default:
        return "Nothing";
    }
  }
}
