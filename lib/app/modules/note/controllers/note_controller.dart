import 'dart:io';
import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/data/models/note_model.dart';
import 'package:elementa/app/modules/note/views/components/confirm_delete.dart';
import 'package:elementa/app/services/notes_service.dart';
import 'package:get/get.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class NoteController extends GetxController {
  NotesService notesService = Get.find<NotesService>();
  NoteState noteState = NoteState.normal;
  late NoteModel note;
  String newNoteDescrption = "";
  String? _documentsPath;
  final audioPlayer = AudioPlayer(playerId: "notePlayer");
  @override
  void onReady() {
    update();
  }

  @override
  void onInit() {
    note = Get.arguments as NoteModel;
    super.onInit();
    playerErrorHandler();
  }

  void deleteNote() async {
    await Get.dialog(ConfirmDelete());
    notesService.deleteNote(note);
    Get.back();
  }

  Future<bool> playNote() async {
    var success = false;
    final Directory? directory = Platform.isAndroid
        ? await getExternalStorageDirectory()
        : await getApplicationDocumentsDirectory();
    _documentsPath = directory!.path;
    var filename = note.audioFile
        .substring(note.audioFile.lastIndexOf(Platform.pathSeparator));
    var absolutePath = _documentsPath! + Platform.pathSeparator + filename;
    AudioPlayer audioPlayer = AudioPlayer();
    AudioPlayer.logEnabled = true;
    int result = await audioPlayer.play(absolutePath, isLocal: true);
    print("[NOTE CONTROLLER] Playing file @ " + absolutePath);
    /* Audio.loadFromAbsolutePath(absolutePath,
        // Called when audio has finished playing.
        onComplete: () => print("[NOTE CONTROLLER] Note finished playing."),
        // Called when audio has loaded and knows its duration.
        onDuration: (double durationSeconds) =>
            print("[NOTE CONTROLLER] Note audio loaded."),
        // Called repeatedly with updated playback position.
        onError: (String? msg) =>
            print("[NOTE CONTROLLER] Error during Note play: " + msg!));*/
    //_documentAudio.
    /*_documentAudio = Audio.loadFromAbsolutePath(
          note.audioFile,
          onComplete: () => { _documentAudio.play(),
                            success = true },
          onError: (String? message) => {
            _documentErrorMessage = message!,
            _documentAudio.dispose(),
            success = false
          }
      );*/
    Share.shareFiles([absolutePath]);
    return success;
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

  void playerErrorHandler() {
    audioPlayer.onPlayerError.listen((event) {
      print("[Audio Player Error] " + event);
    });
  }
}
