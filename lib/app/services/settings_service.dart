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
    if(!File(pathToSettings).existsSync()){ 
      print("Config file non-existant. Creating now..");
      new File(pathToSettings).create(recursive: true).then((File file) {
        file.writeAsStringSync(json.encode(currentSettings.toJson()));
        this.currentFile = file;
      });
    } else {
      print("Config file exists. Reading..");
      this.currentFile =  File(pathToSettings);
    }
  }
  Future<void> decodeSettings() async {
    print("Decoding Config File..");
    this.currentSettings = SettingsModel.fromJson(
        jsonDecode(await this.currentFile.readAsString()));
  }
  Future<void> saveSettings() async {
    await this.currentFile.writeAsString(jsonEncode(currentSettings.toJson()));
    print("Hello bitches");
  }
}
