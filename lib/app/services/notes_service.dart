import 'dart:async';

import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/data/api/notes_api.dart';
import 'package:elementa/app/data/models/note_model.dart';
import 'package:elementa/app/services/voice_assistant_service.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/get_state_manager.dart';

class NotesService extends GetxService {
  VoiceAssistantService voiceAssistantService =
      Get.put(VoiceAssistantService());
  NotesApi notesApi = Get.put(NotesApi());
  List<NoteModel> notes = [];
  bool proccessing = false;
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

  Future<void> startTransacrition() async {
    try {
      if (proccessing == true) return;

      proccessing = true;
      var untranscribedNoted = notes
          .where((element) =>
              element.transcriptState != NoteModelTranscriptState.done)
          .toList();

      for (var note in untranscribedNoted) {
        var text = await voiceAssistantService.speechToText(note.audioFile);
        note.description = text;
        note.transcriptState = NoteModelTranscriptState.done;
        controller.add(note);
      }
    } catch (ex) {
      print(ex);
    } finally {
      proccessing = false;
    }
  }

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
