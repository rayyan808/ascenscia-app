import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

class SummarizingNotesOverlay extends StatelessWidget {
  late final ExperimentController experimentController;
  SummarizingNotesOverlay(ExperimentController controller) {
    this.experimentController = controller;
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        padding: const EdgeInsets.all(20.0),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('Summarizing notes',
              textAlign: TextAlign.center,
              style: Theme.of(Get.context!).textTheme.displayLarge),
          SizedBox(
            height: 10,
          ),
          //Text('${controller.untranscribedNotesCount}', textAlign: TextAlign.center,
          //style: Theme.of(Get.context!).textTheme.displayLarge),
          Container(
            height: 250,
            width: 250,
            child: Lottie.asset('assets/lottie/transcribing_notes.json'),
          )
        ]),
      ),
    );
  }
}
