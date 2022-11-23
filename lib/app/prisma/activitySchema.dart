import 'package:mongo_dart/mongo_dart.dart';
import './timelineSchema.dart';

class ActivitySchema {
  final ObjectId id;
  final ObjectId user_id;
  final TimelineSchema timelines;
  final bool complete;
  final DateTime created_at;
  final DateTime ended_at;

  const ActivitySchema(
      {required this.id,
      required this.user_id,
      required this.timelines,
      required this.complete,
      required this.created_at,
      required this.ended_at});

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['user_id'] = this.user_id;
    data['timelines'] = this.timelines;
    data['complete'] = this.complete;
    data['created_at'] = this.created_at;
    data['ended_at'] = this.ended_at;
    return data;
  }
}
