import 'package:flutter/foundation.dart';

class TimerModel extends ChangeNotifier {
  int index;
  String name;
  bool _expanded;
  bool active = false;
  int _timeLeft;
  bool _speakInMinutes;

  TimerModel({
    required this.name,
    required this.index,
    required int timeLeft,
    required bool expanded,
    bool speakInMinutes = false,
  })  : _timeLeft = timeLeft,
        _expanded = expanded,
        _speakInMinutes = speakInMinutes;

  int get timeLeft => _timeLeft;

  set timeLeft(int value) {
    if (_timeLeft != value) {
      _timeLeft = value;
      notifyListeners();
    }
  }

  bool get expanded => _expanded;

  set expanded(bool value) {
    if (_expanded != value) {
      _expanded = value;
      notifyListeners();
    }
  }

  bool get speakInMinutes => _speakInMinutes;

  set speakInMinutes(bool value) {
    if (_speakInMinutes != value) {
      _speakInMinutes = value;
      notifyListeners();
    }
  }

  TimerModel.fromJSON(Map<String, dynamic> data)
      : name = data['name'],
        active = data['active'],
        index = data['index'],
        _timeLeft = data['timeLeft'],
        _expanded = data['expanded'],
        _speakInMinutes = data['speakInMinutes'] ?? false;

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'active': active,
      'index': index,
      'timeLeft': _timeLeft,
      'expanded': _expanded,
      'speakInMinutes': _speakInMinutes,
    };
  }

  String formatTime() {
  final minAndSeconds = getMinutesAndSeconds();
  
  // Assume minAndSeconds[0] contains total minutes, minAndSeconds[1] contains seconds
  final totalMinutes = minAndSeconds[0];
  final seconds = minAndSeconds[1];
  
  final hours = totalMinutes ~/ 60; // Integer division to get hours
  final minutes = totalMinutes % 60; // Remainder to get remaining minutes

  final hoursString = hours > 0 ? '${hours.toString().padLeft(2, '0')}:' : '';
  final minutesString = '${minutes.toString().padLeft(2, '0')}';
  final secondsString = '${seconds.toString().padLeft(2, '0')}';

  return '$hoursString$minutesString:$secondsString';
  }

  List<int> getHoursMinutesAndSeconds() {
  final duration = Duration(seconds: _timeLeft);
  final hours = duration.inHours;
  final minutes = duration.inMinutes % 60;
  final seconds = duration.inSeconds % 60;
  return [hours, minutes, seconds];
}

  List<int> getMinutesAndSeconds() {
    final duration = Duration(seconds: _timeLeft);
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return [minutes, seconds];
  }
}
