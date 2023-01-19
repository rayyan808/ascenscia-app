import 'dart:ffi';

import 'package:googleapis/analyticsreporting/v4.dart';
import 'package:mongo_dart/mongo_dart.dart';
import './timelineSchema.dart';

class ActivitySchema {
  late ObjectId id;
  late ObjectId user_id;
  late List<TimelineSchema> timelines;
  late bool complete;
  late DateTime started_at;
  late DateTime ended_at;
  late String access_token;
  int experiment_views = 0;

  ActivitySchema(
      {required this.user_id,
      required this.timelines,
      required this.complete,
      required this.started_at,
      required this.access_token});

  ActivitySchema.fromJson(Map<String, dynamic> data) {
    data['id'] = this.id;
    data['user_id'] = this.user_id;
    data['timelines'] = this.timelines;
    data['complete'] = this.complete;
    data['started_at'] = this.started_at;
    data['ended_at'] = this.ended_at;
    data['experiment_views'] = this.experiment_views;
    data['access_token'] = this.access_token;
    //return data;
  }
  toJson() {
    Map<String, dynamic> data = {};

    data['user_id'] = this.user_id;
    data['timelines'] = this.timelines;
    data['complete'] = this.complete;
    data['started_at'] = this.started_at;
    data['ended_at'] = this.ended_at;
    data['experiment_views'] = this.experiment_views;
    data['access_token'] = this.access_token;
    return data;
  }

  Map<String, dynamic> spread() {
    return {
      'access_token': this.access_token,
      'user_id': this.user_id,
      'timelines': this.timelines.map((e) => e.spread()).toList(),
      'complete': this.complete,
      'started_at': this.started_at.toIso8601String(),
      'ended_at': this.ended_at.toIso8601String()
    };
  }
}
