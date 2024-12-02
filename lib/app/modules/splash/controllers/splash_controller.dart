import 'package:ascenscia/app/routes/app_routes.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/main.dart';
import 'package:ascenscia/provider/theme_provider.dart';
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';

class SplashController {
  Image? gif;

  SettingsService settingsService = getIt<SettingsService>();
  SplashController(BuildContext context) {
    gif = Image.asset('assets/images/ascenscia_splash_hq_5s.gif');
    //Find the same service instant
    settingsService.loadSettings();
    //@TODO: Load All ELN Assets here so there isn't lag post-splash
    setTheme(context);
    setTimer(context);
  }

  Future<void> setTheme(BuildContext context) async {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
      themeProvider.setTheme(settingsService.getDarkMode());
    });
  }

  Future<void> setTimer(BuildContext context) async {
    await Future.delayed(Duration(seconds: 5));
    if (!settingsService.agreementSigned()) {
      Navigator.restorablePushNamedAndRemoveUntil(
          context, Routes.AGREEMENT, (route) => false);
    } else {
      Navigator.restorablePushNamedAndRemoveUntil(
          context, Routes.ELEMENTALOGIN, (route) => false);
    }
  }
}
