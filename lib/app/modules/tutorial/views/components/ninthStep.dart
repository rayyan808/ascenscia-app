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

class ninthStep extends StatefulWidget{
  ActivityService activityService = Get.find<ActivityService>();

  @override
  State<StatefulWidget> createState() {
    return new ninthStepState();
  }
}


class ninthStepState extends State<ninthStep>{
  TutorialController tutorialController = Get.find<TutorialController>();

  @override
  void initState() {
    super.initState();
    widget.activityService.speakTTS("The take a note command is a bit different than the navigation commands. After you give the take a note command, I will respond with a confirmation and a beep. After the beep you can start your note. Try it out!");
    widget.activityService.setIntentFilter('makeANote');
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
                                child: Text("Wake me up, say 'take a note', then start talking after me asking what your note is.",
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
                          height: 40,
                        ),
                        SizedBox(
                          height: 10,
                        ), //params
                        tutorialController.showNoteStopButton ? FloatingActionButton(
                          backgroundColor: Theme.of(context!).colorScheme.surface,
                          elevation: 5,
                          child: Icon(Icons.stop, color: Theme.of(context).colorScheme.secondary, size: 30,),
                          onPressed: () { tutorialController.onStopTap();
                          }, //params
                        ) : tutorialController.ninthStepShowMicButton ? FloatingActionButton(
                            backgroundColor: Theme.of(context!).colorScheme.surface,
                            elevation: 5,
                            child: !tutorialController.spinnerStateNote ? Icon(
                              Icons.mic, color: Theme.of(context).iconTheme.color, size: 30,) : Lottie.asset('assets/lottie/mic_.json'),
                            onPressed: () { !tutorialController.spinnerStateNote ? tutorialController.onMicTapNote() : debugPrint('already activated');
                            }): Container(),
                        tutorialController.ninthStepSuccess ? Lottie.asset('assets/lottie/qrsuccess2.json', repeat: false, width: 80)  :
                        Lottie.asset('assets/lottie/mic_pulse_purple.json', repeat: true, width: 80),
                        SizedBox(
                          height: 10,
                        ),
                        tutorialController.audioPathReady ? ElevatedButton
                          (style: ElevatedButton.styleFrom(backgroundColor: UiConstants.primaryColor),
                            onPressed: () => tutorialController.onSkipPress(),
                          child: Text("Go to my note!"),) : Container(),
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