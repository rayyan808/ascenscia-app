import 'package:ascenscia/app/app_constants.dart';
import 'package:ascenscia/app/data/models/timeline_event_model.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/state_manager.dart';

class TimelineService extends GetxService {
  List<TimelineEventModel> events = [];
  BuildContext? context = Get.context;

  void reset() {
    events = [];
  }

  void updateTimelineWithIntent(Map<dynamic, dynamic> backendEvents) {
    backendEvents.forEach((key, vv) {
      String v = vv.toString();
      var timeStamp = v.substring(
          v.indexOf('|') + 1); //extract all content after | seperator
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
        case "jump":
          jumpComplete(int.parse(value));
          break;
        case "startProtocol":
          protocolStarted();
          break;
        case "repeat":
          repeatedStep();
          break;
        case "sampleSearch":
          sampleSearched(int.parse(value));
          break;
        case "switchProtocol":
          switchedProtocol(int.parse(value));
          break;
        case "setTimer":
          timerSet(int.parse(value));
          break;
        case "stopTimer":
          stoppedTimer();
          break;
        default:
      }
    });
  }
  
  DateTime getISOTime() {
    return DateTime.now();
  }

  void protocolStarted() {
    events.add(new TimelineEventModel(
        timeStamp: getISOTime(),
        eventString: "Protocol started.",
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

  void noteComplete(int stepNr) {
    String str = stepNr <= -1 ? "Note taken." : "Step-note taken at $stepNr";
    events.add(new TimelineEventModel(
        timeStamp: getISOTime(),
        eventString: str,
        eventType: TIMELINE_EVENT_TYPE.EXPERIMENT_ACTION.name,
        eventIcon: Icons.rate_review,
        eventColor: Theme.of(context!).colorScheme.primary,
        id: 1));
  }

  void noteSent(String noteLength) {
    events.add(new TimelineEventModel(
        timeStamp: getISOTime(),
        eventString: "Note uploaded to ELN ($noteLength)",
        eventType: TIMELINE_EVENT_TYPE.UPLOAD.name,
        eventIcon: Icons.rate_review,
        eventColor: Theme.of(context!).colorScheme.primary,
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

    void repeatedStep() {
    events.add(new TimelineEventModel(
        timeStamp: getISOTime(),
        eventString: "Repeated step",
        eventType: TIMELINE_EVENT_TYPE.EXPERIMENT_ACTION.name,
        eventIcon: Icons.repeat,
        eventColor: Colors.yellow,
        id: 1));
  }

  void stepComplete(int origin, int dest) {
    events.add(new TimelineEventModel(
        timeStamp: getISOTime(),
        eventString: "You traversed from $origin to $dest",
        eventType: TIMELINE_EVENT_TYPE.INTENT.name,
        eventIcon: Icons.check,
        eventColor: Colors.lightGreen,
        id: 1));
  }

  void jumpComplete(int jumpNr) {
    events.add(new TimelineEventModel(
        timeStamp: getISOTime(),
        eventString: "Jumped to step $jumpNr",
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
        eventColor: Theme.of(context!).colorScheme.primary,
        id: 1));
  }

  void switchedProtocol(int protocolNr) {
    events.add(new TimelineEventModel(
        timeStamp: getISOTime(),
        eventString: "Switched to protocol ${protocolNr + 1}.",
        eventType: TIMELINE_EVENT_TYPE.INTENT.name,
        eventIcon: Icons.move_down_rounded,
        eventColor: Theme.of(context!).colorScheme.primary,
        id: 1));
  }

  void timerSet(dynamic minutes) {
    events.add(new TimelineEventModel(
        timeStamp: getISOTime(),
        eventString: "Timer set for $minutes minutes",
        eventType: TIMELINE_EVENT_TYPE.INTENT.name,
        eventIcon: Icons.timer,
        eventColor: Colors.lightGreen,
        id: 1));
  }

  void stoppedTimer() {
    events.add(new TimelineEventModel(
        timeStamp: getISOTime(),
        eventString: "Manually stopped timer",
        eventType: TIMELINE_EVENT_TYPE.INTENT.name,
        eventIcon: Icons.timer,
        eventColor: UiConstants.redAccent,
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
