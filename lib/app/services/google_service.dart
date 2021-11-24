import 'dart:convert';

import 'package:elementa/app/app_api_url.dart';
import 'package:elementa/app/services/network_service.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:googleapis/appengine/v1.dart';
import 'package:http/io_client.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'package:googleapis/drive/v3.dart';

class GoogleService extends GetxService {
GoogleSignIn _googleSignIn = GoogleSignIn(clientId: '800223213229-qtpp6t5gbr5poidhv8iud90330i0e608.apps.googleusercontent.com', scopes: <String>['email','https://www.googleapis.com/auth/drive'],);
NetworkService networkService = Get.find<NetworkService>(); 
SettingsService settingsService = Get.find();
GoogleSignInAccount? user;
                        /*========================== Google Authentication ===============================*/
 Future<bool> signInWithGoogle() async {
    GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
    GoogleSignInAuthentication? googleAuth = await googleUser?.authentication;
    if(googleAuth?.accessToken != null){
      settingsService.currentSettings.accessToken = googleAuth?.accessToken as String;
      settingsService.setCredentials(googleAuth?.accessToken as String, GoogleApi.rootUrl);
      settingsService.saveSettings();
      print("Google Sign-In success! Credentials {userName: ${googleUser?.displayName} accessToken: ${googleAuth?.accessToken}");
      return true;
    } else {
      print("Error during Google Sign-In, credentials {userName: ${googleUser?.displayName} accessToken: ${googleAuth?.accessToken}");
      return false;
    }

  }
  /*=================================== XML TEMPLATED EXPERIMENT PARSER ===========================*/
Future<void> getExperiments() async {
  //Future<Response> get(url, {headers, query}) async {
  Future<dynamic> rawResult = networkService.get(Uri.parse('https://www.googleapis.com/drive/v3/files'));
  rawResult.then((response) => {
    if (response.statusCode != 200) {
      print("[GOOGLE SERVICE] Response Code: ${response.statusCode}"),
      print("[GOOGLE SERVICE] Response Body: ${response.statusCode}"),
    } else {
     // Map<String, dynamic> data = json.decode(response.body),
      //final String? namedContact = _pickFirstNamedContact(data)
    }
   });
  }
}