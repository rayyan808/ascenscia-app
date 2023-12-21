import 'dart:io';
import 'dart:io' as io;
import 'package:ascenscia/app/app_constants.dart';
import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/models/note_model.dart';
import 'package:ascenscia/app/modules/tutorial/views/components/eightStep.dart';
import 'package:ascenscia/app/modules/tutorial/views/components/eleventhStep.dart';
import 'package:ascenscia/app/modules/tutorial/views/components/fifthStep.dart';
import 'package:ascenscia/app/modules/tutorial/views/components/firstStep.dart';
import 'package:ascenscia/app/modules/tutorial/views/components/fourthStep.dart';
import 'package:ascenscia/app/modules/tutorial/views/components/ninthStep.dart';
import 'package:ascenscia/app/modules/tutorial/views/components/secondStep.dart';
import 'package:ascenscia/app/modules/tutorial/views/components/seventhStep.dart';
import 'package:ascenscia/app/modules/tutorial/views/components/sixthStep.dart';
import 'package:ascenscia/app/modules/tutorial/views/components/tenthStep.dart';
import 'package:ascenscia/app/modules/tutorial/views/components/thirdStep.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/services/activity_service.dart';
import 'package:ascenscia/app/services/service_helpers.dart/activity_helper.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intro_slider/intro_slider.dart';
import 'package:path_provider/path_provider.dart';

class TutorialController extends GetxController {
  ActivityService activityService = Get.find<ActivityService>();
  SettingsService settingsService = Get.find<SettingsService>();
  List<Slide> slides = [];

  BuildContext? context = Get.context;

  bool firstStepSuccess = false;
  bool secondStepSuccess = false;
  int currentIndex = 0;
  int succesFullActivations = 0;

  bool secondStepFirstActivation = false;
  bool secondStepSecondActivation = false;
  bool secondStepThirdActivation = false;

  bool thirdStepSuccess = false;
  bool spinnerState = false;

  bool fourthStepSuccess = false;
  int fourthStepSelectedStep = -1;

  bool fifthStepSuccess = false;
  int fifthStepSelectedStep = 0;

  bool sixthStepSuccess = false;
  int sixthStepSelectedStep = 1;

  bool eightStepSuccess = false;
  bool eightSpinnerState = false;

  bool ninthStepSuccess = false;
  bool ninthStepShowMicButton = true;
  bool spinnerStateNote = false;

  late NoteModel tutorialNote =
      new NoteModel(audioFile: "initial", description: "initial");
  String newNoteDescrption = "";

  NoteState noteState = NoteState.normal;
  NoteState notePlayState = NoteState.normal;

  bool audioPathReady = false;
  bool showNoteStopButton = false;

  int noteCurrentPlayBackTime = 0;
  double percentageProgress = 0.0;
  int noteDuration = 0;
  String? _documentsPath;

  bool playBackNote = false;
  bool editNote = false;

  late Function goToTab;

  @override
  void onInit() {
    super.onInit();
    slides.add(
      Slide(
        title: "Tutorial",
        styleTitle: TextStyle(
          color: Theme.of(context!).colorScheme.secondary,
          fontWeight: FontWeight.bold,
          fontSize: 30.0,
        ),
        centerWidget: Padding(
            padding: EdgeInsets.all(10),
            child: Column(
              children: [
                Text(
                  "Welcome to Ascenscia! This is a tutorial to help you use the voice assistant. Press exit if you do not feel like it right now.\n \n For this tutorial to work, please turn up your sound!",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Theme.of(context!).colorScheme.secondary,
                    fontWeight: FontWeight.w400,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: onSkipPress,
                  child: Text('Start tutorial'),
                ),
              ],
            )),
        backgroundColor: Theme.of(context!).colorScheme.background,
      ),
    );
    slides.add(
      Slide(
        title: "Waking me up",
        styleTitle: TextStyle(
          color: Theme.of(context!).colorScheme.secondary,
          fontWeight: FontWeight.bold,
          fontSize: 30.0,
        ),
        centerWidget: firstStep(),
        backgroundColor: Theme.of(context!).colorScheme.background,
      ),
    );
    slides.add(
      Slide(
        title: "Waking me up",
        styleTitle: TextStyle(
          color: Theme.of(context!).colorScheme.secondary,
          fontWeight: FontWeight.bold,
          fontSize: 30.0,
        ),
        centerWidget: secondStep(),
        backgroundColor: Theme.of(context!).colorScheme.background,
      ),
    );
    slides.add(
      Slide(
        title: "Waking me up",
        styleTitle: TextStyle(
          color: Theme.of(context!).colorScheme.secondary,
          fontWeight: FontWeight.bold,
          fontSize: 30.0,
        ),
        centerWidget: thirdStep(),
        backgroundColor: Theme.of(context!).colorScheme.background,
      ),
    );
    slides.add(
      Slide(
        title: "Protocol Navigation",
        styleTitle: TextStyle(
          color: Theme.of(context!).colorScheme.secondary,
          fontWeight: FontWeight.bold,
          fontSize: 30.0,
        ),
        centerWidget: fourthStep(),
        backgroundColor:Theme.of(context!).colorScheme.background,
      ),
    );
    slides.add(
      Slide(
        title: "Protocol Navigation",
        styleTitle: TextStyle(
          color: Theme.of(context!).colorScheme.secondary,
          fontWeight: FontWeight.bold,
          fontSize: 30.0,
        ),
        centerWidget: fifthStep(),
        backgroundColor: Theme.of(context!).colorScheme.background,
      ),
    );
    slides.add(
      Slide(
        title: "Protocol Navigation",
        styleTitle: TextStyle(
          color: Theme.of(context!).colorScheme.secondary,
          fontWeight: FontWeight.bold,
          fontSize: 30.0,
        ),
        centerWidget: sixthStep(),
        backgroundColor: Theme.of(context!).colorScheme.background,
      ),
    );
    slides.add(
      Slide(
        title: "Summary",
        styleTitle: TextStyle(
          color: Theme.of(context!).colorScheme.secondary,
          fontWeight: FontWeight.bold,
          fontSize: 30.0,
        ),
        centerWidget: seventhStep(),
        backgroundColor:Theme.of(context!).colorScheme.background,
      ),
    );
    slides.add(
      Slide(
        title: "Take a note",
        styleTitle: TextStyle(
          color: Theme.of(context!).colorScheme.secondary,
          fontWeight: FontWeight.bold,
          fontSize: 30.0,
        ),
        centerWidget: eightStep(),
        backgroundColor: Theme.of(context!).colorScheme.background,
      ),
    );
    slides.add(
      Slide(
        title: "Take a note",
        styleTitle: TextStyle(
          color: Theme.of(context!).colorScheme.secondary,
          fontWeight: FontWeight.bold,
          fontSize: 30.0,
        ),
        centerWidget: ninthStep(),
        backgroundColor: Theme.of(context!).colorScheme.background,
      ),
    );
    slides.add(
      Slide(
        title: "Take a note",
        styleTitle: TextStyle(
          color: Theme.of(context!).colorScheme.secondary,
          fontWeight: FontWeight.bold,
          fontSize: 30.0,
        ),
        centerWidget: tenthStep(),
        backgroundColor:Theme.of(context!).colorScheme.background,
      ),
    );
    slides.add(
      Slide(
        title: "Summary",
        styleTitle: TextStyle(
          color: Theme.of(context!).colorScheme.secondary,
          fontWeight: FontWeight.bold,
          fontSize: 30.0,
        ),
        centerWidget: eleventhStep(),
        backgroundColor:Theme.of(context!).colorScheme.background,
      ),
    );
  }

  void tabChanged(int? index) {
    print(index);
    currentIndex = index!;
    update();
  }

  void navigateWithDelay(int step, int time) async {
    await Future.delayed(Duration(seconds: time));
    goToTab(step);
  }

  void onSkipPress() {
    activityService.invokeMethod("stopTTS", null);
    goToTab(currentIndex + 1);
  }

  void onMicTap() {
    spinnerState = true;
    thirdStepSuccess = true;
    update();
    activityService.setWakewordCatcher(true);
    activityService.invokeMethod("overrideWakeword", null);
    activityService.speakTTS(
        "Great! Since you can hear the beep, you know I am listening for commands! Lets move on to do some commands!");
    activityService.setWakewordCatcher(false);
    navigateWithDelay(4, 9);
  }

  void onMicTapNote() {
    spinnerStateNote = true;
    activityService.invokeMethod("overrideWakeword", null);
    update();
  }

  void onStopTap() {
    if (currentIndex == 8) {
      eightSpinnerState = true;
      eightStepSuccess = true;
      update();
      activityService.setWakewordCatcher(false);
      activityService
          .speakTTS("Allright, I think you know enough to take a note!");
      navigateWithDelay(9, 4);
    } else {
      activityService.invokeMethod("stopNote", null);
    }
  }

  @override
  void onReady() {
    super.onReady();
    activityService.latchTutorialController();
  }

  Future<void> getNoteTranscript(NoteModel noteModel) async {
    noteModel.transcriptState = NoteModelTranscriptState.loading;
    var audioPath = noteModel.audioFile;
    if (io.Platform.isIOS) {
      final io.Directory? directory = await getApplicationDocumentsDirectory();
      var filename = noteModel.audioFile.substring(
          noteModel.audioFile.lastIndexOf(io.Platform.pathSeparator));
      audioPath = directory!.path + io.Platform.pathSeparator + filename;
      audioPath = audioPath.substring(1);
    }
    var result =
        await activityService.invokeMethod("transcribeNote", audioPath);
    debugPrint("Note Transcription Response.");
    print(result);
    var x = result as String;
    noteModel.description = x;
    noteModel.transcriptState = NoteModelTranscriptState.done;
    update();

    // LOAD IN AUDIO
    final Directory? directory = Platform.isAndroid
        ? await getExternalStorageDirectory()
        : await getApplicationDocumentsDirectory();
    _documentsPath = directory!.path;
    var filename = tutorialNote.audioFile
        .substring(tutorialNote.audioFile.lastIndexOf(Platform.pathSeparator));
    var absolutePath = _documentsPath! + Platform.pathSeparator + filename;
    if (Platform.isAndroid) {
      noteDuration = await AppConstants.exoPlayerChannel.invokeMethod(
          "loadAudio",
          absolutePath); //@TODO: LIRRY loadAudio needs to be called when the note dialog loads, loadAudio returns noteduration
    } else {
      AppConstants.exoPlayerChannel.invokeMethod(
          "loadAudio",
          absolutePath
              .substring(1)); //@TODO: iOS implementation of duration callback
      //audioPlayer.play(absolutePath, isLocal: true);
    }
  }

  void edit() {
    newNoteDescrption = tutorialNote.description;
    noteState = NoteState.edit;
    update();
  }

  void save() {
    noteState = NoteState.normal;
    tutorialNote.description = newNoteDescrption;
    editNote = true;
    update();
    finished();
  }

  Future<bool> playNote() async {
    if (!tutorialNote.isImage) {
      playBackNote = true;
      debugPrint("PLAYING NOTE @ ${tutorialNote.audioFile}");
      notePlayState = NoteState.playing;
      AppConstants.exoPlayerChannel.invokeMethod("playAudio");
      update();
      finished();
      return true;
    }
    return false;
  }

  void finished() {
    if (playBackNote == true && editNote == true) {
      activityService.speakTTS(
          "I see you learned a lot! There is a lot of other commands I can do");
      navigateWithDelay(11, 5);
    }
  }

  Future<void> stopNote() async {
    if (!tutorialNote.isImage) {
      notePlayState = NoteState.paused;
      percentageProgress = 0.0;
      update();
      AppConstants.exoPlayerChannel.invokeMethod("stopAudio");
    }
  }

  Future<void> pauseNote() async {
    if (!tutorialNote.isImage) {
      notePlayState = NoteState.paused;
      update();
      AppConstants.exoPlayerChannel.invokeMethod("pauseAudio");
    }
  }

  int durationReadable(int durationRaw) {
    double rawSeconds = durationRaw / 1000;
    return rawSeconds.toInt();
  }

  Future<dynamic> exoPlayerCallback(MethodCall methodCall) async {
    switch (methodCall.method) {
      case "noteTimestamp":
        debugPrint("noteTimestamp called at noteStamp");
        noteCurrentPlayBackTime = methodCall.arguments;
        percentageProgress = noteCurrentPlayBackTime / noteDuration;
        update();
        break;
      case "audioFinished":
        debugPrint('audio finshed');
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

  Widget renderDoneBtn() {
    return ElevatedButton(
        style: ElevatedButton.styleFrom(
          primary: UiConstants.redAccent,
        ),
        onPressed: () => willExitTutorial(),
        child:
            Text("EXIT", style: TextStyle(color: Colors.white, fontSize: 16)));
  }

  Widget renderSkipBtn() {
    BuildContext? context = Get.context;
    return Text(
      "SKIP STEP",
      style: TextStyle(color: Theme.of(context!).colorScheme.primary, fontSize: 14),
    );
  }

  Widget titleWidget(String title) {
    return Container(
        width: double.infinity,
        child: Row(
          // mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(flex: 4, child: Container()),
            Expanded(
              flex: 10,
              child: Text(
                title,
                style: TextStyle(
                    color: Theme.of(context!).colorScheme.secondary,
                    fontSize: 30,
                    fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(
                flex: 2,
                child: IconButton(
                    onPressed: () => willExitTutorial(),
                    icon: Icon(Icons.exit_to_app))),
          ],
        ));
  }

  Future<void> willExitTutorial() async {
    activityService.setWakewordCatcher(false);
    ActivityService.activityChannel.invokeMethod("filterIntent", null);
    ActivityService.activityChannel.invokeMethod("stopVoiceAssisant", null);
    stopVoiceAssisant();
    currentIndex = 0;
    bool virg = await settingsService.gettutorialVirgin();
    if (virg == true) {
      settingsService.currentSettings.tutorialVirgin = false;
      settingsService.saveSettings();
      Get.offAndToNamed(Routes.ELN);
    } else {
      Get.offAndToNamed(Routes.HOME);
    }
    Get.delete<TutorialController>();
  }

  void onDonePress() async {
    activityService.setWakewordCatcher(false);
    ActivityService.activityChannel.invokeMethod("filterIntent", null);
    stopVoiceAssisant();
    debugPrint("End of slides");
    currentIndex = 0;
    bool virg = await settingsService.gettutorialVirgin();
    if (virg == true) {
      settingsService.setTutorialVirgin(false);
      settingsService.saveSettings();
      Get.offAndToNamed(Routes.ELN);
    } else {
      Get.offAndToNamed(Routes.HOME);
    }
    Get.delete<TutorialController>();
  }

  void stopVoiceAssisant() async {
    activityService.invokeMethod("stopTTS", null);
    activityService.invokeMethod("stopVoiceAssistant", null);
    io.Platform.isAndroid
        ? activityService.invokeMethod("releaseAzure", null)
        : activityService.invokeMethod("releaseResources", null);
  }

  @override
  void onClose() {
    activityService.stopVoiceAssistant();
  }
}
