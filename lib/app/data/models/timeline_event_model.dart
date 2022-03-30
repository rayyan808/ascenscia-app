// In these events: timestamp, eventstring, eventtype, eventicon

import 'package:flutter/material.dart';

class TimelineEventModel {
  String timeStamp = "";
  String eventString = "";
  int eventType = 0;
  IconData eventIcon = Icons.check;
  int id = 0;

  TimelineEventModel(
      {required this.timeStamp,
        required this.eventString,
        required this.eventType,
        required this.eventIcon,
        required this.id
      });

  TimelineEventModel.fromJson(Map<String, dynamic> json) {
    timeStamp = json['timeStamp'];
    eventString = json['eventString'];
    eventType = json['eventType'];
    eventIcon = json['eventIcon'];
    id = json['id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['timeStamp'] = this.timeStamp;
    data['eventString'] = this.eventString;
    data['eventType'] = this.eventType;
    data['eventIcon'] = this.eventIcon;
    data['id'] = this.id;
    return data;
  }
}