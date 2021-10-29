import 'dart:io';

import 'package:dio/dio.dart';
import 'package:elementa/app/app_config.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:get/get.dart' hide Response;
import 'package:firebase_storage/firebase_storage.dart' as firebase_storage;
import 'package:google_speech/generated/google/protobuf/timestamp.pb.dart';

class NetworkService extends GetxService {
  var settingsService = Get.put(SettingsService());
  firebase_storage.FirebaseStorage storage =
      firebase_storage.FirebaseStorage.instance;
  Dio _dio = Dio(BaseOptions(
    baseUrl: AppConfig.rootUrl,
  ));

  NetworkService() {
    _dio.interceptors.add(
        InterceptorsWrapper(onRequest: (RequestOptions options, handler) async {
      if (settingsService.currentSettings.accessToken != "empty")
        options.headers.addAll(
            {'Authorization': settingsService.currentSettings.accessToken});
      handler.next(options);
    }));
  }
  Future<void> uploadFile(String filePath, String transcript) async {
    print("[Network Service] Uploading audio data to ELEMENTA storage");
    File file = File(filePath);
    String filename = Timestamp.create().toString();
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
          .ref('audioLogs/' + filename)
          .putFile(file, metadata);
    } on firebase_storage.FirebaseException catch (e) {
      print(e.toString());
    }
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
    return await _dio.get(url,
        queryParameters: query, options: Options(headers: headers));
  }

  Future<Response> delete(url, {headers, query}) async {
    return await _dio.delete(url,
        queryParameters: query, options: Options(headers: headers));
  }
}
