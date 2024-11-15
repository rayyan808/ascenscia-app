import 'dart:convert';
import 'package:ascenscia/app/data/models/timer_model.dart';
import 'package:flutter/widgets.dart';

class RestorableTimerState extends RestorableValue<TimerState> {
  TimerState _timerState;
  RestorableTimerState(this._timerState) {
    _timerState.addListener(_onTimerChanged);
  }
  void _onTimerChanged() {
    notifyListeners();
    didUpdateValue(_timerState);
  }

  void _attachListener() {
    _timerState.addListener(_onTimerChanged);
  }

  @override
  TimerState createDefaultValue() {
    final s = TimerState();
    _timerState = s;
    _attachListener();
    return s;
  }

  @override
  TimerState fromPrimitives(Object? data) {
    print("[Timer State] Loading Timers..");

    if (data != null) {
      _timerState = TimerState.fromJson(jsonDecode(jsonEncode(data)));
      _attachListener();
      print(_timerState.toJson().toString());
      return _timerState;
    } else {
      print("DATA WAS NULL");
      return createDefaultValue();
    }
  }

  @override
  Object? toPrimitives() {
    print("[Timer State] Storing Timers..");
    return _timerState.toJson();
  }

  @override
  set value(TimerState newValue) {
    if (_timerState != newValue) {
      _timerState.removeListener(_onTimerChanged);
      _timerState = newValue;
      _attachListener();
    }
    super.value = newValue;
  }

  @override
  void dispose() {
    _timerState.removeListener(_onTimerChanged);
    super.dispose();
  }

  @override
  void didUpdateValue(TimerState? oldValue) {}
}

class TimerState extends ChangeNotifier {
  List<TimerModel> _timers = [];
  List<TimerModel> get timers => _timers;

  DateTime _timestamp = DateTime.timestamp();
  DateTime get timestamp => _timestamp;

  set timestamp(DateTime stamp) {
    _timestamp = stamp;
    notifyListeners();
  }

  set timers(List<TimerModel> value) {
    _removeListeners();
    _timers = value;

    _attachListeners();
    notifyListeners();
  }

  void _onTimerModelChanged() {
    notifyListeners();
  }

  void _attachListeners() {
    for (var timer in _timers) {
      timer.addListener(_onTimerModelChanged);
    }
  }

  void _removeListeners() {
    for (var timer in _timers) {
      timer.removeListener(_onTimerModelChanged);
    }
  }

  TimerState() {
    for (var i = 1; i < 6; i++) {
      _timers.add(new TimerModel(
          name: i.toString(), index: i, timeLeft: 0, expanded: false));
    }
    _attachListeners();
  }
  Map<String, dynamic> toJson() {
    var mappedTimers = timers.map((timerModel) => timerModel.toJson()).toList();
    return {
      'timers': mappedTimers,
      'timestamp': DateTime.timestamp().toIso8601String()
    };
  }

  static TimerState fromJson(Map<String, dynamic> json) {
    return TimerState()
      ..timestamp = DateTime.parse(json['timestamp'] as String)
      ..timers = (json['timers'] as List<dynamic>)
          .map((e) => TimerModel.fromJSON(e as Map<String, dynamic>))
          .toList();
  }
}
