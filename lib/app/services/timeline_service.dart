import 'package:elementa/app/app_constants.dart';
import 'package:elementa/app/data/models/timeline_event_model.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/state_manager.dart';

class TimelineService extends GetxService {
  List<TimelineEventModel> events = [];

  void reset() {
    events = [];
  }

  void updateTimeline(Map<dynamic, dynamic> backendEvents) {
    print(backendEvents.entries.length);
    backendEvents.forEach((key, vv) {
      String v = vv.toString();
      print("$key with $v");
      var timeStamp = v.substring(
          v.indexOf('|') + 1); //extract all content after | seperator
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
        timeStamp: timeStamp,
        eventString: "Protocol started.",
        eventType: TIMELINE_EVENT_TYPE.INTENT.name,
        eventIcon: Icons.check,
        eventColor: Colors.green,
        id: 1));
  }

  void noteComplete(int stepNr, String timeStamp) {
    String str = stepNr <= -1 ? "Note taken." : "Step-note taken at $stepNr";
    events.add(new TimelineEventModel(
        timeStamp: timeStamp,
        eventString: str,
        eventType: TIMELINE_EVENT_TYPE.EXPERIMENT_ACTION.name,
        eventIcon: Icons.rate_review,
        eventColor: UiConstants.primaryColor,
        id: 1));
  }

  void noteSent(String noteLength, String timeStamp) {
    events.add(new TimelineEventModel(
        timeStamp: timeStamp,
        eventString: "Note uploaded to ELN ($noteLength)",
        eventType: TIMELINE_EVENT_TYPE.UPLOAD.name,
        eventIcon: Icons.rate_review,
        eventColor: UiConstants.primaryColor,
        id: 1));
  }

  void stepCompleteNative(String nativeString, String timeStamp) {
    events.add(new TimelineEventModel(
        timeStamp: timeStamp,
        eventString: nativeString,
        eventType: TIMELINE_EVENT_TYPE.EXPERIMENT_ACTION.name,
        eventIcon: Icons.check,
        eventColor: Colors.lightGreen,
        id: 1));
  }

  void stepComplete(int origin, int dest, String timeStamp) {
    events.add(new TimelineEventModel(
        timeStamp: timeStamp,
        eventString: "You traversed from $origin to $dest",
        eventType: TIMELINE_EVENT_TYPE.INTENT.name,
        eventIcon: Icons.check,
        eventColor: Colors.lightGreen,
        id: 1));
  }

  void jumpComplete(String nativeString, String timeStamp) {
    events.add(new TimelineEventModel(
        timeStamp: timeStamp,
        eventString: nativeString,
        eventType: TIMELINE_EVENT_TYPE.INTENT.name,
        eventIcon: Icons.check,
        eventColor: Colors.lightGreen,
        id: 1));
  }

  void sampleSearched(int sampleNr, String timeStamp) {
    events.add(new TimelineEventModel(
        timeStamp: timeStamp,
        eventString: "Asked location for sample ${sampleNr + 1}.",
        eventType: TIMELINE_EVENT_TYPE.INTENT.name,
        eventIcon: Icons.search,
        eventColor: UiConstants.primaryColor,
        id: 1));
  }

  void timerSet(String params, String timeStamp) {
    events.add(new TimelineEventModel(
        timeStamp: timeStamp,
        eventString: params,
        eventType: TIMELINE_EVENT_TYPE.INTENT.name,
        eventIcon: Icons.timer,
        eventColor: Colors.yellow,
        id: 1));
  }

  void photoTaken(String timeStamp) {
    events.add(new TimelineEventModel(
        timeStamp: timeStamp,
        eventString: "Photo note added",
        eventType: TIMELINE_EVENT_TYPE.MEDIA_RECORD.name,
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
