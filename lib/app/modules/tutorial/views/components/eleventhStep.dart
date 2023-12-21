import 'package:bubble/bubble.dart';
import 'package:ascenscia/app/modules/tutorial/controllers/tutorial_controller.dart';
import 'package:ascenscia/app/services/activity_service.dart';
import 'package:ascenscia/app/services/service_helpers.dart/activity_helper.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

class eleventhStep extends StatefulWidget{
  ActivityService activityService = Get.find<ActivityService>();
  bool success = false;

  @override
  State<StatefulWidget> createState() {
    return new eleventhStepState();
  }
}


class eleventhStepState extends State<eleventhStep>{
  TutorialController tutorialController = Get.find<TutorialController>();

  @override
  void initState() {
    super.initState();
    widget.activityService.speakTTS("Now you know the basics of Ascenscia, but there are a lot of other commands you can do! If you need to see them you can always press the help icon during your experiment.");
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
                                child: RichText(
                                    textAlign: TextAlign.center,
                                    text: TextSpan(children: [
                                        TextSpan(
                                        text: 'To get the list of all the commands, tap the ',
                                        style: TextStyle(
                                            color: Theme.of(context).colorScheme.secondary,
                                            fontWeight: FontWeight.w500,
                                            fontSize: 16)),
                                      WidgetSpan(
                                        child: Icon(Icons.help_outline, color: Theme.of(context).colorScheme.primary, size: 14),
                                      ),
                                      TextSpan(
                                          text: ' icon in your experiment view',
                                          style: TextStyle(
                                              color: Theme.of(context).colorScheme.secondary,
                                              fontWeight: FontWeight.w500,
                                              fontSize: 16)),
                            ])))),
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
                                        text: '● Make a note by saying "',
                                        style: TextStyle(
                                            color: Theme.of(context).colorScheme.secondary,
                                            fontSize: 16)),
                                    TextSpan(
                                        text: "Take a note",
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Theme.of(context).colorScheme.secondary,
                                            fontSize: 16)),
                                    TextSpan(
                                        text: '" and then say your note after the confirmation and the beep',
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
                                        text: '● Press the stop button to manually stop the note',
                                        style: TextStyle(
                                            color: Theme.of(context).colorScheme.secondary,
                                            fontSize: 16)),
                                    TextSpan(
                                        text: " or stop speaking and wait for me to stop the note.",
                                        style: TextStyle(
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
                          (
                            style: ElevatedButton.styleFrom(backgroundColor: UiConstants.primaryColor),
                            onPressed: tutorialController.onDonePress,
                          child: Text("Finish tutorial!"),),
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