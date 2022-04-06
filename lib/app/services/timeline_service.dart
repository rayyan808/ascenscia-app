import 'package:elementa/app/data/models/timeline_event_model.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/state_manager.dart';


class TimelineService extends GetxService {

  List<TimelineEventModel> events = [];
  
  void updateTimeline(Map<String, String> backendEvents){
    print(backendEvents);
    backendEvents.forEach((key, value) { 
      print("$key with $value");
    });
  }
  void protocolStarted(){
      //@TODO: Implement Stub
       events.add(new TimelineEventModel(timeStamp:
        DateTime.now().toString().substring(0,16),
            eventString: "Protocol started.",
            eventType: 2,
            eventIcon: Icons.check,
            eventColor: Colors.green,
            id: 1));
  }

  void noteComplete(int stepNr){
    String str  = stepNr != -1 ? "Note taken." : "Step-note taken at $stepNr";
    events.add(new TimelineEventModel(timeStamp:
          DateTime.now().toString().substring(0,16),
              eventString: str,
              eventType: 2,
              eventIcon: Icons.rate_review,
              eventColor: UiConstants.primaryColor,
              id: 1));
  }
  void stepComplete(int origin, int dest){
       events.add(new TimelineEventModel(timeStamp:
          DateTime.now().toString().substring(0,16),
              eventString: "You traversed from $origin to $dest",
              eventType: 1,
              eventIcon: Icons.rate_review,
              eventColor: UiConstants.primaryColor,
              id: 1));
  }

  void sampleSearched(int sampleNr){
    events.add(new TimelineEventModel(timeStamp:
    DateTime.now().toString().substring(0,16),
        eventString: "Asked location for sample $sampleNr.",
        eventType: 2,
        eventIcon: Icons.search,
        eventColor: UiConstants.primaryColor,
        id: 1));
  }

  void photoTaken(){
    events.add(new TimelineEventModel(
        timeStamp: DateTime.now().toString().substring(0,16),
        eventString: "Photo note added",
        eventType: 2,
        eventIcon: Icons.photo,
        eventColor: Colors.yellow,
        id: 1));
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