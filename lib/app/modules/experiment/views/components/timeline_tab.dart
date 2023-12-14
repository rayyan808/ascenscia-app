
import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/models/note_model.dart';
import 'package:ascenscia/app/data/models/timeline_event_model.dart';
import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/modules/experiment/views/components/note_card.dart';
import 'package:ascenscia/app/modules/experiment/views/components/sending_notes.dart';
import 'package:ascenscia/app/modules/experiment/views/components/timeline_card.dart';
import 'package:ascenscia/app/modules/experiment/views/components/transcribing_notes.dart';
import 'package:ascenscia/app/services/notes_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/app/widgets/advanced_transition.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TimelineTab extends StatelessWidget {
  ExperimentController experimentController = Get.find<ExperimentController>();
  BuildContext? context = Get.context;
  final List<TimelineEventModel> events;
  final LoadingState transcriptionState;
  TimelineTab({required this.events, required this.transcriptionState});
  @override
  Widget build(BuildContext context) {
      return Column(
        children: [
          Expanded(
            child: Container(
              padding: EdgeInsets.all(20),
              child: buildChild(),
            ),
          ),
          SizedBox(height: 10),
          SizedBox(
            height: 20,
          )
        ],
      );
  }

  Widget buildChild() {
    if (events.length > 0)
      return Column(
        children: [
          Expanded(
              child: Container(
                padding: EdgeInsets.all(5),
                child: ListView.builder(
                    itemCount: events.length,
                    itemBuilder: (context, index) {
                      return AdvancedTransition(
                          child: TimelineCard(
                            firstOrLast: index == events.length ? -1 : index,
                            event: events[index],
                          ));
                    }),
              ))
        ],
      );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      // mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          height: 100,
        ),
        Container(
            padding: EdgeInsets.all(5),
            child: Icon(
              Icons.timeline,
              color: Theme.of(context!).indicatorColor,
              size: 40,
            )),
        SizedBox(
          height: 20,
        ),
        Text(
          "No timeline events yet.",
          style: TextStyle(color: Theme.of(context!).indicatorColor),
        )
      ],
    );
  }
}
