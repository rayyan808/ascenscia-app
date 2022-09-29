import 'package:bubble/bubble.dart';
import 'package:elementa/app/modules/tutorial/controllers/tutorial_controller.dart';
import 'package:elementa/app/services/activity_service.dart';
import 'package:elementa/app/services/service_helpers.dart/activity_helper.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

class thirdStep extends StatefulWidget{
  ActivityService activityService = Get.find<ActivityService>();
  bool success = false;

  @override
  State<StatefulWidget> createState() {
    return new thirdStepState();
  }
}


class thirdStepState extends State<thirdStep>{
  TutorialController tutorialController = Get.find<TutorialController>();

  @override
  void initState() {
    super.initState();
    widget.activityService.speakTTS("You are really getting the hang of this! Another way to wake me up is by pressing the mic button.");
    widget.activityService.setWakewordCatcher(false);
  }

  // void success(){
  //   widget.success = true;
  // }

  @override
  Widget build(BuildContext context) { return GetBuilder<TutorialController>(
      builder: (tutorialController) =>
          Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Container(
                  width: MediaQuery.of(context).size.width * 0.8,
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10)),
                  child:  Column(
                      children: [
                        Row(
                          children: [
                            Expanded(child:
                            Bubble(
                                margin: BubbleEdges.only(top: 10),
                                nip: BubbleNip.rightTop,
                                color: UiConstants.primaryColorFaded,
                                child: Text("Press the mic button to activate me",
                                    textAlign: TextAlign.center, style: TextStyle(
                                        color: UiConstants.secondaryColor,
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
                          height: 10,
                        ), SizedBox(
                          height: 10,
                        ),
                        SizedBox(
                          height: 20,
                        ),
                        FloatingActionButton(
                          backgroundColor: Colors.white,
                          elevation: 5,
                          child: !tutorialController.spinnerState ? Icon(
                            Icons.mic, color: UiConstants.secondaryColor, size: 30,) : Lottie.asset('assets/lottie/mic_.json'),
                          onPressed: () { tutorialController.onMicTap();
                          }, //params
                        ),
                        SizedBox(
                          height: 20,
                        ),
                        tutorialController.thirdStepSuccess ? Lottie.asset('assets/lottie/qrsuccess2.json', repeat: false, width: 80)  :
                        Lottie.asset('assets/lottie/mic_pulse.json', repeat: true, width: 60)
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