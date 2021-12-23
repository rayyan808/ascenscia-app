import 'dart:io';
import 'dart:ui';
import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/data/models/note_model.dart';
import 'package:elementa/app/modules/note/views/components/confirm_delete.dart';
import 'package:elementa/app/services/notes_service.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class NoteController extends GetxController {
  static const exoPlayerChannel = const MethodChannel('elementa.api/exoplayer');
  NotesService notesService = Get.find<NotesService>();
  NoteState noteState = NoteState.normal;
  late NoteModel note;
  String newNoteDescrption = "";
  String? _documentsPath;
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
    print("PLAYING NOTE @ ${note.audioFile}");
   var filename = note.audioFile
        .substring(note.audioFile.lastIndexOf(Platform.pathSeparator));
    var absolutePath = _documentsPath! + Platform.pathSeparator + filename;
    print("[NOTE CONTROLLER] Playing file @ " + absolutePath);
    if (Platform.isAndroid) {
      print("Platform: Android, Sending to ExoPlayer..");
      exoPlayerChannel.invokeMethod("playNote", absolutePath);
    } else {
      print("Platform: iOS, Sending to AVAudioPlayer..");
      exoPlayerChannel.invokeMethod("playNote", absolutePath.substring(1));
      //audioPlayer.play(absolutePath, isLocal: true);
    }
    return success;
  }

  void shareNote() async {
    final Directory? directory = Platform.isAndroid
        ? await getExternalStorageDirectory()
        : await getApplicationDocumentsDirectory();

    _documentsPath = directory!.path;
    var filename = note.audioFile
        .substring(note.audioFile.lastIndexOf(Platform.pathSeparator));
    var absolutePath = _documentsPath! + Platform.pathSeparator + filename;
    
    if (Platform.isAndroid){
      Share.shareFiles([absolutePath], text: note.description);
    }
    else{
      Share.shareFiles([absolutePath.substring(1)], text: note.description, sharePositionOrigin: Rect.fromLTWH(0, 0, 2, 2 / 2));
    }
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
}
