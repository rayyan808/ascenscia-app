import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:dio/adapter.dart';
import 'package:dio/dio.dart' as network;
import 'package:dio/dio.dart';
import 'package:elementa/app/app_api_url.dart';
import 'package:elementa/app/data/models/timeline_event_model.dart';
import 'package:elementa/app/prisma/activitySchema.dart';
import 'package:elementa/app/prisma/timelineEventSchema.dart';
import 'package:elementa/app/prisma/timelineSchema.dart';
import 'package:elementa/app/prisma/userSchema.dart';
import 'package:get/get.dart';
import 'package:sprintf/sprintf.dart';
import '/app/app_config.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

class ElementaService extends GetxService {
  FirebaseAnalytics? analytics;
  ActivitySchema? currentActivity;
  String? elementaToken;
  UserSchema? user;
  Dio? _dio = Dio(BaseOptions(
      baseUrl: AppConfig.elementaRootUrl,
      connectTimeout: 60 * 1000, // 60 seconds
      receiveTimeout: 60 * 1000 // 60 seconds
      ));
  @override
  void onInit() {
    super.onInit();
    iniFirebase();
    iniMongo();
    (_dio!.httpClientAdapter as DefaultHttpClientAdapter).onHttpClientCreate =
        (HttpClient client) {
      client.badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
      return client;
    };
    print("Created DIO for Elementa Service");
  }

  void iniMongo() async {
    currentActivity = new ActivitySchema(
        organization: "DUMMY",
        user_id: 'empty',
        timelines: [],
        complete: false,
        started_at: DateTime.now(),
        access_token: "",
        experiment_views: 0);
  }

  Future<network.Response> elementaLogin(
      String email, String organization, String password) async {
    Map<String, String> body = {
      "username": email,
      "password": password,
      "organization": organization
    };
    try {
      _dio!.options.headers.addAll({
        "Accept": "application/json",
        "Content-Type": 'application/json',
        "Access-Control-Allow-Origin": '*'
      });
      return await _dio!
          .post(ElementaApi.login, data: body, queryParameters: null);
    } catch (e) {
      if (e is DioError) {
        // The request was made and the server responded with a status code
        // that falls out of the range of 2xx and is also not 304.
        throw e;
      } else if (e is SocketException) {
        // Error was caught during SEND/RETRIEVE CYCLE of Setup + Request (Network)
        throw SocketException("Check your internet connection");
      } else {
        throw Exception("Error during validate: $e");
      }
    }
  }

  Future<bool> validate(
      String username, String organization, String accessToken) async {
    try {
      print("Adding dio headers..");
      _dio!.options.headers.addAll({
        //"Authorization": 'Bearer ' + elementaToken!,
        "Accept": "application/json",
        "Content-Type": 'application/json',
        "Access-Control-Allow-Origin": '*',
      });
      Map<String, String> body = {
        "username": username,
        "accessToken": accessToken,
        "organization": organization
      };
      print(ElementaApi.validateToken);
      var res = await _dio!.post(ElementaApi.validateToken, data: body);
      if (res.statusCode != 201) {
        throw "Login failed";
      }
      return true;
    } catch (e) {
      if (e is DioError) {
        print(e.response);
        // The request was made and the server responded with a status code
        // that falls out of the range of 2xx and is also not 304.
        throw Exception("${e.message}");
      } else if (e is SocketException) {
        // Error was caught during SEND/RETRIEVE CYCLE of Setup + Request (Network)
        throw SocketException("Check your internet connection");
      } else {
        throw Exception("Error during validate: $e");
      }
    }
  }

  void iniFirebase() {
    analytics = FirebaseAnalytics.instance;
  }

  void initializeToken(String token) {
    this.elementaToken = token;
    this.currentActivity!.access_token = token;
  }

  void fillUserSchema(String username, String organization) async {
    try {
      _dio!.options.headers.addAll({
        "Authorization": 'Bearer ' + elementaToken!,
        "Accept": "application/json",
        "Content-Type": 'application/json',
        "Access-Control-Allow-Origin": '*',
      });
      print("[Elementa Service-setUser] Getting User Data Model..");
      var res = await _dio!.get(
          sprintf(ElementaApi.getUserByUsername, [organization, username]));
      print(res);
      print(res.data!);
      print("Parsing Data Model into Schema");
      var user = UserSchema.fromJson(res.data!);
      this.currentActivity!.user_id = user.id.$oid;
    } catch (e) {
      print(e);
    }
  }

  void addTimelineToActivity(List<TimelineEventModel> timeline) {
    TimelineSchema timelineSchema =
        new TimelineSchema(events: timeline.map((e) => f(e)).toList());
    currentActivity?.timelines.add(timelineSchema);
  }

  TimelineEventSchema f(TimelineEventModel e) {
    return new TimelineEventSchema(
        event: e.eventString, //@TODO: FIX 1974 TIMESTAMP
        //                         2022-12-12 14:48:07.000
        //  timestamp: DateTime.parse(e.timeStamp),
        type: e.eventType,
        timestamp: e.timeStamp);
  }

  void uploadActivity() async {
    //@TODO: Check if elementaToken is still valid, if it isn't then send user to elementa login and pass in the activity
    //Reauthorize and then send
    _dio!.options.headers.addAll({
      "Authorization": 'Bearer ' + elementaToken!,
      "Accept": "application/json",
      "Content-Type": 'application/json',
      "Access-Control-Allow-Origin": '*',
    });
    currentActivity?.organization = "DUMMY";
    currentActivity?.complete = true;
    currentActivity?.ended_at = DateTime.now();
    dynamic json = currentActivity!.spread();
    print("UPLOADING ACTIVITIY...\n $json");
    var res = await _dio!.post(ElementaApi.uploadActivity,
        data: currentActivity!.spread(), queryParameters: null);

    print("Elementa API responsed with code: ${res.statusCode}");
    print("Uploaded correctly: ${res.data}");

    currentActivity = new ActivitySchema(
        organization: "DUMMY",
        user_id: user!.id.$oid,
        timelines: [],
        complete: false,
        started_at: DateTime.now(),
        access_token: elementaToken!,
        experiment_views: 0);
  }

  void createEvent(String eventName, Map<String, dynamic> params) {
    print(" $eventName  | $params");
    analytics?.logEvent(name: eventName, parameters: params);
  }

  Future<void> uploadNoteAudio(String filePath, String transcript) async {
    throw "unimplemented"; /*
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
    }*/
  }

  Future<void> uploadString(String str, String folder) async {
    throw "unimplemented"; /*
    String date = DateTime.now().toString();
    SettingsService settingsService = Get.find();
    try {
      await firebase_storage.FirebaseStorage.instance
          .ref('$folder/${date}.txt')
          .putString(str, format: firebase_storage.PutStringFormat.raw);
    } catch (e) {
      print("[Elementa Service] Error whilst uploading String Data to $folder");
    }*/
  }

  Future<void> uploadRatingFeedback(
      String str, String rating, String folder) async {
    throw "unimplemented"; /*
    SettingsService settingsService = Get.find();
    try {
      await firebase_storage.FirebaseStorage.instance
          .ref('$folder/${settingsService.getElementaUsername()}.txt')
          .putString(str + rating,
              format: firebase_storage.PutStringFormat.raw);
    } catch (e) {
      print("[Elementa Service] Error whilst uploading String Data to $folder");
    }*/
  }

  String getRandString(int len) {
    var random = Random.secure();
    var values = List<int>.generate(len, (i) => random.nextInt(255));
    return base64UrlEncode(values);
  }

  void incrementExperimentViews() {
    print("incrementing exp views from ${currentActivity!.experiment_views}");
    currentActivity!.experiment_views++;
  }
}
