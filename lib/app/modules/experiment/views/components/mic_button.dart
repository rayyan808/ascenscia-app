import 'package:elementa/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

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
    return FloatingActionButton(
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
      backgroundColor: UiConstants.primaryColor,
      child: _micWorking ? CircularProgressIndicator(color: Colors.white) : Icon(Icons.mic),
    );
  }


}