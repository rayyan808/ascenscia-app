import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/app/widgets/progress_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

class TranscribingNotesOverlay extends StatelessWidget {
  final ExperimentController experimentController;

  const TranscribingNotesOverlay({required this.experimentController});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        padding: const EdgeInsets.all(20.0),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('Transcribing notes',
              textAlign: TextAlign.center,
              style: Theme.of(Get.context!).textTheme.displayLarge),
          SizedBox(
            height: 10,
          ),
          Container(
            height: 250,
            width: 250,
            child: Lottie.asset('assets/lottie/transcribing_notes.json'),
          ),
          Container(
              width: 250,
              child: ProgressBar(
                  maxValue: experimentController
                      .notesService.untranscribedNotesAmount,
                  backgroundColor: UiConstants.successColorFaded,
                  valueColor: UiConstants.successColor,
                  value: experimentController.notesService
                      .getTranscribingNotesProgress())),
          Padding(
            padding: EdgeInsets.all(8.0),
            child: Text(
                'Note ${experimentController.notesService.transcribedNotesCount} out of ${experimentController.notesService.untranscribedNotesAmount}',
                textAlign: TextAlign.center),
          ),
        ]),
      ),
    );
  }
}
