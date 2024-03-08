import 'package:bubble/bubble.dart';
import 'package:ascenscia/app/modules/tutorial/controllers/tutorial_controller.dart';
import 'package:ascenscia/app/services/activity_service.dart';
import 'package:ascenscia/app/services/service_helpers.dart/activity_helper.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

class firstStep extends StatefulWidget {
  ActivityService activityService = Get.find<ActivityService>();
  bool success = false;

  @override
  State<StatefulWidget> createState() {
    return new firstStepState();
  }
}

class firstStepState extends State<firstStep> {
  TutorialController tutorialController = Get.find<TutorialController>();

  @override
  void initState() {
    super.initState();

    widget.activityService.startVoiceAssisant();
    widget.activityService.speakTTS(
        "Before every command, just say my name to activate me. It is Ascentia. Could you try to activate me?");
    widget.activityService.setWakewordCatcher(true);
  }

  // void success(){
  //   widget.success = true;
  // }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TutorialController>(
        builder: (tutorialController) => Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Container(
                width: MediaQuery.of(context).size.width * 0.8,
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                    color: Theme.of(context!).colorScheme.background,
                    borderRadius: BorderRadius.circular(10)),
                child: Column(children: [
                  Row(
                    children: [
                      Expanded(
                        child: Bubble(
                          color: Theme.of(context!).colorScheme.surface,
                            margin: BubbleEdges.only(top: 10),
                            nip: BubbleNip.rightTop,
                             borderColor: Theme.of(context).colorScheme.surface,
                            child: Text(
                                "Before every command, just say my name to activate me. \n\n It is 'Ascenscia'.",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    color: Theme.of(context).colorScheme.secondary,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 16))),
                      ),
                      SizedBox(
                        width: 5,
                      ),
                      Expanded(
                        child: Image.asset(
                          "assets/images/robot.png",
                          width: 120,
                          height: 140,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  Bubble(
                      margin: BubbleEdges.only(top: 10),
                      nip: BubbleNip.no,
                      alignment: Alignment.center,
                      color: Theme.of(context).colorScheme.primary,
                      child: Text("Could you try to activate me?",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.background,
                              fontWeight: FontWeight.w500,
                              fontSize: 16))),
                  SizedBox(
                    height: 20,
                  ),
                  tutorialController.firstStepSuccess
                      ? Lottie.asset('assets/lottie/qrsuccess2.json',
                          repeat: false, width: 150)
                      : Lottie.asset('assets/lottie/mic_pulse_purple.json',
                          repeat: true, width: 150)
                  //           ElevatedButton(
                  //           style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(
                  //           borderRadius: BorderRadius.circular(12))),
                  //               child: Text('Press me'),
                  //               onPressed: () =>
                  //               setState(() {
                  //               widget.success = true;
                  //               })
                  // )
                ]))));
  }
}
