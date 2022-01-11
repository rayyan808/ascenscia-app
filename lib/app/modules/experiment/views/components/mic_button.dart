import 'package:elementa/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

class MicButton extends StatefulWidget {


  @override
State<StatefulWidget> createState() {
  return _MicButtonWithState();

  }
}

class _MicButtonWithState extends State<MicButton> {
  ExperimentController controller = Get.find();
  bool _micWorking = false;

  @override
  Widget build(BuildContext context) {
    return Column(
        children: [
          controller.spinnerStop ? Text('Listening..', style: TextStyle(fontStyle: FontStyle.italic,
              color: Colors.black.withOpacity(0.5))) :
          Text('Wake me up', style: TextStyle(fontStyle: FontStyle.italic,
              color: Colors.black.withOpacity(0.5))),
          SizedBox(
            height: 10
          ),
          controller.spinnerStop ?
          Container(
            height: 70,
            width: 70,
            child: Lottie.asset('assets/lottie/mic_pulse.json'),
          )
              : FloatingActionButton(
            elevation: 5,
            onPressed: () {
              controller.onMicTap();
            },
            tooltip: 'mic',
            backgroundColor: Colors.white,
            child: Icon(
              Icons.mic, color: UiConstants.secondaryColor, size: 30,),
          )
        ]
    );
  }


}