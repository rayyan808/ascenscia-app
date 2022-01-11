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
    return _micWorking ?
        Container(
          height: 100,
          width: 100,
          child: Lottie.asset('assets/lottie/mic_pulse.json'),
        )
        : FloatingActionButton(
      elevation: 5,
      onPressed: () {
        if (_micWorking) return;
        setState(() {
          _micWorking = true;
        });
        controller.spinnerStop = false;
        print('the spinnerstop bool is ${controller.spinnerStop}');
        controller.onMicTap();
        if(controller.spinnerStop == true) {
          setState(() {
            _micWorking = false;
          });
        }
      },
      tooltip: 'mic',
      backgroundColor: Colors.white,
      child: Icon(Icons.mic, color: UiConstants.secondaryColor, size: 30,),
    );
  }


}