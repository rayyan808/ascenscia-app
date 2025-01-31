import 'package:ascenscia/app/app_enum.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
  MicInput currentMicInput = MicInput.normal;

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
      case "currentSink":
        int deviceType = methodCall.arguments as int;
        print(
            "Flutter got currentSink ${AudioDeviceType.fromValue(deviceType).name}");
      case "currentSource":
        int deviceType = methodCall.arguments as int;
        print(
            "Flutter got currentSource ${AudioDeviceType.fromValue(deviceType).name}");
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

enum AudioDeviceType {
  unknown(0),
  builtInEarpiece(1),
  builtInSpeaker(2),
  wiredHeadset(3),
  wiredHeadphones(4),
  bluetoothSco(7),
  bluetoothA2dp(8),
  hdmi(9),
  usbPeripheral(10),
  usbAccessory(11),
  dock(12),
  fm(13),
  builtInMic(15),
  fmTuner(16),
  tvTuner(17),
  telephony(18),
  auxLine(19),
  ip(20),
  bus(21),
  usbHeadset(22),
  hearingAid(23);

  final int value;
  const AudioDeviceType(this.value);

  static AudioDeviceType fromValue(int value) {
    return AudioDeviceType.values.firstWhere(
      (audioDeviceType) => audioDeviceType.value == value,
      orElse: () => AudioDeviceType.unknown,
    );
  }
}
