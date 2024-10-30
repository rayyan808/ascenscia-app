import 'package:ascenscia/main.dart';
import 'package:flutter/material.dart';
import 'package:ascenscia/app/app_theme.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/services/settings_service.dart';

class SplashController {
  final SettingsService settingsService;
  final BuildContext context;
  Image? gif;

  SplashController({required this.settingsService, required this.context}) {
    _initialize();
  }

  void _initialize() async {
    // Load the splash GIF
    gif = Image.asset('assets/images/ascenscia_splash_hq_5s.gif');

    // Load settings and assets as needed
    settingsService.loadSettings();
    await Future.delayed(Duration(seconds: 5));

    // Set dark mode based on saved settings
    //setDarkMode(settingsService.getDarkMode());

    // Navigate based on the agreement status
    if (!settingsService.agreementSigned()) {
      Navigator.restorablePushReplacementNamed(context, Routes.AGREEMENT);
    } else {
      Navigator.restorablePushReplacementNamed(context, Routes.ELEMENTALOGIN);
    }
  }

  // void setDarkMode(bool darkMode) {
  //   final themeData = darkMode ? ThemeData.dark() : appMainTheme;
  //   // Set theme mode dynamically by updating the application’s theme.
  //   // Access the main `MaterialApp` widget and update the theme here.
  //   (context as Element).markNeedsBuild();
  //   getIt<SettingsService>().setDarkMode(darkMode);
  // }
}
