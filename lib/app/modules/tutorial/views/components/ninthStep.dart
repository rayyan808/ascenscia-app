import 'package:ascenscia/app/modules/tutorial/controllers/tutorial_controller.dart';
import 'package:ascenscia/app/services/activity_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:bubble/bubble.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

class ninthStep extends StatefulWidget{
  final ActivityService activityService = Get.find<ActivityService>();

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
                      color: Theme.of(context).colorScheme.background,
                      borderRadius: BorderRadius.circular(10)),
                  child:  Column(
                      children: [
                        Row(
                          children: [
                            Expanded(child:
                            Bubble(
                              color: Theme.of(context).colorScheme.surface,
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
                        ),

                        // MIC BUTTON
                        !tutorialController.showNoteStopButton ? FloatingActionButton(
                            backgroundColor: Theme.of(context).colorScheme.surface,
                            elevation: 5,
                            child: Icon( Icons.mic, color: Theme.of(context).iconTheme.color, size: 30,),
                            onPressed: () { !tutorialController.spinnerStateNote ? tutorialController.onMicTapNote() : debugPrint('already activated');
                            }): Container(),

                        // WAVE
                        tutorialController.spinnerStateNote ? Column(children:[
                          Center(child: Text(
                            tutorialController.showNoteStopButton ? "Recording your note.." :
                            "Listening for commands..", 
                          style: Theme.of(context).textTheme.displaySmall!.copyWith(fontSize: 12))),
                          Row(mainAxisAlignment: MainAxisAlignment.center,
                                  children: [ GestureDetector(
                                    onLongPress: () => {
                                      // LOGIC FOR CANCELING HERE
                                      if(tutorialController.showNoteStopButton){
                                        tutorialController.onStopTap()
                                      }
                                    },
                                    child: SizedBox(height: 100, child: Lottie.asset('assets/lottie/sound_wave_2.json', fit: BoxFit.fitWidth, frameRate: FrameRate.max)))]),
                          Center(child: Text("Tap and hold the wave to cancel", style: Theme.of(context).textTheme.displaySmall!.copyWith(fontSize: 10))),
                          ]) : Container(),

                        // SUCCESS
                        tutorialController.ninthStepSuccess ? Lottie.asset('assets/lottie/qrsuccess2.json', repeat: false, width: 80)  :
                          Lottie.asset('assets/lottie/mic_pulse_purple.json', repeat: true, width: 80),
                          SizedBox(
                            height: 10,
                          ),
                          tutorialController.audioPathReady ? ElevatedButton
                            (style: ElevatedButton.styleFrom(backgroundColor: UiConstants.primaryColor),
                              onPressed: () => tutorialController.onSkipPress(),
                            child: Text("Go to my note!"),) : Container(),
                        ]))
          ));
  }
}