import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ascenscia/app/modules/splash/controllers/splash_controller.dart';

class SplashView extends GetView<SplashController> {
  final viewcontroleller = Get.find<SplashController>();
  @override
  Widget build(BuildContext context) {
    //SystemChrome.setEnabledSystemUIOverlays([]);
    return Scaffold(
        backgroundColor: Theme.of(context).colorScheme.primary,
        body: Container(
          child: Center(child: viewcontroleller.gif),
        ));
  }
}
