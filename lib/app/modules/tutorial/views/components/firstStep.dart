import 'package:elementa/app/modules/tutorial/controllers/tutorial_controller.dart';
import 'package:elementa/app/services/activity_service.dart';
import 'package:elementa/app/services/service_helpers.dart/activity_helper.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

class firstStep extends StatefulWidget{
  ActivityService activityService = Get.find<ActivityService>();
  bool success = false;

@override
State<StatefulWidget> createState() {
  return new firstStepState();
  }
}


class firstStepState extends State<firstStep>{
  @override
  void initState() {
    super.initState();
    print('noice');
    widget.activityService.startVoiceAssisant();

    //widget.activityService.speakTTS("Before every command, just say my name to activate me. It is Elementa. Could you try to activate me?");
    widget.activityService.setWakewordCatcher(true);
  }

@override
Widget build(BuildContext context) {
  return
    Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Container(
            width: MediaQuery.of(context).size.width * 0.7,
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
               borderRadius: BorderRadius.circular(10)),
        child:  Column(
          children: [
              Image.asset(
              "assets/images/robot.png",
              width: 150,
              height: 165,
              fit: BoxFit.cover,
            ),
            SizedBox(
              height: 20,
            ),
            Text("Before every command, just say my name to activate me.",
                textAlign: TextAlign.center
          ,style: TextStyle(
              color: UiConstants.secondaryColor,
              fontWeight: FontWeight.w500,
              fontSize: 16),),
            SizedBox(
              height: 10,
            ),
            Text('It is "Elementa"'
              ,style: TextStyle(
                  color: UiConstants.secondaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 16),),
            SizedBox(
              height: 10,
            ),
            Text("Could you try to activate me?"
              ,style: TextStyle(
                  color: UiConstants.secondaryColor,
                  fontWeight: FontWeight.w500,
                  fontSize: 16),),
            SizedBox(
              height: 20,
            ),
            widget.success ? Lottie.asset('assets/lottie/qrsuccess2.json', repeat: false)  :
            Lottie.asset('assets/lottie/mic_pulse.json', repeat: true)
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
    );
}
}