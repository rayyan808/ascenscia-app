import 'package:elementa/app/app_constants.dart';
import 'package:elementa/app/data/models/timeline_event_model.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/state_manager.dart';
import 'package:get_storage/get_storage.dart';

class TimelineService extends GetxService {
  List<TimelineEventModel> events = [];
  void reset(){
    events = [];
  }
  void updateTimeline(Map<dynamic, dynamic> backendEvents) {
    print(backendEvents.entries.length);
    backendEvents.forEach((key, vv) {
     String v = vv.toString();
      print("$key with $v");
     var timeStamp = v.substring(v.indexOf('|')+1); //extract all content after | seperator
     var value = v.substring(0, v.indexOf('|'));
      print(value);
      switch (key) {
        case "makeANote":
          noteComplete(-1, timeStamp);
          break;
        case "next":
          stepCompleteNative(value, timeStamp);
          break;
        case "previous":
          stepCompleteNative(value, timeStamp);
          break;
        case "makeAStepNote":
          noteComplete(int.parse(value), timeStamp);
          break;
        case "setTimer":
          timerSet(value, timeStamp);
          break;
        case "jump":
          jumpComplete(value, timeStamp);
          break;
        case "startProtocol":
          protocolStarted(timeStamp);
          break;
        case "sampleSearch":
          sampleSearched(int.parse(value), timeStamp);
          break;
        default:
      }
    });
  }

  void protocolStarted(String timeStamp) {
    //@TODO: Implement Stub
    events.add(new TimelineEventModel(
        timeStamp: DateTime.now().toString().substring(0, 16),
        eventString: "Protocol started.",
        eventType: 2,
        eventIcon: Icons.check,
        eventColor: Colors.green,
        id: 1));
  }

  void noteComplete(int stepNr, String timeStamp) {
    String str = stepNr == -1 ? "Note taken." : "Step-note taken at $stepNr";
    events.add(new TimelineEventModel(
        timeStamp: DateTime.now().toString().substring(0, 16),
        eventString: str,
        eventType: 2,
        eventIcon: Icons.rate_review,
        eventColor: UiConstants.primaryColor,
        id: 1));
  }

  void stepCompleteNative(String nativeString, String timeStamp) {
    events.add(new TimelineEventModel(
        timeStamp: timeStamp.substring(0, 16),
        eventString: nativeString,
        eventType: 1,
        eventIcon: Icons.check,
        eventColor: Colors.lightGreen,
        id: 1));
  }

  void stepComplete(int origin, int dest, String timeStamp) {
    events.add(new TimelineEventModel(
        timeStamp: timeStamp.substring(0, 16),
        eventString: "You traversed from $origin to $dest",
        eventType: 1,
        eventIcon: Icons.check,
        eventColor: Colors.lightGreen,
        id: 1));
  }

  void jumpComplete(String nativeString, String timeStamp) {
    events.add(new TimelineEventModel(
        timeStamp: timeStamp.substring(0, 16),
        eventString: nativeString,
        eventType: 1,
        eventIcon: Icons.check,
        eventColor: Colors.lightGreen,
        id: 1));
  }

  void sampleSearched(int sampleNr, String timeStamp) {
    events.add(new TimelineEventModel(
        timeStamp: timeStamp.substring(0, 16),
        eventString: "Asked location for sample $sampleNr.",
        eventType: 2,
        eventIcon: Icons.search,
        eventColor: UiConstants.primaryColor,
        id: 1));
  }

  void timerSet(String params, String timeStamp) {
    events.add(new TimelineEventModel(
        timeStamp: timeStamp.substring(0, 16),
        eventString: params,
        eventType: 2,
        eventIcon: Icons.timer,
        eventColor: Colors.yellow ,
        id: 1));
  }

  void photoTaken(String timeStamp) {
    events.add(new TimelineEventModel(
        timeStamp: timeStamp.substring(0, 16),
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

  void saveTimeline(dynamic experimentReference) async {
    GetStorage box = GetStorage();
    var timelineJson = events.map((e) {
      return e.toJson();
    }).toList();
    await box.write("${AppConstants.expirementStorage}-$experimentReference",
        {"timeline": timelineJson});
  }
}
