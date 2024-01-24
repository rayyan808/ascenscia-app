import 'package:bubble/bubble.dart';
import 'package:ascenscia/app/modules/experiment/views/components/protocol_card.dart';
import 'package:ascenscia/app/modules/tutorial/controllers/tutorial_controller.dart';
import 'package:ascenscia/app/modules/tutorial/views/components/tutorialProtocolCard.dart';
import 'package:ascenscia/app/services/activity_service.dart';
import 'package:ascenscia/app/services/service_helpers.dart/activity_helper.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

class eightStep extends StatefulWidget{
  ActivityService activityService = Get.find<ActivityService>();

  @override
  State<StatefulWidget> createState() {
    return new eightStepState();
  }
}


class eightStepState extends State<eightStep>{
  TutorialController tutorialController = Get.find<TutorialController>();

  @override
  void initState() {
    super.initState();
    widget.activityService.speakTTS("Remember the mic button? When you are making a note you can use it to stop your note. If you don't press it I will wait until you finished speaking. Let's try it out!");
    widget.activityService.setWakewordCatcher(true);
  }

  @override
  Widget build(BuildContext context) { return GetBuilder<TutorialController>(
      builder: (tutorialController) =>
          Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Container(
                  width: MediaQuery.of(context).size.width * 0.8,
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                      color:Theme.of(context!).colorScheme.background,
                      borderRadius: BorderRadius.circular(10)),
                  child:  Column(
                      children: [
                        Row(
                          children: [
                            Expanded(child:
                            Bubble(
                              color: Theme.of(context!).colorScheme.surface,
                                margin: BubbleEdges.only(top: 10),
                                nip: BubbleNip.rightTop,
                                 borderColor: Theme.of(context).colorScheme.secondary,
                                child: Text("Click the stop button to make me stop taking your note.",
                                    textAlign: TextAlign.center, style: TextStyle(
                                        color: Theme.of(context).colorScheme.secondary,
                                        fontWeight: FontWeight.w500,
                                        fontSize: 16))
                            ),),
                            SizedBox(
                              width: 5,
                            ),
                            Expanded(child: Image.asset(
                              "assets/images/robot.png",
                              width: 120,
                              height: 140,
                              fit: BoxFit.contain,
                            ),),
                          ],
                        ),
                        SizedBox(
                          height: 80,
                        ),
                        FloatingActionButton(
                          backgroundColor: Theme.of(context!).colorScheme.surface,
                          elevation: 5,
                          child: !tutorialController.spinnerState ? Icon(
                            Icons.mic, color: Theme.of(context).iconTheme.color, size: 30,) : Icon(Icons.stop, color: Theme.of(context).iconTheme.color, size: 30,),
                          onPressed: () { tutorialController.onStopTap();
                          }, //params
                        ),
                        SizedBox(
                          height: 10,
                        ),
                        tutorialController.eightStepSuccess ? Lottie.asset('assets/lottie/qrsuccess2.json', repeat: false, width: 60)  :
                        Lottie.asset('assets/lottie/mic_pulse_purple.json', repeat: true, width: 60)
                        //           ElevatedButton(
                        //           style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(
                        //           borderRadius: BorderRadius.circular(12))),
                        //               child: Text('Press me'),
                        //               onPressed: () =>
                        //               setState(() {
                        //               widget.success = true;
                        //               })
                        // )
                      ]))
          ));
  }
}