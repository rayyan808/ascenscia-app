import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:elementa/app/prisma/activitySchema.dart';
import 'package:elementa/app/prisma/timelineSchema.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:firebase_storage/firebase_storage.dart' as firebase_storage;
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import '/app/app_config.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:mongo_dart/mongo_dart.dart';

class ElementaService extends GetxService {
  firebase_storage.FirebaseStorage? storage;
  FirebaseAnalytics? analytics;
  DbCollection? activityCollection;
  DbCollection? userCollection;

  @override
  void onInit() {
    super.onInit();
    iniFirebase();
    iniMongo();
  }

  void iniMongo() async {
    var db = await Db.create(
        "mongodb+srv://elementa69:elementa69@serverlessinstance0.mj7ib.mongodb.net/test");
    await db.open();
    activityCollection = db.collection("Activities");
    userCollection = db.collection("userCollection");
    if (userCollection == null) throw "User Collection Null!";
    if (activityCollection == null) throw "Activity Collection Null!";
    print(userCollection?.find().toList());
  }

  void iniFirebase() {
    storage = firebase_storage.FirebaseStorage.instance;
    analytics = FirebaseAnalytics.instance;
  }

  void uploadActivity(ActivitySchema activity) async {
    await activityCollection?.insert(activity.toJson());
  }

  void createEvent(String eventName, Map<String, dynamic> params) {
    print(" $eventName  | $params");
    analytics?.logEvent(name: eventName, parameters: params);
  }

  Future<void> uploadNoteAudio(String filePath, String transcript) async {
    SettingsService settingsService = Get.find();
    if (settingsService.getDataPrivacy() ||
        settingsService.getElementaUsername() == "username") return;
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

  Future<void> uploadRatingFeedback(
      String str, String rating, String folder) async {
    SettingsService settingsService = Get.find();
    try {
      await firebase_storage.FirebaseStorage.instance
          .ref('$folder/${settingsService.getElementaUsername()}.txt')
          .putString(str + rating,
              format: firebase_storage.PutStringFormat.raw);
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
