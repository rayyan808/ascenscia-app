import 'package:flutter/material.dart';
import 'package:ascenscia/app/app_theme.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/provider/theme_provider.dart';
import 'package:provider/provider.dart';

class SplashController {
  final SettingsService settingsService;
  final BuildContext context; // Pass context to handle navigation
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
    setDarkMode(settingsService.getDarkMode());

    // Navigate based on the agreement status
    if (!settingsService.agreementSigned()) {
      Navigator.restorablePushReplacementNamed(context, Routes.AGREEMENT);
    } else {
      Navigator.restorablePushReplacementNamed(
          context, Routes.ELEMENTALOGIN);
    }
  }

  void setDarkMode(bool darkMode) {
    // Change theme using the Provider-based ThemeProvider
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    themeProvider.toggleTheme();
  }
}
