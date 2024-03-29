import 'package:ascenscia/app/modules/tutorial/controllers/tutorial_controller.dart';
import 'package:ascenscia/app/services/activity_service.dart';
import 'package:bubble/bubble.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

class thirdStep extends StatefulWidget{
  final ActivityService activityService = Get.find<ActivityService>();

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
    widget.activityService.speakTTS("You are really getting the hang of this! Another way to wake me up is by pressing the mic button. Try it out!");
    widget.activityService.setWakewordCatcher(true);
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
                                child: Text("Press the mic button to activate me",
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
                        !tutorialController.spinnerState ? FloatingActionButton(
                          backgroundColor: Theme.of(context).colorScheme.surface,
                          elevation: 5,
                          child: Icon(
                            Icons.mic, color: Theme.of(context).iconTheme.color, size: 30,),
                          onPressed: () { tutorialController.onMicTap();
                          }, //params
                        ): Column(children:[
                    Center(child: Text(
                      "Listening for commands..", 
                    style: Theme.of(context).textTheme.displaySmall!.copyWith(fontSize: 12))),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                            children: [SizedBox(height: 100, child: Lottie.asset('assets/lottie/sound_wave_2.json', fit: BoxFit.fitWidth, frameRate: FrameRate.max))])]),
                        SizedBox(
                          height: 20,
                        ),
                        tutorialController.thirdStepSuccess ? Lottie.asset('assets/lottie/qrsuccess2.json', repeat: false, width: 60)  :
                        Lottie.asset('assets/lottie/mic_pulse_purple.json', repeat: true, width: 60)
                      
          ]))));
  }
}