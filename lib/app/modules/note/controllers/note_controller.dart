import 'dart:io';
import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/data/models/note_model.dart';
import 'package:elementa/app/modules/note/views/components/confirm_delete.dart';
import 'package:elementa/app/services/notes_service.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:audioplayers/audioplayers.dart' as AudioPlayer;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
class NoteController extends GetxController {
  static const exoPlayerChannel = const MethodChannel('elementa.api/exoplayer');
  NotesService notesService = Get.find<NotesService>();
  NoteState noteState = NoteState.normal;
  late NoteModel note;
  String newNoteDescrption = "";
  String? _documentsPath;
  final audioPlayer = AudioPlayer.AudioPlayer(playerId: "notePlayer");
  @override
  void onReady() {
    //exoPlayerChannel.setMethodCallHandler(exoPlayerCallback);
    //@TODO: Add callback for error management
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

    print("[NOTE CONTROLLER] Playing file @ " + absolutePath);
    if(Platform.isAndroid){
      print("[DEBUG] Playing on ExoPlayer");
      exoPlayerChannel.invokeMethod("playNote", absolutePath);
    } else {
      audioPlayer.play(absolutePath, isLocal: true);
    }
    if (Platform.isAndroid) {
      // result = await audioPlayer.playBytes(absolutePath);
    }

    return success;
  }

 void shareNote() async{
   final Directory? directory = Platform.isAndroid
       ? await getExternalStorageDirectory()
       : await getApplicationDocumentsDirectory();

   _documentsPath = directory!.path;
   var filename = note.audioFile
       .substring(note.audioFile.lastIndexOf(Platform.pathSeparator));
   var absolutePath = _documentsPath! + Platform.pathSeparator + filename;

    //@TODO: SHARE WAV AND TRANSCRIPT
   Share.shareFiles([absolutePath]);
  }



  void save() {
    noteState = NoteState.normal;
    note.description = newNoteDescrption;
    update();
  }

  void edit() {
    newNoteDescrption = note.description;
    noteState = NoteState.edit;
    update();
  }

  void playerErrorHandler() {
    audioPlayer.onPlayerError.listen((event) {
      print("[Audio Player Error] " + event);
    });
  }
}
