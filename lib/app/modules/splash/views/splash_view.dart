import 'package:ascenscia/app/modules/splash/controllers/splash_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SplashView extends GetView<SplashController> {
  final viewController = Get.find<SplashController>();
  @override
  Widget build(BuildContext context) {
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
