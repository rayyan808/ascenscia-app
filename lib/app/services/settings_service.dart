import 'dart:io';

import 'package:elementa/app/data/models/auth_model.dart';
import 'package:elementa/app/data/models/settings_model.dart';
import 'package:elementa/app/data/models/user_model.dart';
import 'package:get/get_state_manager/get_state_manager.dart';
import 'dart:convert';

import 'package:path_provider/path_provider.dart';

class SettingsService extends GetxService {
  late AuthModel currentUser = new AuthModel(
      token: "initial",
      user: UserModel(
          userID: 0, username: "", email: "", firstName: "", lastName: ""));

  late SettingsModel currentSettings = new SettingsModel(
      surveyVirgin: true, accessToken: "empty", rootURL: "empty");

  late File currentFile;

  loadSettings() async {
    final directory = await getApplicationDocumentsDirectory();
    var pathToSettings = '${directory.path}/config.json';
    this.currentFile = File(pathToSettings);
    if (!this.currentFile.existsSync()) {
      print("Config file non-existant. Creating now..");
      this.currentFile.create(recursive: true).then((File file) {
        file.writeAsStringSync(jsonEncode(this.currentSettings));
      });
    } else {
      print("Config file exists. Reading..");
      print("currentFile created state: " +
          this.currentFile.existsSync().toString());
      print("Mapping config file to Dynamic Set");
      Map<String, dynamic> settingsMap =
          jsonDecode(this.currentFile.readAsStringSync());
      this.currentSettings = SettingsModel.fromJson(settingsMap);
      settingsMap.forEach((key, value) {
        print("key: " + key + "| value: " + value);
      });
    }
  }

  Future<void> saveSettings() async {
    print("Saving: " +
        this.currentSettings.accessToken +
        "| " +
        this.currentSettings.surveyVirgin.toString() +
        " | " +
        this.currentSettings.rootURL);
    print("Writing file..");
    await this.currentFile.writeAsString(jsonEncode(this.currentSettings));
    print("Reading from the same file...:");
    Map<String, dynamic> settingsMap =
        jsonDecode(this.currentFile.readAsStringSync());
    settingsMap.forEach((key, value) {
      print("key: " + key + "| value: " + value);
    });
  }
}
