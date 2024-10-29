import 'package:flutter/material.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/services/settings_service.dart';

class AgreementController {
  final SettingsService settingsService;
  final BuildContext context; // Passed from AgreementView to handle navigation

  AgreementController({required this.settingsService, required this.context});

  // Method to handle "Agree" action
  void agree() async {
    // Update the agreement status in SettingsService
    settingsService.setAgreementSigned(true);
    settingsService.saveSettings();

    // Navigate to the next screen (e.g., login) after agreement is signed
    Navigator.restorablePushReplacementNamed(context, Routes.ELEMENTALOGIN);
  }
}
