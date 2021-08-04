import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/data/models/note_model.dart';
import 'package:elementa/app/modules/note/views/components/confirm_delete.dart';
import 'package:elementa/app/services/notes_service.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:flutter_sound/public/flutter_sound_player.dart';
import 'package:get/get.dart';

class NoteController extends GetxController {
  NotesService notesService = Get.find<NotesService>();
  NoteState noteState = NoteState.normal;
  NoteModel note;
  FlutterSoundPlayer _myPlayer = FlutterSoundPlayer();
  String newNoteDescrption = "";

  @override
  void onReady() {
    update();
  }

  @override
  void onInit() {
    note = Get.arguments as NoteModel;
    super.onInit();
  }

  void deleteNote() async {
    await Get.dialog(ConfirmDelete());
    notesService.deleteNote(note);
    Get.back();
  }

  Future<bool> playNote() async {
    try {
      await _myPlayer.openAudioSession(device: AudioDevice.blueTooth);
      await _myPlayer.startPlayer(
          fromURI: note.audioFile,
          codec: Codec.pcm16WAV,
          whenFinished: () async {
            await _myPlayer.stopPlayer();
            _myPlayer.closeAudioSession();
          });
      return true;
    } catch (ex) {
      print("Error during play:" + ex.toString());
      return false;
    }
  }

  void save() {
    noteState = NoteState.normal;
    note.description = newNoteDescrption;
    update();
  }

  void edit() {
    newNoteDescrption = note.description ?? "";
    noteState = NoteState.edit;
    update();
  }
}
