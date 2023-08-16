import 'dart:ffi';
import './timelineSchema.dart';

class ActivitySchema {
  late String id;
  late String user_id;
  late String organization;
  late List<TimelineSchema> timelines;
  late bool complete;
  late DateTime started_at;
  late DateTime ended_at;
  late String access_token;
  int experiment_views = 0;

  ActivitySchema(
      {required this.user_id,
      required this.organization,
      required this.timelines,
      required this.complete,
      required this.started_at,
      required this.access_token,
      required experiment_views});

  ActivitySchema.fromJson(Map<String, dynamic> data) {
    data['organization'] = this.organization;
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
    data['organization'] = this.organization;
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
      'organization': this.organization,
      'access_token': this.access_token,
      'user_id': this.user_id,
      'timelines': this.timelines.map((e) => e.spread()).toList(),
      'complete': this.complete,
      'started_at': this.started_at.toIso8601String(),
      'ended_at': this.ended_at.toIso8601String(),
      'experiment_views': this.experiment_views
    };
  }
}
