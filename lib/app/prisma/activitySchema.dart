import 'package:googleapis/analyticsreporting/v4.dart';
import 'package:mongo_dart/mongo_dart.dart';
import './timelineSchema.dart';

class ActivitySchema {
  late ObjectId id;
  late ObjectId user_id;
  late List<TimelineSchema> timelines;
  late bool complete;
  late DateTime created_at;
  late DateTime ended_at;

  ActivitySchema(
      {required this.id,
      required this.user_id,
      required this.timelines,
      required this.complete,
      required this.created_at,
      required this.ended_at});

  ActivitySchema.fromJson(Map<String, dynamic> data) {
    data['id'] = this.id;
    data['user_id'] = this.user_id;
    data['timelines'] = this.timelines;
    data['complete'] = this.complete;
    data['created_at'] = this.created_at;
    data['ended_at'] = this.ended_at;
    //return data;
  }
  toJson() {
    Map<String, dynamic> data = {};
    data['id'] = this.id;
    data['user_id'] = this.user_id;
    data['timelines'] = this.timelines;
    data['complete'] = this.complete;
    data['created_at'] = this.created_at;
    data['ended_at'] = this.ended_at;
    return data;
  }
}
