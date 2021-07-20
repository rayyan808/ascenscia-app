library audio_cutter;

import 'dart:io';
import 'dart:async';
import 'package:flutter_sound/public/util/flutter_sound_helper.dart';
import 'package:path_provider/path_provider.dart';

FlutterSoundHelper flutterSoundHelper = FlutterSoundHelper();

class AudioCutter {
  //cut recorder
  Future<String> cutRecorder(String path, double length) async {
    print('FS:---> cutRecorder ');
    String r;
    r = await _cutRecorder(path, length);
    print('FS:<--- cutRecorder ');
    return r;
  }

  Future<String> _cutRecorder(String path, double length) async {
    print('FS:---> cutRecorder ');
    try {
      var tempDir = await getTemporaryDirectory();
      var fout = File('${tempDir.path}/elemtna.flac');
      var temp = fout.path;
      var f = File(path);
      await f.copy(temp);
      await f.delete();
      var rv = await flutterSoundHelper.executeFFmpegWithArguments([
        '-i',
        temp,
        '-t',
        '$length',
        '-c',
        'copy',
        path,
      ]);
    } on Exception catch (e) {
      print(e);
    }
    print('FS:<--- cutRecorder');
    return path;
  }
}
