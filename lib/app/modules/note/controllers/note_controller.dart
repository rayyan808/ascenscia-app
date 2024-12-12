import 'dart:convert';
import 'dart:io';
import 'package:ascenscia/app/app_api_url.dart';
import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/models/note_model.dart';
import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/modules/experiment/state/experiment_state.dart';
import 'package:ascenscia/app/services/audio_service.dart';
import 'package:ascenscia/app/services/elementa_service.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notes_service.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/services/timeline_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/app/widgets/confirm_dialog.dart';
import 'package:ascenscia/main.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sprintf/sprintf.dart';

class NoteController extends ChangeNotifier {
  NotesService notesService = getIt<NotesService>();
  SettingsService settingsService = getIt<SettingsService>();
  ElementaService elementaService = getIt<ElementaService>();
  TimelineService timelineService = getIt<TimelineService>();
  AudioService audioService = getIt<AudioService>();
  NoteState noteState = NoteState.normal;
  NetworkService networkService = getIt<NetworkService>();
  NotificationService notificationService = getIt<NotificationService>();
  PlaybackState notePlayState =  PlaybackState.ready;
  late NoteModel note;
  String newNoteDescrption = "";
  int noteDuration = 0;
  double percentageProgress = 0.0;
  String translationLanguage = '';
  bool showNotePlayControls = true;
  String? _documentsPath;
  String oldNoteDescription = "";
  late ExperimentController experimentController;
  late RestorableExperimentState experimentState;
  LoadingState loadingState = LoadingState.waiting;
  late BuildContext context;

  NoteController(BuildContext context, NoteModel _note,
      ExperimentController _experimentController) {
    this.note = _note;
    this.context = context;
    this.experimentController = _experimentController;
    this.experimentState = _experimentController.experimentState;
    if (note.isTextOnly == true) {
      showNotePlayControls = false;
      notifyListeners();
    }
    translationLanguage = settingsService.getTranslationLanguage();
    print(translationLanguage);
    manageDirectory();
  }

  void manageDirectory() async {
    final Directory? directory = Platform.isAndroid
        ? await getExternalStorageDirectory()
        : await getApplicationDocumentsDirectory();
    _documentsPath = directory!.path;
    var filename = note.audioFile
        .substring(note.audioFile.lastIndexOf(Platform.pathSeparator));
    var absolutePath = _documentsPath! + Platform.pathSeparator + filename;
    absolutePath =
        Platform.isAndroid ? absolutePath : absolutePath.substring(1);
    loadNoteAudio(absolutePath);
  }

  void loadNoteAudio(String absolutePath) async {
    audioService.removeListener(handleAudioEvents);
    audioService.addListener(handleAudioEvents);
    noteDuration = await audioService.assignAudioForPlayback(absolutePath);
  }

  void handleAudioEvents() {
    percentageProgress = audioService.currentAudio.percentageProgress;
    notePlayState = audioService.currentAudio.state;
    notifyListeners();
  }

  @override
  void dispose() {
    audioService.removeListener(handleAudioEvents);
    super.dispose();
  }

  void deleteNote(BuildContext context) async {
    var result = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return ConfirmDialog(
          title: DialogTitle.areYouSure,
          content: DialogMessage.deleteNote,
          cancelAction: DialogActions.cancel,
          proceedAction: DialogActions.delete,
        );
      },
    );
    if (result == true) {
      notesService.deleteNote(note);
      experimentController.saveableQueryExecuted(true);
      notifyListeners();
    }
    Navigator.pop(context);
  }

  Future<bool> playNote() async {
    if (!note.isImage) {
      print("PLAYING NOTE @ ${note.audioFile}");
      notePlayState = PlaybackState.playing;
      audioService.playAssignedAudio();
      return true;
    }
    return false;
  }

  Future<void> stopNote() async {
    if (!note.isImage) {
      notePlayState = PlaybackState.stopped;
      percentageProgress = 0.0;
      audioService.stopAssignedAudio();
      notifyListeners();
    }
  }

  Future<void> pauseNote() async {
    if (!note.isImage) {
      notePlayState = PlaybackState.paused;
      audioService.pauseAssignedAudio();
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
        Share.shareXFiles([XFile(note.audioFile)],
            text: "Photo taken with Elementa");
      } else {
        Share.shareXFiles([XFile(note.audioFile)],
            text: "Photo taken with Elementa",
            sharePositionOrigin: Rect.fromLTWH(0, 0, 2, 2 / 2));
      }
    }
    // AUDIO/TEXT NOTE
    else {
      if (Platform.isAndroid) {
        Share.shareXFiles([XFile(absolutePath)], text: note.description);
      } else {
        Share.shareXFiles([XFile(absolutePath)],
            text: note.description,
            sharePositionOrigin: Rect.fromLTWH(0, 0, 2, 2 / 2));
      }
    }
    elementaService.createEvent('share_note', {});
  }

  Future<void> translate() async {
    var response = await networkService
        .postTranslation(sprintf(DeeplTranslateUrl.translateUrl, []), body: {
      "text": ["${note.description}"],
      "target_lang": settingsService.getTranslationLanguage().toString()
    });
    try {
      var jsonResponse = json.decode(utf8.decode(response.bodyBytes));
      var translation = jsonResponse['translations'][0]['text'];
      if (translation == null) {
        notificationService.notifyClientError(context,
            "Error translating: Incorrect response from translation serivce");
      } else {
        note.translation = "Translation : " + translation.toString();
        note.serverState = NoteModelServerState.editedNotSent;
        experimentController.saveableQueryExecuted(true);
        notifyListeners();
        elementaService.createEvent('translate_note', {});
      }
    } catch (e) {
      print(e.toString());
      notificationService.notifyClientError(context, "Error translating: $e");
    }
  }

  Future<void> protocolizeNote() async {
    experimentState.value.protocolizingState = LoadingState.waiting;
    noteState = NoteState.loading;
    notifyListeners();
    var data = {
      "model": "gpt-4-turbo",
      "messages": [
        {
          "role": "system",
          "content":
              "You will now act as a protocol generator for lab research. I will give you some raw text, and you will split it up in steps to make a step-by-step protocol. When you split up the protocol steps, do NOT make incubation of something a seperate step. The text is: ${note.description}. Do not hallucinate extra steps. Keep the steps to a minimum. Give the steps numbers and the word step. Start the response with 'Protocol from Ascenscia Note:'"
        },
        {"role": "user", "content": "${note.description}"}
      ],
      "temperature": 0.5,
      "max_tokens": 1000,
      "top_p": 1,
      "n": 1,
      "stop": ["Protocol:"]
    };
    try {
      var response = await networkService.postOpenAIRequest(data);
      var jsonResponse = json.decode(response.body);
      print(jsonResponse);
      var protocol =
          jsonResponse["choices"][0]["message"]["content"].toString().trim();
      notesService.notes
          .add(NoteModel.fromText("PROTOCOLIZED NOTE: $protocol"));
      experimentController.saveableQueryExecuted(true);
    } catch (e) {
      print(e);
      throw Exception("Failed to generate protocol");
    } finally {
      experimentState.value.protocolizingState = LoadingState.done;
      experimentController.saveableQueryExecuted(true);
      notifyListeners();
      Navigator.pop(context);
      notificationService.notifyClientSuccess(
          context, SnackBarMessage.noteProtocolized);
    }
  }

  void save() {
    noteState = NoteState.normal;
    timelineService.editedNote(note.description, newNoteDescrption);
    if (oldNoteDescription != newNoteDescrption) {
      note.serverState = NoteModelServerState.editedNotSent;
      experimentController.saveableQueryExecuted(true);
    }
    note.description = newNoteDescrption;
    Navigator.pop(context);
  }

  void edit() {
    oldNoteDescription = note.description;
    newNoteDescrption = note.description;
    noteState = NoteState.edit;
    notifyListeners();
    elementaService.createEvent('edit_note', {});
  }

  int durationReadable(int durationRaw) {
    double rawSeconds = durationRaw / 1000;
    return rawSeconds.toInt();
  }
}
