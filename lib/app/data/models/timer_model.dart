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
    final minutesString = '${minAndSeconds[0]}'.padLeft(2, '0');
    final secondsString = '${minAndSeconds[1]}'.padLeft(2, '0');
    return '$minutesString:$secondsString';
  }

  List<int> getMinutesAndSeconds() {
    final duration = Duration(seconds: _timeLeft);
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return [minutes, seconds];
  }
}
