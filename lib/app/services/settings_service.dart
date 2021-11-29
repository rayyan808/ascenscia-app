import 'dart:io';

import 'package:elementa/app/app_config.dart';
import 'package:elementa/app/data/models/auth_model.dart';
import 'package:elementa/app/data/models/settings_model.dart';
import 'package:elementa/app/data/models/user_model.dart';
import 'package:get/get_state_manager/get_state_manager.dart';
import 'dart:convert';
import 'package:path_provider/path_provider.dart';
import 'package:get_storage/get_storage.dart';

class SettingsService extends GetxService {
  final box = GetStorage();
  late AuthModel currentUser = new AuthModel(
      token: "initial",
      user: UserModel(
          userID: 0, username: "", email: "", firstName: "", lastName: ""));

  late SettingsModel currentSettings = new SettingsModel(
      surveyVirgin: true, elementaUsername: "empty", accessToken: "empty", rootURL: "empty");

  SettingsModel loadSettings() {
    this.currentSettings.accessToken =
        box.read('accessToken') != null ? box.read('accessToken') : "empty";
    this.currentSettings.elementaUsername =
        box.read('elementaUsername') != null ? box.read('elementaUsername') : "empty";
    this.currentSettings.rootURL =
        box.read('rootURL') != null ? box.read('rootURL') : "empty";
    this.currentSettings.surveyVirgin = box.read('surveyVirgin') ?? true;

    print("Loaded: " +
        this.currentSettings.elementaUsername +
        "| " +
        this.currentSettings.accessToken +
        "| " +
        this.currentSettings.surveyVirgin.toString() +
        " | " +
        this.currentSettings.rootURL);
    return this.currentSettings;
  }

  void makeAdmin() {
    this.currentSettings.admin = true;
  }
  void setAPI(String apiName){
    this.currentSettings.currentAPI = "apiName";
    box.write('currentAPI', apiName).then((_) => {
      print("New API value saved: $apiName")
    });
  }
  Future<String> getAPI() async {
    return box.read('currentAPI') as String;
  }
  Future<void> saveSettings() async {
    print("Saving: " +
        this.currentSettings.accessToken +
        "| " +
        this.currentSettings.surveyVirgin.toString() +
        " | " +
        this.currentSettings.rootURL +
        " | " +
        this.currentSettings.admin.toString());
    print("Writing file..");
    box.write('accessToken', this.currentSettings.accessToken);
    box.write('elementaUsername', this.currentSettings.elementaUsername);
    box.write('rootURL', this.currentSettings.rootURL);
    box.write('surveyVirgin', this.currentSettings.surveyVirgin);
    box.write('admin', this.currentSettings.admin);
  }

  bool hasValidElabJournalQR(){
    if (currentSettings.accessToken == "empty" ||
        currentSettings.rootURL == "empty") {
          return false;
    } else {
      return true;
    }
  }
  void setCredentials(String accessTok, String rtURL){
    this.currentSettings.accessToken = accessTok;
    this.currentSettings.rootURL = rtURL;
    AppConfig.rootUrl = rtURL;
  }
  List<String> getCredentials(){
    return [this.currentSettings.accessToken, this.currentSettings.rootURL];
  }
  void printCredentials(){
    print("Credentials: [" +
          currentSettings.accessToken +
          " | " +
          currentSettings.rootURL +
          "], user must use QR");
  }
}

