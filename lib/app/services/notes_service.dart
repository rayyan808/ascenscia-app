import 'dart:async';
import 'dart:convert';
import 'dart:io' as io;

import 'package:ascenscia/app/app_constants.dart';
import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/models/note_model.dart';
import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/modules/experiment/state/experiment_state.dart';
import 'package:ascenscia/app/services/activity_service.dart';
import 'package:ascenscia/app/services/elementa_service.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/services/timeline_service.dart';
import 'package:ascenscia/app/services/user_stats_service.dart';
import 'package:ascenscia/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';

class NotesService extends ChangeNotifier {
  UserStatsService userStatsService = getIt<UserStatsService>();
  ElementaService elementaService = getIt<ElementaService>();
  NetworkService networkService = getIt<NetworkService>();
  TimelineService timelineService = getIt<TimelineService>();
  late ExperimentController experimentController;
  late RestorableExperimentState experimentState;
  List<NoteModel> notes = [];
  late StreamController<NoteModel> streamController;
  SettingsService settingsService = getIt<SettingsService>();
  NotificationService notificationService = getIt<NotificationService>();

  int transcribeCount = 1;
  int transcribedNotesCount = 0;
  int untranscribedNotesAmount = 0;
  int totalWords = 0;
  double paperSaved = 0.0;
  double timeSaved = 0;
  NotesService() {
    streamController = StreamController<NoteModel>.broadcast();
  }
  Future<void> deleteNote(note) async {
    ActivityService activityService = getIt<ActivityService>();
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
    print("add note called");
    if (noteModel.description == "initial") {
      debugPrint("[NOTE SERVICE] Saving untranscribed note.");
    }
    userStatsService.incrementNotesTaken();
    notes.add(noteModel);
    experimentController.saveableQueryExecuted(true);
    notifyListeners();
  }

  void setMultiSelectedNote(NoteModel note) {
    note.isMultiSelected = !note.isMultiSelected;
    experimentController.multiSelectedNote(note);
    experimentState.value.selectingState = SelectingState.multi;
    experimentController.update();
  }

  SelectingState getSelectingState() {
    return experimentState.value.selectingState;
  }

  void assignExperimentController(ExperimentController controller) {
    this.experimentController = controller;
    this.experimentState = experimentController.experimentState;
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
    ActivityService activityService = getIt<ActivityService>();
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
    experimentState.value.untranscribedNotesCount--;
    var x = result as String;
    // CLEAN UP
    var stopNoteVariants = AppConstants.stopNoteVariants;
    stopNoteVariants.forEach((key, value) {
      x = x.replaceAll(key, value);
    });
    noteModel.description = cleanInputLocally(x);
    noteModel.transcriptState = NoteModelTranscriptState.done;
    //notesService.sendToElementa(noteModel.audioFile, noteModel.description);
    if (notes.last.transcriptState == NoteModelTranscriptState.done) {
      experimentState.value.transcriptionState = LoadingState.done;
    }
    transcribeCount++;
    experimentController.saveableQueryExecuted(true);
    notifyListeners();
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

  String cleanInputLocally(String input) {
    // Fix sentences that start with ".{word}" (period followed immediately by a word without proper spacing)
    // This regex matches a period followed immediately by a word character, indicating a missing space
    input = input.replaceAllMapped(
      RegExp(r'\.([a-zA-Z])'),
      (match) => '. ${match.group(1)}',
    );

    if (input.contains("microliter") ||
        input.contains("microliters") ||
        input.contains("micro liter")) {
      input = input
          .replaceAll("microliters", "μl")
          .replaceAll("microliter", "μl")
          .replaceAll("mirco liter", "μl");
    }
    if (input.contains("microgram") ||
        input.contains("micrograms") ||
        input.contains("micro gram")) {
      input = input
          .replaceAll("micrograms", "μg")
          .replaceAll("microgram", "μg")
          .replaceAll("micro gram", "μg");
    }
    if (input.contains("milliliter") || input.contains("milliliters")) {
      input =
          input.replaceAll("milliliters", "ml").replaceAll("milliliter", "ml");
    }
    if (input.contains("milligram") || input.contains("milligrams")) {
      input =
          input.replaceAll("milligrams", "mg").replaceAll("milligram", "mg");
    }
    if (input.contains("micromolar") ||
        input.contains("micro molar") ||
        input.contains("micromol") ||
        input.contains("micromole") ||
        input.contains("micro mole") ||
        input.contains("Micromoul")) {
      input = input
          .replaceAll("micro molar", "μM")
          .replaceAll("micromolar", "μM")
          .replaceAll("micromol", "μM")
          .replaceAll("micromole", "μM")
          .replaceAll("micro mole", "μM")
          .replaceAll("Micromoul", "μM");
    }
    return input;
  }

  Future<void> summarizeNotes() async {
    experimentState.value.genericNotesLoadingState = LoadingState.waiting;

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
      experimentState.value.genericNotesLoadingState = LoadingState.done;
      experimentController.saveableQueryExecuted(true);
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

  void deleteMultipleNotes() {
    List<NoteModel> deleteNotes =
        notes.where((note) => note.isMultiSelected).toList();
    deleteNotes.forEach((note) => deleteNote(note));
    experimentState.value.selectingState = SelectingState.single;
  }

  void deleteSentNotes(BuildContext context) {
    List<NoteModel> deleteNotes = notes
        .where((note) =>
            note.serverState == NoteModelServerState.editedSent ||
            note.serverState == NoteModelServerState.sent)
        .toList();
    print(deleteNotes);
    if (deleteNotes.isEmpty) {
      notificationService.notifyClient(context, "No sent notes found!");
    } else {
      deleteNotes.forEach((note) => deleteNote(note));
      notificationService.notifyClientSuccess(
          context, "All sent notes deleted!");
    }
    experimentState.value.selectingState = SelectingState.single;
  }

  double getTranscribingNotesProgress() {
    return (transcribedNotesCount / untranscribedNotesAmount).toDouble();
  }
}
