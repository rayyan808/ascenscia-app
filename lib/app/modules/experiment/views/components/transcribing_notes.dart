import 'package:elementa/app/data/models/state_model.dart';
import 'package:elementa/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:elementa/app/services/notes_service.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

class TranscribingNotesOverlay extends StatelessWidget {
  NotesService notesService = Get.find<NotesService>();
  ExperimentController controller = Get.find<ExperimentController>();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        padding: const EdgeInsets.all(20.0),
        child:
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                 Text('Transcribing your notes..', textAlign: TextAlign.center,
                    style: Theme.of(Get.context!).textTheme.headline1),
                SizedBox(
                  height: 10,
                ),
                Text('Note ${controller.transcribeCount}...', textAlign: TextAlign.center,
                    style: Theme.of(Get.context!).textTheme.headline1),
                Container(
                  height: 250,
                  width: 250,
                  child: Lottie.asset('assets/lottie/transcribing_notes.json'),
                )
              ]
            ),
        ),
    );
  }
}
