class TimelineEventSchema {
  final String event;
  final DateTime timestamp;
  TimelineEventSchema({required this.event, required this.timestamp});
  Map<String, dynamic> spread() {
    return {'event': event, 'timestamp': timestamp.toIso8601String()};
  }
}
