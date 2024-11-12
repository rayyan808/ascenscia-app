import 'dart:async';

import 'package:ascenscia/app/data/models/timer_model.dart';
import 'package:ascenscia/app/modules/experiment/state/timer_state.dart';
import 'package:ascenscia/app/services/protocol_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/main.dart';
import 'package:flutter/foundation.dart';
import 'package:get/utils.dart';

class TimerController extends ChangeNotifier {
  late RestorableTimerState timerState;
  SettingsService settingsService = getIt<SettingsService>();
  // List<Timer> timers = [];

  TimerController(RestorableTimerState _state) {
    this.timerState = _state;
    ProtocolAPIService protocolAPIService = getIt<ProtocolAPIService>();
    protocolAPIService.latchTimerController(this);
  }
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

  bool setTimer(int? minutes, int seconds) {
    if (minutes != null) seconds += minutes * 60;
    print("setTimer:");
    print(timerState.value.timers);
    TimerModel? timerModel = timerState.value.timers
        .firstWhereOrNull((model) => model.timeLeft == 0);
    if (timerModel == null) {
      return false;
    }
    _startTimer(timerModel, seconds, minutes != null);
    return true;
  }

  void _startTimer(TimerModel model, int totalSeconds, bool _speakInMinutes) {
    model.speakInMinutes = _speakInMinutes;
    Timer.periodic(Duration(seconds: totalSeconds), (timer) {
      if (model.timeLeft > 0) {
        model.timeLeft--;
      } else {
        timer.cancel();
      }
      notifyListeners();
    });
  }
}
