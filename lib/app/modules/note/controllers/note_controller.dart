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
    var result = await Get.dialog(ConfirmDelete());
    if (result == true){
      notesService.deleteNote(note);
      Get.back();
    }
    else{
      Get.back();
    }
  }

  Future<bool> playNote() async {
    if(!note.isImage){
    var success = false;
    final Directory? directory = Platform.isAndroid
        ? await getExternalStorageDirectory()
        : await getApplicationDocumentsDirectory();

    _documentsPath = directory!.path;
    print("PLAYING NOTE @ ${note.audioFile}");
   var filename = note.audioFile
        .substring(note.audioFile.lastIndexOf(Platform.pathSeparator));
    var absolutePath = _documentsPath! + Platform.pathSeparator + filename;
    if (Platform.isAndroid) {
      exoPlayerChannel.invokeMethod("playNote", absolutePath);
    } else {
      exoPlayerChannel.invokeMethod("playNote", absolutePath.substring(1));
      //audioPlayer.play(absolutePath, isLocal: true);
    }
    return success;
    } return false; //image file shouldnt be able to be played @TODO: Lirry implement UI fix
  }

  void shareNote() async {
    final Directory? directory = Platform.isAndroid
        ? await getExternalStorageDirectory()
        : await getApplicationDocumentsDirectory();

    _documentsPath = directory!.path;
    var filename = note.audioFile
        .substring(note.audioFile.lastIndexOf(Platform.pathSeparator));
    var absolutePath = _documentsPath! + Platform.pathSeparator + filename;
    // IMAGE NOTE
    if(note.isImage){
      if (Platform.isAndroid){
        Share.shareFiles([note.audioFile], text: "Photo taken with Elementa");
      }
      else{
        Share.shareFiles([note.audioFile], text: "Photo taken with Elementa", sharePositionOrigin: Rect.fromLTWH(0, 0, 2, 2 / 2));
      }
    }
    // AUDIO/TEXT NOTE
    else{
          if (Platform.isAndroid){
            Share.shareFiles([absolutePath], text: note.description);
          }
          else{
            Share.shareFiles([absolutePath], text: note.description, sharePositionOrigin: Rect.fromLTWH(0, 0, 2, 2 / 2));
          }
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
