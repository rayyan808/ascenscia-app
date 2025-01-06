import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/models/timer_model.dart';
import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/modules/experiment/controllers/timer_controller.dart';
import 'package:ascenscia/app/modules/experiment/state/experiment_state.dart';
import 'package:ascenscia/app/modules/experiment/views/components/protocol_card_timer.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:slide_to_act/slide_to_act.dart';
import 'package:wakelock/wakelock.dart';

class LockedScreenOverlay extends StatefulWidget {
  final ExperimentController experimentController;
  final TimerController timerController;
  const LockedScreenOverlay(
      {required this.timerController, required this.experimentController});

  @override
  State<StatefulWidget> createState() {
    return _LockedScreenOverlayWithState();
  }
}

class _LockedScreenOverlayWithState extends State<LockedScreenOverlay> {
  late ExperimentController experimentController;
  late TimerController timerController;
  late RestorableExperimentState experimentState;

  @override
  void initState() {
    experimentController = widget.experimentController;
    experimentState = widget.experimentController.experimentState;
    timerController = widget.timerController;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: timerController),
        ChangeNotifierProvider.value(value: experimentController),
      ],
      child: Consumer2<TimerController, ExperimentController>(
          builder: (context, timerController, experimentController, _) {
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
                                  Container(
                                      width: 80,
                                      padding: EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                          color: Colors.grey[850],
                                          borderRadius:
                                              BorderRadius.circular(8)),
                                      child: Center(
                                        child: Text(
                                          "Timers",
                                          style: Theme.of(context)
                                              .textTheme
                                              .displayLarge!
                                              .copyWith(
                                                  color: Colors.white,
                                                  fontSize: 10),
                                        ),
                                      )),
                                  SizedBox(
                                    height: 10,
                                  ),
                                  Wrap(
                                    alignment: WrapAlignment.start,
                                    runSpacing: 8.0,
                                    children: timerController
                                        .timerState.value.timers
                                        .where((timer) => timer.timeLeft > 0)
                                        .map(
                                          (timer) => ConstrainedBox(
                                            constraints: BoxConstraints(
                                              minWidth: 60,
                                              maxWidth: 140,
                                            ),
                                            child: IntrinsicWidth(
                                                child: _timer(timer)),
                                          ),
                                        )
                                        .toList(),
                                  ),
                                  SizedBox(
                                    height: 20,
                                  ),
                                  Container(
                                      width: 80,
                                      padding: EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                          color: Colors.grey[850],
                                          borderRadius:
                                              BorderRadius.circular(8)),
                                      child: Center(
                                        child: Text(
                                          "Current step",
                                          style: Theme.of(context)
                                              .textTheme
                                              .displayLarge!
                                              .copyWith(
                                                  color: Colors.white,
                                                  fontSize: 10),
                                        ),
                                      )),
                                  SizedBox(
                                    height: 10,
                                  ),
                                  experimentState.value.selectedStep != -1
                                      ? Container(
                                          constraints: BoxConstraints(
                                            maxHeight:
                                                400, // Maximum height before scrolling starts
                                          ),
                                          child: SingleChildScrollView(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  '${experimentState.value.protocolModel.descriptions[experimentState.value.selectedStep].textContent}',
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .displayLarge!
                                                      .copyWith(
                                                          color: Colors.grey,
                                                          fontSize: 20),
                                                ),
                                                SizedBox(
                                                  height: 20,
                                                ),
                                                (experimentState
                                                                .value
                                                                .protocolModel
                                                                .descriptions[
                                                                    experimentState
                                                                        .value
                                                                        .selectedStep]
                                                                .timerData !=
                                                            null &&
                                                        experimentState
                                                                .value
                                                                .protocolModel
                                                                .descriptions[
                                                                    experimentState
                                                                        .value
                                                                        .selectedStep]
                                                                .timerData!
                                                                .timeLeft >
                                                            0)
                                                    ? _timer(
                                                        experimentState
                                                            .value
                                                            .protocolModel
                                                            .descriptions[
                                                                experimentState
                                                                    .value
                                                                    .selectedStep]
                                                            .timerData!,
                                                        stepTimerName:
                                                            "Step timer \n")
                                                    : Container()
                                              ],
                                            ),
                                          ),
                                        )
                                      : Container(),
                                  SizedBox(
                                    height: 20,
                                  ),
                                  Row(
                                    children: [
                                      Container(
                                          padding: EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                              color: Colors.grey[850],
                                              borderRadius:
                                                  BorderRadius.circular(8)),
                                          child: Center(
                                            child: Text(
                                              "Assistant status",
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .displayLarge!
                                                  .copyWith(
                                                      color: Colors.white,
                                                      fontSize: 10),
                                            ),
                                          )),
                                      SizedBox(
                                        width: 5,
                                      ),
                                      Expanded(
                                          child: Text(
                                        experimentState.value.loadingState ==
                                                LoadingState.noInternet
                                            ? "Error: no internet"
                                            : experimentState
                                                    .value.connectingToBTAttempt
                                                ? "Connecting to headset"
                                                : experimentState
                                                        .value.spinnerState
                                                    ? experimentState
                                                            .value.speechActive
                                                        ? "Speaking"
                                                        : experimentState.value
                                                                .stopButton
                                                            ? "Recording note"
                                                            : "Listening"
                                                    : "Ready for command",
                                        style: Theme.of(context)
                                            .textTheme
                                            .displayLarge!
                                            .copyWith(
                                                color: Color.fromARGB(
                                                    255, 226, 226, 226),
                                                fontSize: 14),
                                      )),
                                    ],
                                  ),
                                  SizedBox(
                                    height: 40,
                                  ),
                                  SlideAction(
                                    onSubmit: () async {
                                      experimentState.value.screenLocked =
                                          false;
                                      Wakelock.disable();
                                      Navigator.pop(context);
                                    },
                                    elevation: 0,
                                    textStyle: Theme.of(context)
                                        .textTheme
                                        .headline2!
                                        .copyWith(
                                            color: Colors.grey, fontSize: 16),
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
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ));
      }),
    );
  }

  _timer(TimerModel timerModel, {String? stepTimerName}) {
    bool isNotNumeric(String name) {
      return int.tryParse(name) == null;
    }

    return Builder(
      builder: (controller) => Row(
        children: [
          GestureDetector(
            onLongPress: () {
              if (!experimentState.value.speechActive &&
                  !experimentState.value.spinnerState) {
                timerController.setTimerExpansion(timerModel);
              }
            },
            child: AnimatedContainer(
              duration: Duration(milliseconds: 200),
              padding: EdgeInsets.fromLTRB(10, 5, 10, 5),
              margin: EdgeInsets.fromLTRB(0, 0, 5, 0),
              decoration: BoxDecoration(
                  color: timerModel.expanded
                      ? UiConstants.redAccent
                      : Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(10)),
              child: Row(
                children: [
                  timerModel.expanded
                      ? GestureDetector(
                          onTap: () => {
                                timerController.cancelTimer(timerModel),
                              },
                          child: Icon(
                            Icons.cancel,
                            color: Colors.white,
                          ))
                      : Container(),
                  timerModel.expanded
                      ? SizedBox(
                          width: 5,
                        )
                      : Container(),
                  Column(
                    children: [
                      Container(
                          constraints: BoxConstraints(
                              maxWidth: 60), // Set the maximum width
                          child: Text(
                            stepTimerName != null
                                ? "$stepTimerName"
                                : isNotNumeric(timerModel.name)
                                    ? "${timerModel.name}\n"
                                    : "Timer ${timerModel.name} \n",
                            overflow: TextOverflow.ellipsis,
                            maxLines: 2,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall!
                                .copyWith(color: Colors.white),
                          )),
                      Container(
                        child: Text(timerModel.formatTime(),
                            style: GoogleFonts.openSans(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w600)),
                      )
                    ],
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
