import 'package:ascenscia/app/app_constants.dart';
import 'package:ascenscia/app/data/models/timeline_event_model.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';

class TimelineService {
  List<TimelineEventModel> events = [];

  void reset() {
    events = [];
  }

  void updateTimeline(Map<dynamic, dynamic> backendEvents) {
    backendEvents.forEach((key, vv) {
      String v = vv.toString();
      var value = v.substring(0, v.indexOf('|'));
      switch (key) {
        case "makeANote":
          noteComplete(-1);
          break;
        case "next":
          stepCompleteNative(value);
          break;
        case "previous":
          stepCompleteNative(value);
          break;
        case "makeAStepNote":
          noteComplete(int.parse(value));
          break;
        case "setTimer":
          timerSet(value);
          break;
        case "jump":
          jumpComplete(value);
          break;
        case "startProtocol":
          protocolStarted("");
          break;
        case "sampleSearch":
          sampleSearched(int.parse(value));
          break;
        default:
      }
    });
  }

  DateTime getISOTime() {
    return DateTime.now();
  }

  void protocolStarted(String protocolName) {
    //@TODO: Implement Stub
    events.add(new TimelineEventModel(
        timeStamp: getISOTime(),
        eventString: "Protocol: $protocolName started.",
        eventType: TIMELINE_EVENT_TYPE.INTENT.name,
        eventIcon: Icons.check,
        eventColor: Colors.green,
        id: 1));
  }

  void editedNote(String oldNote, String newNote) {
    events.add(new TimelineEventModel(
        timeStamp: getISOTime(),
        eventString: "Edited note from $oldNote, to $newNote",
        eventType: TIMELINE_EVENT_TYPE.EXPERIMENT_ACTION.name,
        eventIcon: Icons.edit,
        eventColor: Colors.lightGreen,
        id: 1));
  }

  void changedValue(String protocolName, int protocolStep, String oldValue, String newValue, ) {
    events.add(new TimelineEventModel(
        timeStamp: getISOTime(),
        eventString: "In protocol $protocolName at step $protocolStep, the value was changed from $oldValue to $newValue",
        eventType: TIMELINE_EVENT_TYPE.EXPERIMENT_ACTION.name,
        eventIcon: Icons.edit,
        eventColor: Colors.lightGreen,
        id: 1));
  }

  void noteComplete(int stepNr) {
    String str = stepNr <= -1 ? "Note taken." : "Step-note taken at $stepNr";
    events.add(new TimelineEventModel(
        timeStamp: getISOTime(),
        eventString: str,
        eventType: TIMELINE_EVENT_TYPE.EXPERIMENT_ACTION.name,
        eventIcon: Icons.rate_review,
        eventColor: UiConstants.primaryColor,
        id: 1));
  }

  void noteSent() {
    events.add(new TimelineEventModel(
        timeStamp: getISOTime(),
        eventString: "Note uploaded to ELN",
        eventType: TIMELINE_EVENT_TYPE.UPLOAD.name,
        eventIcon: Icons.rate_review,
        eventColor: UiConstants.primaryColor,
        id: 1));
  }

  void stepCompleteNative(String nativeString) {
    events.add(new TimelineEventModel(
        timeStamp: getISOTime(),
        eventString: nativeString,
        eventType: TIMELINE_EVENT_TYPE.EXPERIMENT_ACTION.name,
        eventIcon: Icons.check,
        eventColor: Colors.lightGreen,
        id: 1));
  }

  void stepComplete(int origin, int dest, String protocolName) {
    events.add(new TimelineEventModel(
        timeStamp: getISOTime(),
        eventString: "You traversed from $origin to $dest in $protocolName",
        eventType: TIMELINE_EVENT_TYPE.INTENT.name,
        eventIcon: Icons.check,
        eventColor: Colors.lightGreen,
        id: 1));
  }

  void switchProtocol(String protocolName) {
    events.add(new TimelineEventModel(
        timeStamp: getISOTime(),
        eventString: "Switched to $protocolName",
        eventType: TIMELINE_EVENT_TYPE.INTENT.name,
        eventIcon: Icons.switch_left,
        eventColor: Color.fromARGB(255, 17, 37, 75),
        id: 1));
  }

  void jumpComplete(String nativeString) {
    events.add(new TimelineEventModel(
        timeStamp: getISOTime(),
        eventString: nativeString,
        eventType: TIMELINE_EVENT_TYPE.INTENT.name,
        eventIcon: Icons.check,
        eventColor: Colors.lightGreen,
        id: 1));
  }

  void sampleSearched(int sampleNr) {
    events.add(new TimelineEventModel(
        timeStamp: getISOTime(),
        eventString: "Asked location for sample ${sampleNr + 1}.",
        eventType: TIMELINE_EVENT_TYPE.INTENT.name,
        eventIcon: Icons.search,
        eventColor: UiConstants.primaryColor,
        id: 1));
  }

  void timerSet(String params) {
    events.add(new TimelineEventModel(
        timeStamp: getISOTime(),
        eventString: params,
        eventType: TIMELINE_EVENT_TYPE.INTENT.name,
        eventIcon: Icons.timer,
        eventColor: Colors.yellow,
        id: 1));
  }

  void photoTaken() {
    events.add(new TimelineEventModel(
        timeStamp: getISOTime(),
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
      var text =
          element.eventString + " @ " + element.timeStamp.toIso8601String();
      timelineText.add(text);
    });
    return timelineText.toString();
  }
}
