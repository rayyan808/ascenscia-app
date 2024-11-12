import 'package:ascenscia/app/data/models/timer_model.dart';
import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/modules/experiment/controllers/timer_controller.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class TimerCard extends StatefulWidget {
  final TimerModel timerModel;
  final ExperimentController experimentController;
  final TimerController timmerController;

  const TimerCard(
      {super.key,
      required this.experimentController,
      required this.timerModel,
      required this.timmerController});

  @override
  State<TimerCard> createState() => _TimerCardState();
}

class _TimerCardState extends State<TimerCard> {
  late TimerModel timer;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: widget.experimentController),
        ChangeNotifierProvider.value(value: widget.timmerController),
      ],
      child: Consumer2<ExperimentController, TimerController>(
          builder: (context, experimentController, timerController, child) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GestureDetector(
              onLongPress: () {
                if (!experimentController.experimentState.value.speechActive &&
                    !experimentController.experimentState.value.spinnerState) {
                  timerController.setTimerExpansion(widget.timerModel);
                }
              },
              child: AnimatedContainer(
                duration: Duration(milliseconds: 200),
                padding: EdgeInsets.fromLTRB(10, 5, 10, 5),
                margin: EdgeInsets.fromLTRB(0, 0, 5, 0),
                decoration: BoxDecoration(
                    color: widget.timerModel.expanded
                        ? UiConstants.redAccent
                        : Theme.of(context).colorScheme.primary,
                    borderRadius: BorderRadius.circular(10)),
                child: Row(children: [
                  widget.timerModel.expanded
                      ? GestureDetector(
                          onTap: () => {
                                timerController.cancelTimer(widget.timerModel),
                              },
                          child: Icon(
                            Icons.cancel,
                            color: Colors.white,
                          ))
                      : Container(),
                  widget.timerModel.expanded
                      ? SizedBox(
                          width: 5,
                        )
                      : Container(),
                  Column(children: [
                    Container(
                        child: Text(
                      timer.name,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium!
                          .copyWith(color: Colors.white),
                    )),
                    Container(
                      child: Text(widget.timerModel.formatTime(),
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
        );
      }),
    );
  }
}
