import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';

class TimelineEventModel {
  late DateTime timeStamp;
  String eventString = "";
  String eventType = "";
  IconData eventIcon = Icons.check;
  Color eventColor = Colors.green;
  int id = 0;

  TimelineEventModel(
      {required this.timeStamp,
      required this.eventString,
      required this.eventType,
      required this.eventIcon,
      required this.eventColor,
      required this.id});

  TimelineEventModel.fromJson(Map<String, dynamic> json) {
    print(
        "Loading timeline with vals: ${UiConstants.timeLineIcons[json['eventIcon']]!} & ${UiConstants.timeLineIcons[json['eventIcon']]!} ");
    timeStamp = DateTime.parse(json['timeStamp']);
    eventString = json['eventString'];
    eventType = json['eventType'];
    eventIcon = UiConstants.timeLineIcons[json['eventIcon']]!;
    eventColor = UiConstants.timeLineColors[
        json['eventColor']]!; //Map key to actual Color/Icon Data
    id = json['id'];
  }

  Map<String, dynamic> toJson() {
    var eIcon = UiConstants.timeLineIcons.entries
        .firstWhere((element) => element.value == this.eventIcon)
        .key;
    var eColor = UiConstants.timeLineColors.entries
        .firstWhere((element) => element.value == this.eventColor)
        .key;
    debugPrint("Saving timeline values: $eIcon & $eColor");
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['timeStamp'] = this.timeStamp.toIso8601String();
    data['eventString'] = this.eventString;
    data['eventType'] = this.eventType;
    data['eventIcon'] = eIcon;
    data['eventColor'] = eColor;
    data['id'] = this.id;
    return data;
  }
}
