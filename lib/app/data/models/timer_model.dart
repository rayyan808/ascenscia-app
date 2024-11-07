import 'dart:async';

import 'package:get/get.dart';

class TimerModel {
  int index = 0;
  String name = "";
  bool expanded = false;
  int timeLeft = 0;
  Timer? _timer;
  bool speakInMinutes = false;
  TimerModel(
      {required this.name,
      required this.index,
      required this.timeLeft,
      required this.expanded});

  TimerModel.fromJSON(Map<String, dynamic> data) {
    this.name = data['name'];
    this.index = data['index'];
    this.timeLeft = data['timeLeft'];
    this.expanded = data['expanded'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['name'] = this.name;
    data['index'] = this.index;
    data['timeLeft'] = this.timeLeft;
    data['expanded'] = this.expanded;
    return data;
  }

  startTimer(int timeInMS, bool minutes) {
    this.speakInMinutes = minutes;
    _timer = Timer.periodic(Duration(milliseconds: timeInMS), (timer) {
      if (timeLeft > 0) {
        timeLeft--;
      } else {
        timer.cancel();
      }
    });
  }

  stopTimer() {
    _timer?.cancel();
  }

  String formatTime() {
    final totalSeconds = (timeLeft / 1000).ceil();
    final duration = Duration(seconds: totalSeconds);
    final minutes = duration.inMinutes;
    final seconds = totalSeconds % 60;

    final minutesString = '$minutes'.padLeft(2, '0');
    final secondsString = '$seconds'.padLeft(2, '0');
    return '$minutesString:$secondsString';
  }
}
