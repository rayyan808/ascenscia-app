import 'dart:ui';
import 'package:elementa/app/routes/app_pages.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

class SplashController extends GetxController {
  Image? gif;

  @override
  void onInit() async {
    gif = Image.asset('assets/images/splashpretty.gif');
    await Future.delayed(Duration(seconds: 8));
    Get.offAllNamed(Routes.SURVEY);
    super.onInit();
  }
}
