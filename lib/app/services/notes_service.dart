import 'dart:async';

import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/data/api/notes_api.dart';
import 'package:elementa/app/data/models/note_model.dart';
import 'package:elementa/app/services/user_stats_service.dart';
import 'package:elementa/app/user_stats.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/get_state_manager.dart';

class NotesService extends GetxService {
  NotesApi notesApi = Get.find<NotesApi>();
  UserStatsService userStatsService = Get.find<UserStatsService>();
  List<NoteModel> notes = [];
  StreamController<NoteModel> controller =
      StreamController<NoteModel>.broadcast();

  void deleteNote(note) {
    var index = notes.indexOf(note);
    print(index);
    if (index != -1) notes.removeAt(index);
  }


  void addNote(NoteModel noteModel) async {
    if (noteModel.description == "initial") {
      print(
          "[NOTE SERVICE] Saving untranscribed note.");
    }
    userStatsService.addNotesTakenCount();
    print('the notes taken are now ${UserStats.notesTaken}');
    notes.add(noteModel);
  }


  void clearAllNotes(){
    notes = [];
  }
  Future<void> sendToElementa(filePath, transcript) async {
    notesApi.uploadNoteAudio(filePath, transcript);
  } 
  Future<bool> sendToServer(expirmentId) async {
    List noteDescriptions = [];
    int resultsID = 0;
    try {
      for (var note in notes) {
        await notesApi.createNote(note, expirmentId, noteDescriptions, resultsID).then((value) {
          note.serverState = NoteModelServerState.sent;
          controller.add(note);
        }).catchError((onError) {
          note.serverState = NoteModelServerState.failed;
          controller.add(note);
          throw new Exception();
        });
      }
      return true;
    } on PlatformException catch (ex) {
      print(ex.message);
      return false;
    }
  }

  Future<bool> sendToServerRSpace(experimentID) async {
    int resultsID =  await notesApi.getRSpaceResultsID(experimentID);
    String originalNotes = await notesApi.getNotesRSpace(experimentID);
    List noteDescriptions = [];
    noteDescriptions.add(originalNotes);
    try {
      for (var note in notes) {
        // CHECK IF ITS A STEPNOTE, ADD STEP NUMBER
        if(note.isStepNote == true){
          noteDescriptions.add("Note for step ${note.stepNumber}: ${note.description}");
        }
        // NORMAL NOTE
        else{
          noteDescriptions.add(note.description);
        }
        print('original notes ${originalNotes}');
        print('new notes ${noteDescriptions}');
        print(noteDescriptions);
        // Add all the note descriptions together
        await notesApi.createNote(note, experimentID, noteDescriptions, resultsID).then((value) {
          note.serverState = NoteModelServerState.sent;
          controller.add(note);
        }).catchError((onError) {
          note.serverState = NoteModelServerState.failed;
          controller.add(note);
          throw new Exception();
        });
      }
      return true;
    } on PlatformException catch (ex) {
      print(ex.message);
      return false;
    }
  }
  Future<bool> sendToServerGoogleDrive(experimentName) async {
      return await notesApi.createNote_Google(notes, experimentName);
  }

  void reset() {
    notes = [];
  }
}
