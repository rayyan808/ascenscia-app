import 'package:bubble/bubble.dart';
import 'package:ascenscia/app/modules/tutorial/controllers/tutorial_controller.dart';
import 'package:ascenscia/app/services/activity_service.dart';
import 'package:ascenscia/app/services/service_helpers.dart/activity_helper.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

class seventhStep extends StatefulWidget{
  ActivityService activityService = Get.find<ActivityService>();
  bool success = false;

  @override
  State<StatefulWidget> createState() {
    return new seventhStepState();
  }
}


class seventhStepState extends State<seventhStep>{
  TutorialController tutorialController = Get.find<TutorialController>();

  @override
  void initState() {
    super.initState();
    widget.activityService.speakTTS("Now we learned how to navigate your protocol with voice! Here is a small summary. Next up is taking a note!");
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
                      color: Theme.of(context!).colorScheme.background,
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
                                child: Text("Now we learned how to navigate your protocol with voice! Next up is taking a note!",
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
                          height: 20,
                        ),
                        Container(
                          padding: EdgeInsets.all(10),
                          child: Column(
                            children: [
                              RichText(
                                  textAlign: TextAlign.left,
                                  text: TextSpan(children: [
                                    TextSpan(
                                        text: '● Wake me up by saying "',
                                        style: TextStyle(
                                            color: Theme.of(context).colorScheme.secondary,
                                            fontSize: 16)),
                                    TextSpan(
                                        text: "Ascenscia",
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Theme.of(context).colorScheme.secondary,
                                            fontSize: 16)),
                                    TextSpan(
                                        text: '" and then say your command after the beep',
                                        style: TextStyle(
                                            color: Theme.of(context).colorScheme.secondary,
                                            fontSize: 16)),
                                  ])),
                              SizedBox(
                                height: 10,
                              ),
                              RichText(
                                  textAlign: TextAlign.left,
                                  text: TextSpan(children: [
                                    TextSpan(
                                        text: '● Start your protocol by saying "',
                                        style: TextStyle(
                                            color: Theme.of(context).colorScheme.secondary,
                                            fontSize: 16)),
                                    TextSpan(
                                        text: "Start protocol",
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Theme.of(context).colorScheme.secondary,
                                            fontSize: 16)),
                                    TextSpan(
                                        text: '"',
                                        style: TextStyle(
                                            color: Theme.of(context).colorScheme.secondary,
                                            fontSize: 16)),
                                  ])),
                              SizedBox(
                                height: 10,
                              ),
                              RichText(
                                  textAlign: TextAlign.left,
                                  text: TextSpan(children: [
                                    TextSpan(
                                        text: '● Navigate your protocol by saying"',
                                        style: TextStyle(
                                            color: Theme.of(context).colorScheme.secondary,
                                            fontSize: 16)),
                                    TextSpan(
                                        text: "Next",
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Theme.of(context).colorScheme.secondary,
                                            fontSize: 16)),
                                    TextSpan(
                                        text: ", \"Previous\"",
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Theme.of(context).colorScheme.secondary,
                                            fontSize: 16)),
                                    TextSpan(
                                        text: ", \"Repeat\" ",
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Theme.of(context).colorScheme.secondary,
                                            fontSize: 16)),
                                    TextSpan(
                                        text: "or \"Jump to ..\". ",
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Theme.of(context).colorScheme.secondary,
                                            fontSize: 16)),
                                  ])),
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 20,
                        ),

                        ElevatedButton
                          (onPressed: tutorialController.onSkipPress, style: ElevatedButton.styleFrom(backgroundColor: UiConstants.primaryColor),
                          child: Text("Let's make a note!"),),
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