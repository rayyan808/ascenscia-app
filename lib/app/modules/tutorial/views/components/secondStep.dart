import 'package:bubble/bubble.dart';
import 'package:elementa/app/modules/tutorial/controllers/tutorial_controller.dart';
import 'package:elementa/app/services/activity_service.dart';
import 'package:elementa/app/services/service_helpers.dart/activity_helper.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

class secondStep extends StatefulWidget{
  ActivityService activityService = Get.find<ActivityService>();
  bool success = false;

  @override
  State<StatefulWidget> createState() {
    return new secondStepState();
  }
}


class secondStepState extends State<secondStep>{
  TutorialController tutorialController = Get.find<TutorialController>();

  @override
  void initState() {
    super.initState();
    // widget.activityService.startVoiceAssisant();
    widget.activityService.setWakewordCatcher(true);
    widget.activityService.speakTTS("Good job! Let's try that 3 more times");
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
                                child: Text("Good job! \n\n Lets try that 3 more times.",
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
                        Bubble(
                            margin: BubbleEdges.only(top: 10),
                            nip: BubbleNip.no,
                            alignment: Alignment.center,
                            color: UiConstants.primaryColor,
                            child: Text("Activate me 3 more times",
                                textAlign: TextAlign.center, style: TextStyle(
                                    color: UiConstants.backgroundColor,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 16))
                        ),
                        SizedBox(
                          height: 20,
                        ),
                        Row(
                          children: [
                            Expanded(
                              child:   tutorialController.secondStepSuccess ? Lottie.asset('assets/lottie/qrsuccess2.json', repeat: false, width: 150)  :
                              Lottie.asset('assets/lottie/mic_pulse.json', repeat: true, width: 150),
                            ),
                            Expanded(
                              child:   tutorialController.secondStepSuccess ? Lottie.asset('assets/lottie/qrsuccess2.json', repeat: false, width: 150)  :
                              Lottie.asset('assets/lottie/mic_pulse.json', repeat: true, width: 150),
                            ),
                            Expanded(
                              child:   tutorialController.secondStepSuccess ? Lottie.asset('assets/lottie/qrsuccess2.json', repeat: false, width: 150)  :
                              Lottie.asset('assets/lottie/mic_pulse.json', repeat: true, width: 150),
                            ),
                          ],
                        )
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