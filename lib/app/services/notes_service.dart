import 'dart:async';
import 'package:ascenscia/app/data/models/note_model.dart';
import 'package:ascenscia/app/services/elementa_service.dart';
import 'package:ascenscia/app/services/user_stats_service.dart';
import 'package:get/get.dart';

class NotesService extends GetxService {
  UserStatsService userStatsService = Get.find<UserStatsService>();
  ElementaService elementaService = Get.find<ElementaService>();
  List<NoteModel> notes = [];
  StreamController<NoteModel> controller =
      StreamController<NoteModel>.broadcast();

  void deleteNote(note) {
    var index = notes.indexOf(note);
    if (index != -1) notes.removeAt(index);
  }
  void addNote(NoteModel noteModel) async {
    if (noteModel.description == "initial") {
      print(
          "[NOTE SERVICE] Saving untranscribed note.");
    }
    userStatsService.addNotesTakenCount();
    notes.add(noteModel);
  }
  void clearAllNotes(){
    notes = [];
  }
  Future<void> sendToElementa(filePath, transcript) async {
    elementaService.uploadNoteAudio(filePath, transcript);
  }
  void reset() {
    notes = [];
  }
}
/*
  Future<bool> sendToServerGoogleDrive(ExperimentModel experiment) async {
      return await notesApi.createNote_Google(notes, experiment.name, experiment.studyID);
  }*/
