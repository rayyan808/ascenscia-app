import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/main.dart';
import 'package:flutter/material.dart';

class HelpController extends ChangeNotifier {
  SettingsService settingsService = getIt<SettingsService>();
  var helpType = HelpType.experiment;
  var language = "";
  BuildContext? context;

  HelpController(BuildContext context) {
    this.context = context;
    onInit(context);
  }
  
  void onInit(BuildContext context) {
    final argument = ModalRoute.of(context)!.settings.arguments as String; 
    helpType = getEnumFromString(argument)!;
    language = settingsService.getVoiceInputLanguage();
    notifyListeners();
  }

  HelpType? getEnumFromString(String value) {
  return HelpType.values.firstWhere(
    (e) => e.name == value,
    orElse: () => HelpType.experiment, // Returns null if the string doesn't match any enum
  );
}
}
