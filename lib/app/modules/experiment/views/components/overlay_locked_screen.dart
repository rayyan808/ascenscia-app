import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/modules/experiment/state/experiment_state.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:slide_to_act/slide_to_act.dart';
import 'package:wakelock/wakelock.dart';

class LockedScreenOverlay extends StatefulWidget {
  final ExperimentController experimentController;

  const LockedScreenOverlay({required this.experimentController});

  @override
  State<StatefulWidget> createState() {
    return _LockedScreenOverlayWithState();
  }
}

class _LockedScreenOverlayWithState extends State<LockedScreenOverlay> {
  late ExperimentController experimentController;
  late RestorableExperimentState experimentState;

  @override
  void initState() {
    experimentController = widget.experimentController;
    experimentState = widget.experimentController.experimentState;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Builder(
        builder: (context) => Scaffold(
              backgroundColor: Colors.black,
              body: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Center(
                  child: SingleChildScrollView(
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
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  experimentState.value.timerTime != 0
                                      ? _timer(
                                          experimentController,
                                          "Timer 1",
                                          experimentState.value.timerString,
                                          1,
                                          experimentState
                                              .value.timerOneExpanded)
                                      : Container(),
                                  experimentState.value.timerTimeTwo != 0
                                      ? _timer(
                                          experimentController,
                                          "Timer 2",
                                          experimentState.value.timerStringTwo,
                                          2,
                                          experimentState
                                              .value.timerTwoExpanded)
                                      : Container(),
                                  experimentState.value.timerTimeThree != 0
                                      ? _timer(
                                          experimentController,
                                          "Timer 3",
                                          experimentState
                                              .value.timerStringThree,
                                          3,
                                          experimentState
                                              .value.timerThreeExpanded)
                                      : Container(),
                                ],
                              ),
                              SizedBox(
                                height: 20,
                              ),
                              experimentState.value.selectedStep != -1
                                  ? Text(
                                      'Current step: ${experimentState.value.protocolModel.descriptions[experimentState.value.selectedStep].textContent}',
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
                                  experimentState.value.screenLocked = false;
                                  Wakelock.disable();
                                  Navigator.pop(context);
                                  ;
                                },
                                elevation: 0,
                                textStyle: Theme.of(context)
                                    .textTheme
                                    .headline2!
                                    .copyWith(color: Colors.grey, fontSize: 16),
                                text: "slide to unlock",
                                innerColor:
                                    Theme.of(context).colorScheme.primary,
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
                ),
              ),
            ));
  }

  _timer(ExperimentController experimentController, String timerTitle,
      String timerTimeString, int index, bool _isExpanded) {
    return Builder(
        builder: (controller) => Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onLongPress: () {
                    if (!experimentState.value.speechActive &&
                        !experimentState.value.spinnerState) {
                      experimentController.setTimerExpansion(index);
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
                                    experimentController.cancelTimer(index),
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
