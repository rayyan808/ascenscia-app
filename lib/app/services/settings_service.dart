import 'dart:io';

import 'package:elementa/app/data/models/auth_model.dart';
import 'package:elementa/app/data/models/settings_model.dart';
import 'package:elementa/app/data/models/user_model.dart';
import 'package:flutter/services.dart';
import 'package:get/get_state_manager/get_state_manager.dart';
import 'dart:convert';

import 'package:path_provider/path_provider.dart';

class SettingsService extends GetxService {
  late AuthModel currentUser = new AuthModel(
      token: "initial",
      user: UserModel(
          userID: 0, username: "", email: "", firstName: "", lastName: ""));
  SettingsModel currentSettings = new SettingsModel(
      surveyVirgin: true, accessToken: "empty", rootURL: "empty");
  late File currentFile;
  loadSettings() async {
    final directory = await getApplicationDocumentsDirectory();
    this.currentFile = File('${directory.path}/config.json');
    this.currentSettings = SettingsModel.fromJson(
        json.decode(await this.currentFile.readAsString()));
  }

  Future<void> saveSettings() async {
    this.currentFile.writeAsString(json.encode(currentSettings.toJson()));
  }
}
