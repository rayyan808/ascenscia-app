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

class fifthStep extends StatefulWidget{
  ActivityService activityService = Get.find<ActivityService>();
  bool success = false;
  List steps = ['Practice with Ascenscia', 'Learn more commands', 'Make my life in the lab easy!'];

  @override
  State<StatefulWidget> createState() {
    return new fifthStepState();
  }
}


class fifthStepState extends State<fifthStep>{
  TutorialController tutorialController = Get.find<TutorialController>();

  @override
  void initState() {
    super.initState();
    widget.activityService.speakTTS("Let's navigate through the protocol. To do this, the commands are very simple. Say 'next' to to go the next step, and 'previous' to go to the previous step. Let's navigate to the next step!");
    widget.activityService.setIntentFilter("next");
    //widget.activityService.startVoiceAssisant();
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
                                child: Text("Wake me up, and then say 'next'",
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
                          height: 10,
                        ), SizedBox(
                          height: 10,
                        ),
                        // Bubble(
                        //     margin: BubbleEdges.only(top: 10),
                        //     nip: BubbleNip.no,
                        //     alignment: Alignment.center,
                        //     color: Theme.of(context).colorScheme.primary,
                        //     child: Text("Wake me up and say 'start protocol'.",
                        //         textAlign: TextAlign.center, style: TextStyle(
                        //             color: Theme.of(context).colorScheme.background,
                        //             fontWeight: FontWeight.w500,
                        //             fontSize: 16))
                        // ),
                        // SizedBox(
                        //   height: 20,
                        // ),
                        Column(
                          children:[
                            Container(
                              padding: EdgeInsets.all(0),
                              child: Column(
                                  children: [
                                    Container(
                                        child: Container(
                                            width: double.infinity,
                                            padding: EdgeInsets.all(10),
                                            decoration: BoxDecoration(
                                                boxShadow: [
                                                  BoxShadow(
                                                      color: Colors.grey.withOpacity(0.6),
                                                      spreadRadius: 1,
                                                      blurRadius: 5)
                                                ],
                                                color: Theme.of(context).colorScheme.primary,
                                                borderRadius: BorderRadius.only(
                                                    topRight: Radius.circular(10),
                                                    topLeft: Radius.circular(10)
                                                )),
                                            child: Text('Tutorial Experiment', style: GoogleFonts.karla(
                                                color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),)
                                        )),
                                    Container(
                                      height: 250,
                                      padding: EdgeInsets.all(20),
                                      decoration: BoxDecoration(
                                          boxShadow: [
                                            BoxShadow(
                                                color: Colors.grey.withOpacity(0.6),
                                                spreadRadius: 1,
                                                blurRadius: 5)
                                          ],
                                          color: Theme.of(context!).colorScheme.surface,
                                          borderRadius: BorderRadius.only(
                                              bottomLeft: Radius.circular(10),
                                              bottomRight: Radius.circular(10)
                                          )),
                                      // ),
                                      // ],
                                      // )
                                      child:  ListView.builder(
                                          itemCount: widget.steps.length,
                                          itemBuilder: (context, index) {
                                            return TutorialProtocolCard(
                                                isActive: index == tutorialController.fifthStepSelectedStep,
                                                protocolStep: widget.steps[index],
                                                index: index);
                                          }
                                      ),
                                    )


                                  ]),)],
                        ),
                        tutorialController.fifthStepSuccess ? Lottie.asset('assets/lottie/qrsuccess2.json', repeat: false, width: 80)  :
                        Lottie.asset('assets/lottie/mic_pulse_purple.json', repeat: true, width: 80)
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