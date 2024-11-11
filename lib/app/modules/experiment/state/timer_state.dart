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
    print('Listener attached to TimerState');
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
    print("fromPrimitives called");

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
  void didUpdateValue(TimerState? oldValue) {
    print("DID UPDATE VALUE");
  }
}

class TimerState extends ChangeNotifier {
  List<TimerModel> _timers = [];
  List<TimerModel> get timers => _timers;

  set timers(List<TimerModel> value) {
    _timers = value;

    print('timers has been updated in TimerState');
    notifyListeners();
  }

  TimerState() {
    for (var i = 0; i < 3; i++) {
      _timers.add(new TimerModel(
          name: i.toString(), index: i, timeLeft: 0, expanded: false));
    }
  }
  Map<String, dynamic> toJson() {
    print("Saving Timers...");
    return {'timers': timers.map((tableModel) => tableModel.toJson()).toList()};
  }

  static TimerState fromJson(Map<String, dynamic> json) {
    print("fromJSON called on TimerState with $json");
    return TimerState()
      ..timers = (json['timers'] as List<dynamic>)
          .map((e) => TimerModel.fromJSON(e as Map<String, dynamic>))
          .toList();
  }
}
