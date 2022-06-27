import 'dart:async';
import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/data/api/notes_api.dart';
import 'package:elementa/app/data/models/note_model.dart';
import 'package:elementa/app/services/elementa_service.dart';
import 'package:elementa/app/services/user_stats_service.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../data/models/experiment_model.dart';

class NotesService extends GetxService {
  NotesApi notesApi = Get.find<NotesApi>();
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
  Future<bool> sendToServerLabFolder(ExperimentModel experimentModel) async {
    try {
      for (var note in notes) {
          var entryID = experimentModel.studyID;
        await notesApi.createNote(note, entryID, [], 0).then((value) {
          note.serverState = NoteModelServerState.sent;
          controller.add(note);
        });/*.catchError((onError) {
          
          note.serverState = NoteModelServerState.failed;
          controller.add(note);
          throw new Exception("Error during note upload to ELN");
        });*/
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
          noteDescriptions.add("Note for step ${note.stepNumber}: ${note.description} \n ${note.translation}");
        }
        // NORMAL NOTE
        else{
          noteDescriptions.add(note.description + note.translation);
        }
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
  Future<bool> sendToServerGoogleDrive(ExperimentModel experiment) async {
      return await notesApi.createNote_Google(notes, experiment.name, experiment.studyID);
  }

  void reset() {
    notes = [];
  }
}
