import 'dart:async';
import 'dart:convert';

import 'package:ascenscia/app/app_constants.dart';
import 'package:ascenscia/app/data/models/timer_model.dart';
import 'package:ascenscia/app/modules/experiment/state/timer_state.dart';
import 'package:ascenscia/app/services/protocol_service.dart';

import 'package:ascenscia/main.dart';
import 'package:flutter/foundation.dart';
import 'package:get/utils.dart';
import 'package:sprintf/sprintf.dart';

class TimerController extends ChangeNotifier {
  late RestorableTimerState timerState;
  ProtocolAPIService protocolAPIService = getIt<ProtocolAPIService>();
  // List<Timer> timers = [];

  TimerController(RestorableTimerState _state) {
    this.timerState = _state;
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

  String getTimerUpdates(String currentTTSLanguage) {
    String concat = "";
    timerState.value.timers.forEach((model) {
      concat += sprintf(AppConstants.timer_update[currentTTSLanguage]!,
          [model.name, ...model.getMinutesAndSeconds()]);
    });
    return concat;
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
    print("setTimer: $minutes $seconds");
    if (minutes != null) seconds += minutes * 60;

    print(timerState.value.timers);
    TimerModel? timerModel = timerState.value.timers
        .firstWhereOrNull((model) => model.timeLeft == 0);
    if (timerModel == null) {
      return false;
    }
    _startTimer(timerModel, seconds, minutes != null);
    return true;
  }

  void restoreTimers() {
    timerState.value.timers.forEach((model) {
      if (model.timeLeft > 0) {
        _startTimer(model, model.timeLeft, model.speakInMinutes);
      }
    });
  }

  void _startTimer(TimerModel model, int totalSeconds, bool _speakInMinutes) {
    model.speakInMinutes = _speakInMinutes;
    model.timeLeft = totalSeconds;
    print("Setting timer for $totalSeconds seconds");
    var timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (model.timeLeft > 0) {
        print("Timer ${model.name} time left ${model.timeLeft}");
        model.timeLeft--;
      } else {
        model.timeLeft = 0;
        timer.cancel();
        protocolAPIService.speakTTS("Timer ${model.name} has ended");
      }
      notifyListeners();
    });
  }
}
