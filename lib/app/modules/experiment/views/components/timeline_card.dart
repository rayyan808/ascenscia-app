import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/models/note_model.dart';
import 'package:ascenscia/app/data/models/timeline_event_model.dart';
import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/app/utilities/hex_color.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:timeline_tile/timeline_tile.dart';
import 'package:get/get.dart';

class TimelineCard extends StatefulWidget {
  late final TimelineEventModel event;
  late final int firstOrLast;
  TimelineCard({required this.event, required this.firstOrLast});

  @override
  State<StatefulWidget> createState() {
    return _TimelineCardWithState();
  }
}

class _TimelineCardWithState extends State<TimelineCard> {
  bool _trancribingLoadingState = false;
  ExperimentController controller = Get.find<ExperimentController>();

  @override
  Widget build(BuildContext context) {
    return TimelineTile(
      isLast: widget.firstOrLast == -1 ? true : false,
      isFirst: widget.firstOrLast == 0 ? true : false,
      alignment: TimelineAlign.manual,
      lineXY: 0.25,
      afterLineStyle: LineStyle(color: Theme.of(context).disabledColor),
      beforeLineStyle: LineStyle(color: Theme.of(context).disabledColor),
      indicatorStyle: IndicatorStyle(
          width: 32,
          iconStyle:
              IconStyle(iconData: widget.event.eventIcon, color: Colors.white),
          padding: EdgeInsets.fromLTRB(10, 0, 10, 0),
          color: widget.event.eventColor),
      startChild: SizedBox(
        width: 10,
        child: Text(
          "${widget.event.timeStamp.toIso8601String().replaceAll("T", " ")}",
          style: TextStyle(
              color: Theme.of(context).colorScheme.secondary,
              fontSize: 12,
              fontWeight: FontWeight.bold),
        ),
      ),
      endChild: InkWell(
        child: Hero(
            tag: "event-card-${widget.event.timeStamp}",
            child: Padding(
              padding: const EdgeInsets.only(
                  bottom: 20.0, left: 2, right: 2, top: 2),
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.all(30),
                decoration: BoxDecoration(
                    // boxShadow: [
                    //   BoxShadow(
                    //       color: HexColor("#efefef"),
                    //       spreadRadius: 1,
                    //       blurRadius: 1)
                    // ],
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(10)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "${widget.event.eventString}",
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.secondary,
                          fontSize: 12,
                          fontWeight: FontWeight.bold),
                    ),
                    //_getBody(context),
                  ],
                ),
              ),
            )),
      ),
    );
  }

  // Widget _getBody(BuildContext context) {
  //   ExperimentController controller = Get.find<ExperimentController>();
  //   if (widget.note.transcriptState == NoteModelTranscriptState.waiting) {
  //     return SizedBox(
  //         width: double.infinity,
  //         child: ElevatedButton(
  //           style: ElevatedButton.styleFrom(
  //             primary: Theme.of(context).colorScheme.primary,
  //           ),
  //           onPressed: () {
  //             setState(() {
  //               _trancribingLoadingState = true;
  //             });
  //             controller.getNoteTranscript(widget.note);
  //           },
  //           child: Text(
  //             "get transcription".toUpperCase(),
  //             style: Theme
  //                 .of(context)
  //                 .textTheme
  //                 .button,
  //           ),
  //         ));
  //   } else if(widget.note.transcriptState == NoteModelTranscriptState.done){
  //     return IntrinsicHeight(
  //       child: Stack(
  //         children: [
  //           Text(
  //             widget.note.description,
  //             style:
  //             Theme
  //                 .of(context)
  //                 .textTheme
  //                 .displayLarge!
  //                 .copyWith(fontSize: 16),
  //           ),
  //           _getOverLay()
  //         ],
  //       ),
  //     );
  //   }
  //   else if (_trancribingLoadingState == true) {
  //     return SizedBox(
  //         width: double.infinity,
  //         child: ElevatedButton(
  //             style: ElevatedButton.styleFrom(
  //               primary: Theme.of(context).colorScheme.primary,
  //             ),
  //             onPressed: () {
  //               print(widget.note.transcriptState);
  //             },
  //             child: LinearProgressIndicator(color: Colors.white)
  //         ));
  //   }
  //   return Container();
  // }

}
