import 'dart:async';

import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/data/api/notes_api.dart';
import 'package:elementa/app/data/models/note_model.dart';
import 'package:elementa/app/services/voice_assistant_service.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/get_state_manager.dart';

/******* FUNCTIONS: DELETENODE, START-TRANSCRIPTION, SEND TO SERVER  */
class NotesService extends GetxService {
  /* Get an available voiceAssistanceService and assign the instance*/
  VoiceAssistantService voiceAssistantService =
      Get.put(VoiceAssistantService());
      /* Get the available API instance and assign it*/
  NotesApi notesApi = Get.put(NotesApi());
  List<NoteModel> notes = [];
  bool proccessing = false;
  /* StreamController with the Note Model allows us to push and remove notes from the Model
  in a Semaphore fashion*/
  StreamController<NoteModel> controller =
      StreamController<NoteModel>.broadcast();
  void deleteNote(note) {
    var index = notes.indexOf(note);
    if (index != -1) notes.removeAt(index);
  }

  void addNote(NoteModel noteModel) async {
    notes.add(noteModel);
    startTransacrition();
  }
  /* Start Transcription*
  For each note present, transcribe if not done already. */
  Future<void> startTransacrition() async {
    try {
      /* Prevent Ghost Processes, Linear Execution*/
      if (proccessing == true) return;

      proccessing = true;
      var untranscribedNoted = notes
          .where((element) =>
              element.transcriptState != NoteModelTranscriptState.done)
          .toList();
      /* For each untranscribed note, await the conversion of the note via Pico Voice*/
      for (var note in untranscribedNoted) {
        var text = await voiceAssistantService.speechToText(note.audioFile);
        /* Dump the receieved file into note description + Mark as transcribed*/
        note.description = text;
        note.transcriptState = NoteModelTranscriptState.done;
        controller.add(note);
      }
    } catch (ex) {
      print("Error during startTranscribe " + ex);
    } finally {
      proccessing = false;
    }
  }
  /* For each note, establish API Route with ElabJournal and Push*/
  Future<bool> sendToServer(expirmentId) async {
    try {
      for (var note in notes) {
        await notesApi.createNote(note, expirmentId).then((value) {
          note.serverState = NoteModelServerState.sent;
          controller.add(note);
        }).catchError((onError) {
          note.serverState = NoteModelServerState.failed;
          controller.add(note);
          throw new Exception();
        });
      }
      return true;
    } catch (ex) {
      return false;
    }
  }

  void reset() {
    notes = [];
  }
}
