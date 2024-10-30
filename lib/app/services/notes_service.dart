import 'dart:async';
import 'dart:convert';
import 'dart:io' as io;

import 'package:ascenscia/app/app_constants.dart';
import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/models/note_model.dart';
import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/modules/experiment/views/components/photo_note_overlay.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/services/activity_service.dart';
import 'package:ascenscia/app/services/elementa_service.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/services/timeline_service.dart';
import 'package:ascenscia/app/services/user_stats_service.dart';
import 'package:ascenscia/main.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';

class NotesService {
  UserStatsService userStatsService = getIt<UserStatsService>();
  ActivityService activityService = getIt<ActivityService>();
  ElementaService elementaService = getIt<ElementaService>();
  NetworkService networkService = getIt<NetworkService>();
  TimelineService timelineService = getIt<TimelineService>();
  late ExperimentController experimentController;
  List<NoteModel> notes = [];
  StreamController<NoteModel> controller =
      StreamController<NoteModel>.broadcast();
  SettingsService settingsService = getIt<SettingsService>();

  int transcribeCount = 1;
  int transcribedNotesCount = 0;
  int untranscribedNotesAmount = 0;
  int totalWords = 0;
  double paperSaved = 0.0;
  double timeSaved = 0;

  Future<void> deleteNote(note) async {
    debugPrint("DELETING FROM NATIVE..");
    print(note.audioFile);
    if (note.audioFile != "") {
      var deleted = await activityService.deleteFile(note.audioFile) as bool;
      if (deleted) {
        debugPrint("File deleted.");
      } else {
        debugPrint("Failed to delete file from native.");
      }
    }
    var index = notes.indexOf(note);
    if (index != -1) notes.removeAt(index);
    experimentController.saveableQueryExecuted(true);
    experimentController.update();
  }

  bool checkIfAllNotesSent() {
    for (var note in notes) {
      if (note.serverState != NoteModelServerState.sent &&
          note.serverState != NoteModelServerState.editedSent) {
        return false;
      }
    }
    return true;
  }

  void addNote(NoteModel noteModel) async {
    if (noteModel.description == "initial") {
      debugPrint("[NOTE SERVICE] Saving untranscribed note.");
    }
    userStatsService.incrementNotesTaken();
    notes.add(noteModel);
    experimentController.saveableQueryExecuted(true);
  }

  void assignExperimentController(ExperimentController controller) {
    this.experimentController = controller;
  }

  Future<void> sendToElementa(filePath, transcript) async {
    elementaService.uploadNoteAudio(filePath, transcript);
  }

  void reset() {
    notes = [];
  }

  transcribeAllNotes() async {
    // transcribeCount = 1;
    // var untranscribedNotes = notes
    //     .where((note) => note.transcriptState != NoteModelTranscriptState.done);
    // untranscribedNotesCount = untranscribedNotes.length;

    for (var i = 0; i < notes.length; i++) {
      if (notes[i].isImage == false) {
        if (notes[i].transcriptState != NoteModelTranscriptState.done) {
          transcribedNotesCount++;
          await getNoteTranscript(notes[i]);
        }
      }
    }

    transcribedNotesCount = 0;
    // untranscribedNotes.forEach((element) async {
    //   await getNoteTranscript(element);
    // });
  }

  Future<void> getNoteTranscript(NoteModel noteModel) async {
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
    if (notes.last.transcriptState == NoteModelTranscriptState.done) {
      experimentController.transcriptionState = LoadingState.done;
    }
    transcribeCount++;
    experimentController.saveableQueryExecuted(true);
    experimentController.update();
  }

  Future<void> willMakePhoto() async {
    var response = ["REFACTOR THIS"];
    // var response = await Get.dialog(
    //     PhotoNoteOverlay()); //Confirm Return value syntax of getm.dialog
    if (response != "fail") {
      debugPrint("Picture captured.");
      experimentController.saveableQueryExecuted(true);
      var imageNote = NoteModel.fromImage(response);
      if (settingsService.getAPI() == "SciNote") {
        imageNote.protocolID = experimentController.protocolModel.id;
        print("CURRENT PROTOCOL ID! ${experimentController.protocolModel.id};");
      }
      notes.add(imageNote);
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
      "model": "gpt-4-turbo",
      "messages": [
        {
          "role": "system",
          "content":
              "'You are a summarizer of text for lab researchers notes. The text is : $notedescriptions. Do not hallucinate and come up with extra text. Keep the text to a minimum.",
        },
      ],
      "temperature": 0.5,
      "max_tokens": 1000,
      "top_p": 1,
      "n": 1,
      "stop": ["Summary:"]
    };
    try {
      var response = await networkService.postOpenAIRequest(data);
      var jsonResponse = json.decode(response.body);
      var summary =
          jsonResponse["choices"][0]["message"]["content"].toString().trim();
      notes.add(NoteModel.fromText("SUMMARY OF NOTES: $summary"));
    } catch (e) {
      throw Exception("Failed to summarize");
    } finally {
      experimentController.summarizingState = LoadingState.done;
      experimentController.saveableQueryExecuted(true);
      experimentController.update();
    }
  }

  void countNoteWords() {
    int totalWords = 0;
    paperSaved = 0;
    timeSaved = 0;
    for (var note in notes) {
      if (note.isUnsentTextNote()) {
        // Split the string by spaces and filter out any empty elements
        List<String> words = note.description
            .split(' ')
            .where((word) => word.isNotEmpty)
            .toList();
        int wordCount = words.length;
        totalWords = totalWords + wordCount;
      }
    }
    paperSaved = totalWords / 100;
    timeSaved = (((totalWords * 60) / 40) * 2) / 60;
  }

  /*=================== VIEW LINKAGES ==============*/
  void onNoteTap(NoteModel note) async {
    // REFACTOR
   // Navigator.restorablePushNamed(context, Routes.NOTE, arguments: note);
    experimentController.update();
  }

  void deleteMultipleNotes() {
    List<NoteModel> deleteNotes =
        notes.where((note) => note.isMultiSelected).toList();
    deleteNotes.forEach((note) => deleteNote(note));
    experimentController.selectingState = SelectingState.single;
    experimentController.update();
  }

  double getTranscribingNotesProgress() {
    return (transcribedNotesCount / untranscribedNotesAmount).toDouble();
  }
}