import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:elementa/app/services/settings_service.dart';
import 'package:firebase_storage/firebase_storage.dart' as firebase_storage;
import 'package:get/get.dart';
import 'package:googleapis/cloudsearch/v1.dart';
import 'package:path_provider/path_provider.dart';
import 'package:elementa/app/app_config.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

class ElementaService extends GetxService {
  firebase_storage.FirebaseStorage? storage;
  FirebaseAnalytics? analytics;
  @override
  void onInit() {
    super.onInit();
    iniFirebase();
  }
  void iniFirebase() {
      storage = firebase_storage.FirebaseStorage.instance;
      analytics = FirebaseAnalytics.instance;
  }
  void createEvent(String eventName, Map<String, dynamic> params){
    print(" $eventName  | $params");
    analytics?.logEvent(name: eventName, parameters: params);
  }
  Future<void> uploadNoteAudio(String filePath, String transcript) async {
  SettingsService settingsService = Get.find();
    if(settingsService.getDataPrivacy() || settingsService.getElementaUsername() == "username") return;
    print("[Network Service] Uploading audio data to ELEMENTA storage:  " +
        filePath);
    final Directory? directory = Platform.isAndroid
        ? await getExternalStorageDirectory()
        : await getApplicationDocumentsDirectory();

    var _documentsPath = directory!.path;
    var filename =
        filePath.substring(filePath.lastIndexOf(Platform.pathSeparator));
    var absolutePath = _documentsPath + Platform.pathSeparator + filename;
    File file = File(absolutePath);
    if (file.existsSync()) {
      String filename = getRandString(64) + ".wav";
      // Create your custom metadata.
      firebase_storage.SettableMetadata metadata =
          firebase_storage.SettableMetadata(
        cacheControl: 'max-age=60',
        customMetadata: <String, String>{
          'transcript': transcript,
          'research': AppConfig.researchField,
        },
      );

      try {
        await firebase_storage.FirebaseStorage.instance
            .ref(filename)
            .putFile(file, metadata);
      } on firebase_storage.FirebaseException catch (e) {
        print(e.toString());
      } catch (e) {
        print(e.toString());
      }
    } else {
      print("The File doesn't exist. (incorrect URL?)");
    }
  }

  Future<void> uploadString(String str, String folder) async {
  String date = DateTime.now().toString();
  SettingsService settingsService = Get.find();
    try {
      await firebase_storage.FirebaseStorage.instance
          .ref('$folder/${date}.txt')
          .putString(str, format: firebase_storage.PutStringFormat.raw);
    } catch (e) {
        print("[Elementa Service] Error whilst uploading String Data to $folder");
    }
  }

  Future<void> uploadRatingFeedback(String str, String rating, String folder) async {
    SettingsService settingsService = Get.find();
    try {
      await firebase_storage.FirebaseStorage.instance
          .ref('$folder/${settingsService.getElementaUsername()}.txt')
          .putString(str + rating, format: firebase_storage.PutStringFormat.raw);
    } catch (e) {
      print("[Elementa Service] Error whilst uploading String Data to $folder");
    }
  }

  String getRandString(int len) {
    var random = Random.secure();
    var values = List<int>.generate(len, (i) => random.nextInt(255));
    return base64UrlEncode(values);
  }

}