import 'dart:convert';

import 'package:ascenscia/app/app_constants.dart';
import 'package:flutter/foundation.dart';
import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/api/notebook_api.dart';
import 'dart:io' as io;
import 'package:ascenscia/app/data/models/note_model.dart';
import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/modules/experiment/views/components/confirm_eln.dart';
import 'package:ascenscia/app/modules/experiment/views/components/photo_note_overlay.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/services/activity_service.dart';
import 'package:ascenscia/app/services/elementa_service.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notes_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/services/timeline_service.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';

class NotesHandler {
  SettingsService settingsService = Get.find<SettingsService>();
  ElementaService elementaService = Get.find<ElementaService>();
  TimelineService timelineService = Get.find<TimelineService>();
  NetworkService networkService = Get.find<NetworkService>();
  NotebookAPI notebookAPI = Get.find<NotebookAPI>();
  ActivityService activityService = Get.find<ActivityService>();
  late ExperimentController experimentController;
  NotesService notesService = Get.find<NotesService>();
  List<NoteModel> get notes => notesService.notes;
  int transcribeCount = 1;
  void ini() {}
  void sendToEln() async {
    try {
      experimentController.sendToElnState = LoadingState.waiting;
      experimentController.update();
      bool jobDone = await notebookAPI.notebookInterface!
          .sendNotesToServer(experimentController.experimentModel);
      if (jobDone == true) {
        settingsService.getAPI() == "LabOperator"
            ? debugPrint('job done')
            : Get.dialog(ConfirmEln());
      } else {
        debugPrint("Failed to upload..");
      }
    } on PlatformException catch (ex) {
      print(ex.message);
    } finally {
      experimentController.sendToElnState = LoadingState.done;
      experimentController.update();
    }
  }

  transcribeAllNotes() async {
    // transcribeCount = 1;
    // var untranscribedNotes = notes
    //     .where((note) => note.transcriptState != NoteModelTranscriptState.done);
    // untranscribedNotesCount = untranscribedNotes.length;
    for (var i = 0; i < notes.length; i++) {
      if (notes[i].isImage == false) {
        if (notes[i].transcriptState != NoteModelTranscriptState.done) {
          print(notes[i]);
          debugPrint('note ${i}');
          await getNoteTranscript(notes[i]);
        }
      }
    }
    // untranscribedNotes.forEach((element) async {
    //   await getNoteTranscript(element);
    // });
  }

  Future<void> getNoteTranscript(NoteModel noteModel) async {
    io.Platform.isAndroid
        ? experimentController.androidState.didModifyExperiment = true
        : experimentController.didModifyExperiment = true;
    noteModel.transcriptState = NoteModelTranscriptState.loading;
    var audioPath = noteModel.audioFile;
    if (io.Platform.isIOS) {
      final io.Directory? directory = await getApplicationDocumentsDirectory();
      var filename = noteModel.audioFile.substring(
          noteModel.audioFile.lastIndexOf(io.Platform.pathSeparator));
      audioPath = directory!.path + io.Platform.pathSeparator + filename;
      audioPath = audioPath.substring(1);
    }
    var result =
        await activityService.invokeMethod("transcribeNote", audioPath);
    debugPrint("Note Transcription Response.");
    experimentController.untranscribedNotesCount--;
    var x = result as String;
    // CLEAN UP
    var stopNoteVariants = AppConstants.stopNoteVariants;
    stopNoteVariants.forEach((key, value) {
        x = x.replaceAll(key, value);
    });
    noteModel.description = x;
    noteModel.transcriptState = NoteModelTranscriptState.done;
    //notesService.sendToElementa(noteModel.audioFile, noteModel.description);
    if (notesService.notes.last.transcriptState ==
        NoteModelTranscriptState.done) {
      experimentController.transcriptionState = LoadingState.done;
    }
    transcribeCount++;
    experimentController.update();
  }

  Future<void> willMakePhoto() async {
    var response = await Get.dialog(
        PhotoNoteOverlay()); //Confirm Return value syntax of getm.dialog
    if (response != "fail") {
      debugPrint("Picture captured.");
      experimentController.didModifyExperiment = true;
      notes.add(NoteModel.fromImage(response));
    }
    timelineService.photoTaken();
    elementaService.createEvent('photo_note', {});
    experimentController.update();
  }

  Future<bool> checkIfNotesAreTranscribed() async {
    for (var note in notes) {
      if (note.isImage == false) {
        if (note.transcriptState == NoteModelTranscriptState.waiting) {
          debugPrint('some notes are not transcribed yet..');
          return false;
        }
      }
    }
    return true;
  }

  Future<void> summarizeNotes() async {
    experimentController.summarizingState = LoadingState.waiting;
    experimentController.update();
    var notedescriptions = "";
    for (var note in notes) {
      notedescriptions = notedescriptions + note.description;
    }
    var data = {
      "prompt":
          'You are a summarizer of text for lab researchers notes. The text is : $notedescriptions',
      "temperature": 0.5,
      "max_tokens": 1000,
      "top_p": 1,
      "n": 1,
      "stop": ["Summary:"],
      "model": "text-davinci-003"
    };
    try {
      var response = await networkService.postOpenAIRequest(data);
      var jsonResponse = json.decode(response.body);
      var summary = jsonResponse["choices"][0]["text"].toString().trim();
      notes.add(NoteModel.fromText("SUMMARY OF NOTES: $summary"));
    } catch (e) {
      throw Exception("Failed to summarize");
    } finally {
      experimentController.summarizingState = LoadingState.done;
      experimentController.update();
    }
  }

  /*=================== VIEW LINKAGES ==============*/
  void onNoteTap(NoteModel note) async {
    await Get.toNamed(Routes.NOTE, arguments: note);
    experimentController.update();
  }

  void deleteMultipleNotes() {
    notes.removeWhere((element) => element.isMultiSelected);
    experimentController.selectingState = SelectingState.single;
    experimentController.update();
  }
}
