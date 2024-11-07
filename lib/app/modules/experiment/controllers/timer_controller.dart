import 'dart:async';

import 'package:ascenscia/app/data/models/timer_model.dart';
import 'package:ascenscia/app/modules/experiment/state/timer_state.dart';
import 'package:flutter/foundation.dart';

class TimerController extends ChangeNotifier {
  late RestorableTimerState timerState;
  List<Timer> timers = [];

  void cancelAllTimers() {
    debugPrint("CANCELLING ALL TIMERS..");
    List<TimerModel> updatedModels = timerState.value.timers.map((_timer) {
      _timer.expanded = false;
      _timer.timeLeft = 0;
      _timer.stopTimer();
      return _timer;
    }).toList();
    timerState.value.timers = updatedModels;
    notifyListeners();
  }

  void setTimerExpansion(TimerModel timerModel) {
    List<TimerModel> updatedModels = timerState.value.timers.map((model) {
      if (model == timerModel) {
        model.expanded = !model.expanded;
      } else {
        model.expanded = false;
      }
      return model;
    }).toList();
    timerState.value.timers = updatedModels;
    notifyListeners();
  }

  void cancelTimer(TimerModel timerModel) {
    List<TimerModel> updatedModels = timerState.value.timers.map((model) {
      if (model == timerModel) {
        model.stopTimer();
      }
      return model;
    }).toList();

    timerState.value.timers = updatedModels;
    notifyListeners();
  }
}
