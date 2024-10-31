import 'package:ascenscia/app/routes/app_routes.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/main.dart';
import 'package:flutter/widgets.dart';

class AgreementController {
  SettingsService settingsService = getIt<SettingsService>();
  late BuildContext context;
  
  AgreementController(BuildContext context) {
    this.context = context;
  }

  void agreed() async {
    settingsService.setAgreementSigned(true);
    settingsService.saveSettings();
    Navigator.restorablePushNamedAndRemoveUntil(
        context, Routes.ELEMENTALOGIN, (route) => false);
  }
}
