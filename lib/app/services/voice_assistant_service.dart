import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:get/get_state_manager/get_state_manager.dart';
import 'package:picovoice/picovoice_manager.dart';
import 'package:http_parser/http_parser.dart';
import 'package:http/http.dart' as http;
/* =============================== DOCUMENTATION ==================================================================
Conversion from Text-to-Speech is done via Flutter TTS
Conversion from Speech Audio File to a list of bytes is done locally
Conversion from Byte List to Text is done via Google Speech-to-Text Interface
*/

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
  /* Extract the Intent Model .rhn file from assets into app local dir
  Load the extracted model into a data buffer
  */
  Future<String> _extractDemoContext() async {
    // file to extract
    String platform = Platform.isAndroid ? "android" : "ios";
    String inputFilePath = "assets/models/intent-$platform.rhn";

    // extraction destination
    String resourceDirectory = (await getApplicationDocumentsDirectory()).path;
    String outputPath = '$resourceDirectory/$inputFilePath';
    File outputFile = new File(outputPath);
    /* Load the input file into a data buffer */
    ByteData data = await rootBundle.load(inputFilePath);
    final buffer = data.buffer;
   /* Write the data buffer to the designated outputFile */
    await outputFile.create(recursive: true);
    await outputFile.writeAsBytes(
        buffer.asUint8List(data.offsetInBytes, data.lengthInBytes));
    return outputPath;
  }
  /* Initialize the Wake Word Model and the Intent Model*/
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
  /* Replace this with */
  //@TODO: Replace/Remove startAssistant
  void startAssistant(_wakeWordCallback, _inferenceCallback) async {
    await copyFiles();
    _picovoiceManager = await PicovoiceManager.create(
        wakeWordFile, _wakeWordCallback, intentFile, _inferenceCallback,
        porcupineSensitivity: 0.8, errorCallback: (error) {
      print(error.message);
    });
    await _picovoiceManager?.start();

    /* Instantiate Flutter Text-to-Speech Provider */
    flutterTts = FlutterTts();
    flutterTts?.setVoice({"name": "Martha", "locale": "en-GB"});
    /* According to FlutterTTS docs, this is iOS only async call*/
    await flutterTts
        ?.setIosAudioCategory(IosTextToSpeechAudioCategory.playAndRecord, [
      IosTextToSpeechAudioCategoryOptions.allowBluetooth,
      IosTextToSpeechAudioCategoryOptions.allowBluetoothA2DP,
      IosTextToSpeechAudioCategoryOptions.mixWithOthers,
      IosTextToSpeechAudioCategoryOptions.defaultToSpeaker
    ]);
    flutterTts?.awaitSpeakCompletion(true);
    flutterTts?.setSharedInstance(true);
    if (Platform.isIOS) flutterTts?.setSpeechRate(0.5); //iOS only
    flutterTts?.setVolume(1.0);
  }

  void stop() {
    _picovoiceManager?.stop();
    _picovoiceManager?.delete();
  }
  /* Given a string of inputs, vocalize the string via Flutter TTS*/
  Future<void> speak(String s) async {
    await flutterTts?.speak(s);
  }
  /* Convert a given Audio File? into a List of Bytes SYNCRHONOUSLY 
  @TODO: Remove Async property?*/
  Future<List<int>> _getAudioContent(String path) async {
    return File(path).readAsBytesSync().toList();
  }
  /* Convert a provided path to WAV audio file
  Utilizes ELEMENTA ASR Library via Heroku-Flask API Call*/
  Future<String> speechToText(String pathToAudioFile) async {
    final audioFile = await _getAudioContent(pathToAudioFile);
    final response = await sendAudioFile(audioFile);
    /* Map each element of results to the transcript value and seperate with a new line.
    i.e Print each audio interperted word per line*/
    return response;
  }
  Future<String> sendAudioFile(List byteArray) async {
    var debug = 'http://127.0.0.1:5000/wrapper/v1/file';
    var production = 'https://elementa-backend-staging.herokuapp.com/wrapper/v1/file';
    var postUri = Uri.parse(production);
    var request = new http.MultipartRequest("POST", postUri);
    request.fields['user'] = 'blah';
    request.files.add(new http.MultipartFile.fromBytes('file', await byteArray, contentType: new MediaType('audio', 'wav')));
    var response = await request.send();
    final response2 = await response.stream.bytesToString();
    print(response2);
    return response2;

  }
  /* Convert a provided path to (FLAC) audio file
  Utilizes Google Speech-to-Text Provider 
  Future<String> speechToTextOld(String path) async {
    final serviceAccount = ServiceAccount.fromString(
        '${(await rootBundle.loadString('assets/elementa-d5d50-bb8f3755618b.json'))}');
    /* Google Speech-to-Text Interface */
    final speechToText = SpeechToText.viaServiceAccount(serviceAccount);
    final config = RecognitionConfig(
        encoding: AudioEncoding.FLAC,
        model: RecognitionModel.basic,
        enableAutomaticPunctuation: true,
        sampleRateHertz: 16000,
        languageCode: 'en-US');
    /* Parse the provided audio file as a list of bytes*/
    final audio = await _getAudioContent(path);
    /* Parse the result of Google Speech-to-Text into response*/
    final response = await speechToText.recognize(config, audio);
    // response.results.removeLast();
    /* Map each element of results to the transcript value and seperate with a new line.
    i.e Print each audio interperted word per line*/
    return response.results
        .map((e) => e.alternatives.first.transcript)
        .join('\n');
  }*/
  /* Re-ini */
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
