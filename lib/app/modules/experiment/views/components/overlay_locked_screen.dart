import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/modules/experiment/states/controller_state.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:slide_to_act/slide_to_act.dart';
import 'package:wakelock/wakelock.dart';

class LockedScreenOverlay extends StatefulWidget {
  const LockedScreenOverlay();
  @override
  State<StatefulWidget> createState() {
    return _LockedScreenOverlayWithState();
  }
}

class _LockedScreenOverlayWithState extends State<LockedScreenOverlay> {
  late ExperimentControllerState controllerState;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ExperimentController>(
        builder: (controller) => Scaffold(
              backgroundColor: Colors.black,
              body: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: Colors.black),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            height: 20,
                          ),
                          controller.state.timerTime != 0
                              ? Container(
                                  alignment: Alignment.center,
                                  padding: EdgeInsets.fromLTRB(10, 5, 10, 5),
                                  decoration: BoxDecoration(
                                      color: controller.state.timerTime == 0
                                          ? Theme.of(context).disabledColor
                                          : Theme.of(context)
                                              .colorScheme
                                              .primary,
                                      borderRadius: BorderRadius.circular(10)),
                                  width: 110,
                                  height: 40,
                                  child: Row(
                                    children: [
                                      Container(
                                        child: Icon(
                                          Icons.timer,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .background,
                                        ),
                                      ),
                                      SizedBox(
                                        width: 5,
                                      ),
                                      Text("${controller.state.timerString}",
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelLarge!
                                              .copyWith(
                                                  color: Colors.white,
                                                  fontSize: 20,
                                                  fontWeight: FontWeight.w600)),
                                    ],
                                  ),
                                )
                              : Container(),
                          Container(),
                          SizedBox(
                            height: 20,
                          ),
                          controllerState.selectedStep != -1
                              ? Text(
                                  'Current step: ${controller.state.protocolModel.descriptions[controllerState.selectedStep]}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .displayLarge!
                                      .copyWith(
                                          color: Colors.grey, fontSize: 22),
                                )
                              : Container(),
                          SizedBox(
                            height: 20,
                          ),
                          SlideAction(
                            onSubmit: () async {
                              Wakelock.disable();
                              Get.back();
                            },
                            elevation: 0,
                            textStyle: Theme.of(context)
                                .textTheme
                                .headline2!
                                .copyWith(color: Colors.grey, fontSize: 16),
                            text: "slide to unlock",
                            innerColor: Theme.of(context).colorScheme.primary,
                            outerColor: UiConstants.surfaceDarkColor,
                            sliderButtonIconSize: 10,
                            sliderRotate: false,
                            height: 50,
                          ),
                          SizedBox(
                            height: 20,
                          ),
                          Text(
                            "Tip: lower your screen brightness to save more battery",
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(
                                    color: Colors.grey,
                                    fontSize: 12,
                                    fontStyle: FontStyle.italic),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ));
  }

  _timer(
      String timerTitle, String timerTimeString, int index, bool _isExpanded) {
    return GetBuilder<ExperimentController>(
        builder: (controller) => Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onLongPress: () {
                    if (!controller.state.speechActive &&
                        !controller.state.spinnerState) {
                      controller.setTimerExpansion(index);
                    }
                  },
                  child: AnimatedContainer(
                    duration: Duration(milliseconds: 200),
                    padding: EdgeInsets.fromLTRB(10, 5, 10, 5),
                    margin: EdgeInsets.fromLTRB(0, 0, 5, 0),
                    decoration: BoxDecoration(
                        color: _isExpanded
                            ? UiConstants.redAccent
                            : Theme.of(context).colorScheme.primary,
                        borderRadius: BorderRadius.circular(10)),
                    child: Row(children: [
                      _isExpanded
                          ? GestureDetector(
                              onTap: () => {
                                    controller.cancelTimer(index),
                                  },
                              child: Icon(
                                Icons.cancel,
                                color: Colors.white,
                              ))
                          : Container(),
                      _isExpanded
                          ? SizedBox(
                              width: 5,
                            )
                          : Container(),
                      Column(children: [
                        Container(
                            child: Text(
                          timerTitle,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium!
                              .copyWith(color: Colors.white),
                        )),
                        Container(
                          child: Text(timerTimeString,
                              style: GoogleFonts.openSans(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600)),
                        )
                      ]),
                    ]),
                  ),
                )
              ],
            ));
  }
}
