import 'package:ascenscia/app/modules/splash/controllers/splash_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SplashView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final viewController = SplashController(context);
    //SystemChrome.setEnabledSystemUIOverlays([]);
    return PopScope(
        canPop: false,
        child: Scaffold(
            backgroundColor: Theme.of(context).colorScheme.primary,
            body: Container(
              child: Center(child: viewController.gif),
            )));
  }
}
