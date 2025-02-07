import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:ascenscia/app/app_constants.dart';
import 'package:ascenscia/app/data/models/timer_model.dart';
import 'package:ascenscia/app/modules/experiment/state/timer_state.dart';
import 'package:ascenscia/app/services/audio_service.dart';
import 'package:ascenscia/app/services/protocol_service.dart';

import 'package:ascenscia/main.dart';
import 'package:flutter/foundation.dart';
import 'package:get/utils.dart';
import 'package:get_storage/get_storage.dart';
import 'package:sprintf/sprintf.dart';

class TimerController extends ChangeNotifier {
  late RestorableTimerState timerState;
  ProtocolAPIService protocolAPIService = getIt<ProtocolAPIService>();
  AudioService audioService = getIt<AudioService>();
  DateTime? lostMicrophoneAt;
  DateTime? gainedMicrophoneAt;
  late Timer singletonTimer;
  bool singletonTimerActivated = false;
  final audioSession = GetStorage('AudioSession');

  TimerController(RestorableTimerState _state) {
    this.timerState = _state;
    protocolAPIService.latchTimerController(this);
    audioSession.listenKey(
        'hasMicrophoneAccess', (v) => _onMicrophoneAccessChanged(v));
  }

  void _onMicrophoneAccessChanged(bool hasMicrophoneAccess) {
    print(
        "[Timer Controller] Microphone access available: $hasMicrophoneAccess");
    var activeTimers = timerState.value.timers.where((t) => t.active);
    if (hasMicrophoneAccess && activeTimers.length > 0) {
      print('[Timer Controller] Audio Loss Cycle ENDED during Active Timers..');
      DateTime gainedMicrophoneAt = DateTime.timestamp();
      String? lostMicrophoneAtString = audioSession.read('lostMicrophoneAt');

      if (lostMicrophoneAtString != null) {
        DateTime lostMicrophoneAt = DateTime.parse(lostMicrophoneAtString);
        print(
            "[Timer Controller] Audio Loss cycle detected: \n lostMicrophoneAt: $lostMicrophoneAt gainedMicrophoneAt: $gainedMicrophoneAt ");
        activeTimers.forEach((model) {
          print("Old Timer value: ${model.timeLeft}");
          model.timeLeft = calculateTimeBetweenMicrophoneAccess(
              lostMicrophoneAt, gainedMicrophoneAt, model.timeLeft);
          print("New Timer value: ${model.timeLeft}");
        });
        print(
            "[Timer Controller] All Timers adjusted, removing audio cycle data..");
        audioSession.remove('lostMicrophoneAt');
        audioSession.remove('gainedMicrophoneAt');
      }
    } else if (!hasMicrophoneAccess && activeTimers.length > 0) {
      print(
          '[Timer Controller] Audio Loss Cycle started during Active Timers..');
      DateTime lostMicrophoneAt = DateTime.timestamp();
      audioSession.write(
          'lostMicrophoneAt', lostMicrophoneAt.toIso8601String());
    } else if (hasMicrophoneAccess && activeTimers.length == 0) {
      print(
          '[Timer Controller] Audio Loss Cycle ended with no affected timers, removing cycle data..');
      audioSession.remove('lostMicrophoneAt');
      audioSession.remove('gainedMicrophoneAt');
    }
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
      // Check if the name starts with "Timer" and remove it
      String modelName = model.name.startsWith("Timer")
          ? model.name.replaceFirst("Timer", "").trim()
          : model.name;

      if (model.timeLeft > 3610) {
        concat += sprintf(AppConstants.timer_update_hours[currentTTSLanguage]!,
            [modelName, ...model.getHoursMinutesAndSeconds()]);
      } else {
        concat += sprintf(AppConstants.timer_update[currentTTSLanguage]!,
            [modelName, ...model.getMinutesAndSeconds()]);
      }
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
        model.name = "";
      }
      return model;
    }).toList();

    timerState.value.timers = updatedModels;
    notifyListeners();
  }

  bool setTimer(int? hours, int? minutes, int seconds, [String? name]) {
    debugPrint("setTimer: $hours $minutes $seconds");
    if (hours != null) seconds += hours * 3600;
    if (minutes != null) seconds += minutes * 60;

    TimerModel? timerModel = timerState.value.timers
        .firstWhereOrNull((model) => model.timeLeft == 0);
    if (timerModel == null) {
      return false;
    }

    if (name == null) {
      timerModel.name = timerModel.index.toString();
    } else {
      if (name == "") {
        timerModel.name = timerModel.index.toString();
      } else {
        timerModel.name = name;
      }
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
          if (model.name.startsWith("Timer")) {
            protocolAPIService.speakTTS("${model.name} has ended");
          } else {
            protocolAPIService.speakTTS("Timer ${model.name} has ended");
          }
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

  int levenshtein(String s1, String s2) {
    int len1 = s1.length;
    int len2 = s2.length;
    // Create a 2D list for storing distances
    List<List<int>> dp = List.generate(
      len1 + 1,
      (_) => List<int>.filled(len2 + 1, 0),
    );
    // Initialize the base cases
    for (int i = 0; i <= len1; i++) {
      dp[i][0] = i;
    }
    for (int j = 0; j <= len2; j++) {
      dp[0][j] = j;
    }
    // Fill the table
    for (int i = 1; i <= len1; i++) {
      for (int j = 1; j <= len2; j++) {
        if (s1[i - 1] == s2[j - 1]) {
          dp[i][j] = dp[i - 1][j - 1]; // No cost for matching characters
        } else {
          dp[i][j] = 1 +
              [
                dp[i - 1][j], // Deletion
                dp[i][j - 1], // Insertion
                dp[i - 1][j - 1], // Substitution
              ].reduce((a, b) => a < b ? a : b); // Take the minimum
        }
      }
    }
    return dp[len1][len2];
  }

  double calculateSimilarity(String s1, String s2) {
    int len1 = s1.length;
    int len2 = s2.length;
    int maxLen = len1 > len2 ? len1 : len2;
    if (maxLen == 0)
      return 100.0; // Handle edge case where both strings are empty
    int distance = levenshtein(s1, s2);
    return ((1 - (distance / maxLen)) * 100).clamp(0.0, 100.0);
  }

  String findClosestMatch(String input, List<String> candidates) {
    String closestMatch = "";
    double highestSimilarity = 0;
    double treshold = 70.0;

    for (String candidate in candidates) {
      double similarity =
          calculateSimilarity(input.toLowerCase(), candidate.toLowerCase());
      if (similarity > highestSimilarity) {
        highestSimilarity = similarity;
        closestMatch = candidate;
      }
    }

    if (highestSimilarity >= treshold) {
      debugPrint("high enough!");
      print(closestMatch);
      return closestMatch;
    } else {
      debugPrint("not high enough");
      return "failed";
    }
  }

  String cancelTimerByName(String inputName, List<TimerModel> timers) {
    List<String> activeTimerNames = timerState.value.timers
        .where((timer) => timer.active)
        .map((timer) => timer.name)
        .toList();
    String closestMatch = findClosestMatch(inputName, activeTimerNames);
    return closestMatch;
  }

  int calculateTimeBetweenMicrophoneAccess(
      DateTime lostMicrophoneAt, DateTime regainedMicrophoneAt, int timeLeft) {
    Duration elapsedDuration =
        lostMicrophoneAt.difference(regainedMicrophoneAt);
    int elapsedSeconds = elapsedDuration.inSeconds.abs();
    print(
        "[Timer Controller] Difference between lost and gained: ${elapsedSeconds.toString()}");
    int remainingTime = timeLeft - elapsedSeconds;
    return remainingTime;
  }
}
