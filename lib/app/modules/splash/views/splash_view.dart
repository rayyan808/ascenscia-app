import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/main.dart';
import 'package:flutter/material.dart';
import '../controllers/splash_controller.dart';

class SplashView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Initialize the SplashController and pass the required dependencies
    final settingsService = getIt<SettingsService>();
    final controller = SplashController(settingsService: settingsService, context: context);

    return PopScope(
        canPop: false,
        child: Scaffold(
            backgroundColor: Theme.of(context).colorScheme.primary,
            body: Container(
              child: Center(child: controller.gif),
            )));
  }
}
