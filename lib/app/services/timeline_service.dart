import 'package:elementa/app/data/models/timeline_event_model.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/state_manager.dart';

//@TODO: Todo timer set for x minutes, find sample

class TimelineService extends GetxService {

  List<TimelineEventModel> events = [];
  void protocolStarted(){

  }
  //@TODO: Add origin and dest for stepcomplete
  void stepComplete(int stepNr){
    events.add(new TimelineEventModel(timeStamp:
        DateTime.now().toString().substring(0,16),
            eventString: "Step completed. $stepNr",
            eventType: 2,
            eventIcon: Icons.check,
            eventColor: Colors.green,
            id: 1));
  }
  void noteComplete(int stepNr){
    String str  = stepNr == -1 ? "Note taken." : "Step-note taken at $stepNr";
    events.add(new TimelineEventModel(timeStamp:
          DateTime.now().toString().substring(0,16),
              eventString: str,
              eventType: 1,
              eventIcon: Icons.rate_review,
              eventColor: UiConstants.primaryColor,
              id: 1));
  }
  void jumpComplete(int origin, int dest){

  }
   // When user wants to share his timeline, make a nice little text
  String timelineText() {
    var timelineText = [];
    events.forEach((element) {
      var text = element.eventString + " @ " + element.timeStamp;
      timelineText.add(text);
    });
    return timelineText.toString();
  }
}