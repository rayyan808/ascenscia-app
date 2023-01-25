import 'dart:convert';
import 'dart:io';
import 'dart:ui';
import 'package:elementa/app/app_api_url.dart';
import 'package:elementa/app/app_constants.dart';
import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/data/models/note_model.dart';
import 'package:elementa/app/modules/note/views/components/confirm_delete.dart';
import 'package:elementa/app/modules/note/views/components/meta_overlay.dart';
import 'package:elementa/app/services/elementa_service.dart';
import 'package:elementa/app/services/network_service.dart';
import 'package:elementa/app/services/notes_service.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:googleapis/cloudasset/v1.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sprintf/sprintf.dart';

class NoteController extends GetxController {
  NotesService notesService = Get.find<NotesService>();
  SettingsService settingsService = Get.find<SettingsService>();
  ElementaService elementaService = Get.find<ElementaService>();
  NoteState noteState = NoteState.normal;
  NetworkService networkService = Get.find<NetworkService>();
  NoteState notePlayState = NoteState.normal;
  int noteDuration = 0;
  late NoteModel note;
  String newNoteDescrption = "";
  int noteCurrentPlayBackTime = 0;
  double percentageProgress = 0.0;
  String translationLanguage = '';
  String? _documentsPath;
  List<List> wordTimeStampData = [];
  @override
  void onReady() {
    AppConstants.exoPlayerChannel.setMethodCallHandler(exoPlayerCallback);
    //@TODO: Add callback for error management
    update();
  }

  @override
  void onInit() async {
    note = Get.arguments as NoteModel;

    translationLanguage = settingsService.getTranslationLanguage();
    print(translationLanguage);
    final Directory? directory = Platform.isAndroid
        ? await getExternalStorageDirectory()
        : await getApplicationDocumentsDirectory();
    _documentsPath = directory!.path;
    var filename = note.audioFile
        .substring(note.audioFile.lastIndexOf(Platform.pathSeparator));
    var absolutePath = _documentsPath! + Platform.pathSeparator + filename;
    if (Platform.isAndroid) {
      noteDuration = await AppConstants.exoPlayerChannel.invokeMethod(
          "loadAudio",
          absolutePath); //@TODO: LIRRY loadAudio needs to be called when the note dialog loads, loadAudio returns noteduration
    } else {
      noteDuration = await AppConstants.exoPlayerChannel.invokeMethod(
          "loadAudio",
          absolutePath
              .substring(1)); //@TODO: iOS implementation of duration callback
      //audioPlayer.play(absolutePath, isLocal: true);
    }
    super.onInit();
  }

  void deleteNote() async {
    var result = await Get.dialog(ConfirmDelete());
    if (result == true) {
      notesService.deleteNote(note);
      Get.back();
    } else {
      Get.back();
    }
  }

  void showMetaData() {
    // GET OVERLAY WITH TABLE
    // FILL THE TABLE WITH THE ELEMENTS
  }

  Future<bool> playNote() async {
    if (!note.isImage) {
      print("PLAYING NOTE @ ${note.audioFile}");
      notePlayState = NoteState.playing;
      AppConstants.exoPlayerChannel.invokeMethod("playAudio");
      update();
      return true;
    }
    return false;
  }

  Future<void> stopNote() async {
    if (!note.isImage) {
      notePlayState = NoteState.paused;
      percentageProgress = 0.0;
      update();
      AppConstants.exoPlayerChannel.invokeMethod("stopAudio");
    }
  }

  Future<void> pauseNote() async {
    if (!note.isImage) {
      notePlayState = NoteState.paused;
      update();
      AppConstants.exoPlayerChannel.invokeMethod("pauseAudio");
    }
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
    if (note.isImage) {
      if (Platform.isAndroid) {
        Share.shareFiles([note.audioFile], text: "Photo taken with Elementa");
      } else {
        Share.shareFiles([note.audioFile],
            text: "Photo taken with Elementa",
            sharePositionOrigin: Rect.fromLTWH(0, 0, 2, 2 / 2));
      }
    }
    // AUDIO/TEXT NOTE
    else {
      if (Platform.isAndroid) {
        Share.shareFiles([absolutePath], text: note.description);
      } else {
        Share.shareFiles([absolutePath],
            text: note.description,
            sharePositionOrigin: Rect.fromLTWH(0, 0, 2, 2 / 2));
      }
    }
    elementaService.createEvent('share_note', {});
  }

  Future<String> translate() async {
    var response = await networkService
        .postTranslation(sprintf(AzureTranslateUrl.translateUrl, []), body: [
      {"Text": "${note.description}"}
    ]);
    print(response.data[0]['translations'][0]['text']);
    var translation = response.data[0]['translations'][0]['text'];
    note.translation = "TRANSLATION :  \n" + translation.toString();
    update();
    elementaService.createEvent('translate_note', {});
    return response.toString();
  }

  void showTable() {
    print(note.wordTimestamps.length);
    note.wordTimestamps.forEach((element) {
      List templist = [];
      var startingTime = int.parse(element['offset']) / 10000;
      var endingTime = startingTime + (int.parse(element['duration']) / 10000);
      print(element['word']);
      print(startingTime);
      print(endingTime);
      templist.add(element['word']);
      templist.add(startingTime);
      templist.add(endingTime);
      wordTimeStampData.add(templist);
      templist = [];
    });
    Get.dialog(MetaOverlay());
  }

  void save() {
    noteState = NoteState.normal;
    note.description = newNoteDescrption;
    update();
  }

  void edit() {
    newNoteDescrption = note.description;
    noteState = NoteState.edit;
    elementaService.createEvent('edit_note', {});
    update();
  }

  int durationReadable(int durationRaw) {
    double rawSeconds = durationRaw / 1000;
    return rawSeconds.toInt();
  }

  Future<dynamic> exoPlayerCallback(MethodCall methodCall) async {
    switch (methodCall.method) {
      case "noteTimestamp":
        print("noteTimestamp called at noteStamp");
        noteCurrentPlayBackTime = methodCall.arguments;
        percentageProgress = noteCurrentPlayBackTime / noteDuration;
        update();
        break;
      case "audioFinished":
        print('audio finshed');
        noteCurrentPlayBackTime = 0;
        percentageProgress = 0.0;
        notePlayState = NoteState.normal;
        update();
        break;
      default:
        throw "Uncaught exoplayer method in flutter";
    }
    return;
  }
}
