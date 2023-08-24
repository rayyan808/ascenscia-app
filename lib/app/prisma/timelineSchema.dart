import 'package:ascenscia/app/prisma/timelineEventSchema.dart';

class TimelineSchema {
  final List<TimelineEventSchema> events;
  TimelineSchema({required this.events});

  Map<String, dynamic> spread() {
    List x = [];
    events.forEach((element) {
      x.add(element.spread());
    });
    return {'events': x};
  }
}
