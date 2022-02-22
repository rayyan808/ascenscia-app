import 'package:elementa/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:elementa/app/modules/experiment/views/components/overlay_locked_screen.dart';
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

  @override
  Widget build(BuildContext context) {
    return Column(
        children: [
          controller.stopButton ? Text('Making note..', style: TextStyle(fontStyle: FontStyle.italic,
              color: Colors.black.withOpacity(0.5))) :
          controller.spinnerStop ? Text('Assistant on..', style: TextStyle(fontStyle: FontStyle.italic,
              color: Colors.black.withOpacity(0.5))) :
          Text('Wake me up', style: TextStyle(fontStyle: FontStyle.italic,
              color: Colors.black.withOpacity(0.5))),
          SizedBox(
            height: 10
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children :[
              controller.spinnerStop ?
              Container(
              height: 56,
              width: 56,
              child: Lottie.asset('assets/lottie/mic_pulse.json'),
              )
                  : FloatingActionButton(
              elevation: 5,
              onPressed: () {

                Get.dialog(LockedScreenOverlay());
              //controller.onMicTap();
              },
              tooltip: 'mic',
              backgroundColor: Colors.white,
              child: Icon(
              Icons.mic, color: UiConstants.secondaryColor, size: 30,),
              ),
              SizedBox(
                width: 10,
              ),
              controller.stopButton ?
              FloatingActionButton(
              elevation: 5,
              onPressed: () {
              controller.onStopButtonTap();
              },
              tooltip: 'mic',
              backgroundColor: Colors.white,
              child: Icon(
              Icons.stop, color: UiConstants.secondaryColor, size: 30,),
              ) :
              Container()
              ]
              ),
        ]
    );
  }


}