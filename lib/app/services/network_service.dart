import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:elementa/app/app_config.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:get/get.dart' hide Response;
import 'package:firebase_storage/firebase_storage.dart' as firebase_storage;
import 'package:path_provider/path_provider.dart';

class NetworkService extends GetxService {
  SettingsService settingsService = Get.find<SettingsService>();
  firebase_storage.FirebaseStorage storage =
      firebase_storage.FirebaseStorage.instance;
  Dio _dio = Dio(BaseOptions(
    baseUrl: AppConfig.rootUrl,
  ));

  NetworkService() {
    _dio.interceptors.add(
        InterceptorsWrapper(onRequest: (RequestOptions options, handler) async {
      if (settingsService.currentSettings.accessToken != "empty"){ 
        print("[NETWORK SERVICE] Requesting with accessToken ${settingsService.currentSettings.accessToken}");
        options.headers.addAll({'Authorization': settingsService.currentSettings.accessToken}); }
        print("[NETWORK SERVICE] Attaching Header >>  'Content-Type' : 'application/json; charset=utf-8' << ");
        options.headers.addAll({'Content-Type' : 'application/json; charset=utf-8'});
      handler.next(options);
    }));
  }
  Future<void> uploadFile(String filePath, String transcript) async {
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
      print("Saving on-cloud with filename: " + filename);
      // Create your custom metadata.
      firebase_storage.SettableMetadata metadata =
          firebase_storage.SettableMetadata(
        cacheControl: 'max-age=60',
        customMetadata: <String, String>{
          'transcript': transcript,
        },
      );

      try {
        await firebase_storage.FirebaseStorage.instance
            .ref(filename)
            .putFile(file, metadata);
      } on firebase_storage.FirebaseException catch (e) {
        print(e.toString());
      }
    } else {
      print("The File doesn't exist. (incorrect URL?)");
    }
  }

  String getRandString(int len) {
    var random = Random.secure();
    var values = List<int>.generate(len, (i) => random.nextInt(255));
    return base64UrlEncode(values);
  }

  Future<Response> post(url, {body, headers, query}) async {
    return await _dio.post(url,
        data: body, queryParameters: query, options: Options(headers: headers));
  }

  Future<Response> put(url, {body, headers, query}) async {
    return await _dio.put(url,
        data: body, queryParameters: query, options: Options(headers: headers));
  }

  Future<Response> get(url, {headers, query}) async {
    print("[NETWORK SERVICE] Requesting $url with headers: [$headers] and query: [$query]");
  
    return await _dio.get(url,
        queryParameters: query, options: Options(headers: headers));
  }

  Future<Response> delete(url, {headers, query}) async {
    return await _dio.delete(url,
        queryParameters: query, options: Options(headers: headers));
  }
}
