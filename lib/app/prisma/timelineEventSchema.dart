class TimelineEventSchema {
  final String event;
  final DateTime timestamp;
  final String type;
  TimelineEventSchema(
      {required this.event, required this.timestamp, required this.type});
}
