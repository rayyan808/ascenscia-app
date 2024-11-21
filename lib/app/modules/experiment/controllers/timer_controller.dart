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
  late Timer singletonTimer;
  bool singletonTimerActivated = false;

  TimerController(RestorableTimerState _state) {
    this.timerState = _state;
    protocolAPIService.latchTimerController(this);
  }
  void cancelAllTimers() {
    debugPrint("Cancelling all Timers..");
    List<TimerModel> updatedModels = timerState.value.timers.map((_timer) {
      _timer.expanded = false;
      _timer.active = false;
      _timer.timeLeft = 0;
      return _timer;
    }).toList();
    singletonTimerActivated = false;
    try {
      singletonTimer.cancel();
    } catch (e) {
      debugPrint("Singleton Timer was never initialized, no need to kill");
    }
    timerState.value.timers = updatedModels;
    notifyListeners();
  }

  String getTimerUpdates(String currentTTSLanguage) {
    String concat = "";
    timerState.value.timers.where((t) => t.active).forEach((model) {
      concat += sprintf(AppConstants.timer_update[currentTTSLanguage]!,
          [model.name, ...model.getMinutesAndSeconds()]);
    });
    return concat != "" ? concat : "There are no timers running";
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
        model.active = false;
        model.expanded = false;
        model.timeLeft = 0;
      }
      return model;
    }).toList();

    timerState.value.timers = updatedModels;
    notifyListeners();
  }

  bool setTimer(int? minutes, int seconds) {
    debugPrint("setTimer: $minutes $seconds");
    if (minutes != null) seconds += minutes * 60;

    TimerModel? timerModel = timerState.value.timers
        .firstWhereOrNull((model) => model.timeLeft == 0);
    if (timerModel == null) {
      return false;
    }
    _startTimer(timerModel, seconds, minutes != null);
    return true;
  }

  void restoreTimers(String currentTTSLanguage) {
    var currentTimestamp = DateTime.timestamp();
    timerState.value.timers.where((m) => m.active).forEach((model) {
      var timeDiff = model.timeLeft -
          (currentTimestamp.difference(timerState.value.timestamp).inSeconds);
      if (timeDiff <= 0) {
        protocolAPIService
            .speakTTS("Timer ${model.name} ended while app was in background.");
        model.active = false;
        model.expanded = false;
        model.timeLeft = 0;
      } else {
        model.timeLeft = timeDiff;
        _startTimer(model, model.timeLeft, model.speakInMinutes);
      }
    });
  }

  void activateSingletonTimer() {
    singletonTimerActivated = true;
    singletonTimer = Timer.periodic(Duration(seconds: 1), (timer) {
      var activeTimers = timerState.value.timers.where((t) => t.active);
      activeTimers.forEach((model) {
        if (model.timeLeft > 0) {
          model.timeLeft--;
        } else {
          model.timeLeft = 0;
          model.active = false;
          protocolAPIService.speakTTS("Timer ${model.name} has ended");
        }

        notifyListeners();
      });
      if (activeTimers.isEmpty) {
        debugPrint("All timers inactive, disabling singleton timer");
        singletonTimer.cancel();
        singletonTimerActivated = false;
      }
    });
  }

  void _startTimer(TimerModel model, int totalSeconds, bool _speakInMinutes) {
    model.speakInMinutes = _speakInMinutes;
    model.timeLeft = totalSeconds;
    model.active = true;
    print("Setting timer for $totalSeconds seconds");
    if (!singletonTimerActivated) {
      activateSingletonTimer();
    }
  }
}
