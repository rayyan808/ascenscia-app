import 'package:ascenscia/app/data/models/settings_model.dart';
import 'package:ascenscia/app/data/models/state_model.dart';
import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/services/notes_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

class SendingNotesOverlay extends StatelessWidget {
  ExperimentController controller = Get.find<ExperimentController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        padding: const EdgeInsets.all(20.0),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('Sending notes ..',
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
            child: Lottie.asset('assets/lottie/sending_eln.json'),
          )
        ]),
      ),
    );
  }
}
