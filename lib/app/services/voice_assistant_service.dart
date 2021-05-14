import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:google_speech/google_speech.dart';
import 'package:path_provider/path_provider.dart';
import 'package:get/get_state_manager/get_state_manager.dart';
import 'package:picovoice/picovoice_manager.dart';

class VoiceAssistantService extends GetxService {
  PicovoiceManager _picovoiceManager;
  FlutterTts flutterTts;
  String wakeWordFile;
  String intentFile;

  Future<String> _extractDemoContextPN() async {
    // file to extract
    String platform = Platform.isAndroid ? "android" : "ios";
    String filePath = "assets/models/wakeword-$platform.ppn";
    // extraction destination
    String resourceDirectory = (await getApplicationDocumentsDirectory()).path;
    String outputPath = '$resourceDirectory/$filePath';
    File outputFile = new File(outputPath);

    ByteData data = await rootBundle.load(filePath);
    final buffer = data.buffer;

    await outputFile.create(recursive: true);
    await outputFile.writeAsBytes(
        buffer.asUint8List(data.offsetInBytes, data.lengthInBytes));
    return outputPath;
  }

  Future<String> _extractDemoContext() async {
    // file to extract
    String platform = Platform.isAndroid ? "android" : "ios";
    String filePath = "assets/models/intent-$platform.rhn";

    // extraction destination
    String resourceDirectory = (await getApplicationDocumentsDirectory()).path;
    String outputPath = '$resourceDirectory/$filePath';
    File outputFile = new File(outputPath);

    ByteData data = await rootBundle.load(filePath);
    final buffer = data.buffer;

    await outputFile.create(recursive: true);
    await outputFile.writeAsBytes(
        buffer.asUint8List(data.offsetInBytes, data.lengthInBytes));
    return outputPath;
  }

  Future<void> copyFiles() async {
    wakeWordFile = await _extractDemoContextPN();
    intentFile = await _extractDemoContext();
  }

  void pauseAssistant() {
    _picovoiceManager?.pause();
  }

  void resumeAssistant() {
    _picovoiceManager?.resume();
  }

  void resetAssistant() {
    _picovoiceManager?.reset();
  }

  void startAssistant(_wakeWordCallback, _inferenceCallback) async {
    await copyFiles();
    _picovoiceManager = await PicovoiceManager.create(
        wakeWordFile, _wakeWordCallback, intentFile, _inferenceCallback,
        porcupineSensitivity: 0.8, errorCallback: (error) {
      print(error.message);
    });
    await _picovoiceManager?.start();

    //init sppech to text
    flutterTts = FlutterTts();
    flutterTts?.setVoice({"name": "Martha", "locale": "en-GB"});
    await flutterTts
        ?.setIosAudioCategory(IosTextToSpeechAudioCategory.playAndRecord, [
      IosTextToSpeechAudioCategoryOptions.allowBluetooth,
      IosTextToSpeechAudioCategoryOptions.allowBluetoothA2DP,
      IosTextToSpeechAudioCategoryOptions.mixWithOthers,
      IosTextToSpeechAudioCategoryOptions.defaultToSpeaker
    ]);
    flutterTts?.awaitSpeakCompletion(true);
    flutterTts?.setSharedInstance(true);
    if (Platform.isIOS) flutterTts?.setSpeechRate(0.5);
    flutterTts?.setVolume(1.0);
  }

  void stop() {
    _picovoiceManager?.stop();
    _picovoiceManager?.delete();
  }

  Future<void> speak(String s) async {
    await flutterTts?.speak(s);
  }

  Future<List<int>> _getAudioContent(String path) async {
    return File(path).readAsBytesSync().toList();
  }

  Future<String> speechToText(String path) async {
    final serviceAccount = ServiceAccount.fromString(
        '${(await rootBundle.loadString('assets/elementa-d5d50-bb8f3755618b.json'))}');
    final speechToText = SpeechToText.viaServiceAccount(serviceAccount);
    final config = RecognitionConfig(
        encoding: AudioEncoding.FLAC,
        model: RecognitionModel.basic,
        enableAutomaticPunctuation: true,
        sampleRateHertz: 16000,
        languageCode: 'en-US');
    final audio = await _getAudioContent(path);
    final response = await speechToText.recognize(config, audio);
    // response.results.removeLast();
    return response.results
        .map((e) => e.alternatives.first.transcript)
        .join('\n');
  }

  reInitializeAudioSession() async {
    flutterTts?.setVolume(1.0);
    await flutterTts
        ?.setIosAudioCategory(IosTextToSpeechAudioCategory.playAndRecord, [
      IosTextToSpeechAudioCategoryOptions.allowBluetooth,
      IosTextToSpeechAudioCategoryOptions.allowBluetoothA2DP,
      IosTextToSpeechAudioCategoryOptions.mixWithOthers,
      IosTextToSpeechAudioCategoryOptions.defaultToSpeaker
    ]);
  }
}
