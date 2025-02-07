import 'package:ascenscia/app/app_enum.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get_storage/get_storage.dart';
import 'package:googleapis/drive/v2.dart';

class AudioFile extends ChangeNotifier {
  int _currentPlaybackTime = 0;
  double _percentageProgress = 0.0;
  int _duration = 0;
  PlaybackState _state = PlaybackState.ready;

  int get currentPlaybackTime => _currentPlaybackTime;
  set currentPlaybackTime(int value) {
    if (_currentPlaybackTime != value) {
      _currentPlaybackTime = value;
      percentageProgress = (currentPlaybackTime / duration);
    }
  }

  double get percentageProgress => _percentageProgress;
  set percentageProgress(double value) {
    if (_percentageProgress != value) {
      _percentageProgress = value;
      notifyListeners();
    }
  }

  int get duration => _duration;
  set duration(int value) {
    if (_duration != value) {
      _duration = value;
      notifyListeners();
    }
  }

  PlaybackState get state => _state;
  set state(PlaybackState value) {
    if (_state != value) {
      _state = value;
      notifyListeners();
    }
  }
}

class AudioService {
  static const audioChannel = const MethodChannel('ascenscia.api/audio');
  AudioFile currentAudio = AudioFile();
  bool _hasMicrophoneAccess = true;
  GetStorage box = GetStorage('AudioSession');
  bool get hasMicrophoneAccess => _hasMicrophoneAccess;

  set hasMicrophoneAccess(bool value) {
    if (_hasMicrophoneAccess != value) {
      _hasMicrophoneAccess = value;
      box.write('hasMicrophoneAccess', value);
      DateTime currentTime = DateTime.timestamp();
      box.write(value ? 'gainedMicrophoneAt' : 'lostMicrophoneAt',
          currentTime.toIso8601String());
    }
  }

  AudioService() {
    audioChannel.setMethodCallHandler(audioPlayerCallback);
  }
  Future<dynamic> audioPlayerCallback(MethodCall methodCall) async {
    switch (methodCall.method) {
      case "noteTimestamp":
        currentAudio.currentPlaybackTime = methodCall.arguments;
        break;
      case "audioFinished":
        debugPrint('audio finshed');
        currentAudio.currentPlaybackTime = 0;
        currentAudio.state = PlaybackState.ready;
        break;
      case "hasMicrophoneAccess":
        hasMicrophoneAccess = methodCall.arguments as bool;
      //@TODO: Figure out a clean way to access the Timer Logic
      //Add timestamp for when access = false, when access = true -> Add the difference
      default:
        throw "Uncaught AudioPlayer MethodChannel method in flutter";
    }
    return;
  }

  Future<int> assignAudioForPlayback(String absolutePath) async {
    if (currentAudio.state != PlaybackState.playing) {
      int audioDuration =
          await audioChannel.invokeMethod("loadAudio", absolutePath);
      currentAudio.state = PlaybackState.loaded;
      currentAudio.currentPlaybackTime = 0;
      currentAudio.duration = audioDuration;
      return audioDuration;
    } else {
      print("[Audio Service] Deallocating previous media..");
      stopAssignedAudio();
      return assignAudioForPlayback(absolutePath);
    }
  }

  Future<int> assignAssetAudioForPlayback(String fileName) async {
    if (currentAudio.state != PlaybackState.playing) {
      int audioDuration =
          await audioChannel.invokeMethod("loadAssetAudio", fileName);
      currentAudio.state = PlaybackState.loaded;
      currentAudio.currentPlaybackTime = 0;
      currentAudio.duration = audioDuration;
      return audioDuration;
    } else {
      print("[Audio Service] Deallocating previous media..");
      stopAssignedAudio();
      return assignAudioForPlayback(fileName);
    }
  }

  Future<void> playAssignedAudio() async {
    currentAudio.state = PlaybackState.playing;
    audioChannel.invokeMethod("playAudio");
  }

  Future<void> stopAssignedAudio() async {
    currentAudio.currentPlaybackTime = 0;
    currentAudio.state = PlaybackState.stopped;
    audioChannel.invokeMethod("stopAudio");
  }

  Future<void> pauseAssignedAudio() async {
    currentAudio.state = PlaybackState.paused;
    audioChannel.invokeMethod("pauseAudio");
  }

  void addListener(void Function() _listener) {
    currentAudio.addListener(_listener);
  }

  void removeListener(void Function() _listener) {
    currentAudio.removeListener(_listener);
  }
}
