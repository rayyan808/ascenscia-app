import 'package:ascenscia/app/services/settings_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/splash_controller.dart';

class SplashView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Initialize the SplashController and pass the required dependencies
    final settingsService = Provider.of<SettingsService>(context, listen: false);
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
