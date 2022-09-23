import 'dart:ui';
import 'package:elementa/app/modules/tutorial/views/components/firstStep.dart';
import 'package:elementa/app/routes/app_pages.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intro_slider/intro_slider.dart';

class TutorialController extends GetxController {
  List<Slide> slides = [];

  @override
  void onInit() {
    super.onInit();

      slides.add(
        Slide(
          title: "Introduction",
          styleTitle: TextStyle(color: UiConstants.secondaryColor,  fontWeight: FontWeight.bold,
            fontSize: 30.0,),
          description:
          "For this tutorial, please turn on your sound settings",
          styleDescription: TextStyle(color: UiConstants.secondaryColor,  fontWeight: FontWeight.w500,
            fontSize: 16,),
          backgroundColor: Colors.white,
        ),
      );
      // slides.add(
      //   Slide(
      //     title: "Waking me up",
      //     centerWidget: firstStep(),
      //     backgroundColor: UiConstants.secondaryColor,
      //   ),
      // );
      slides.add(
        Slide(
          title: "Waking me up",
          styleTitle: TextStyle(color: UiConstants.secondaryColor,  fontWeight: FontWeight.bold,
            fontSize: 30.0,),
          centerWidget: firstStep(),
          backgroundColor: Colors.white,
        ),
      );
  }

  void onDonePress() {
    // Do what you want
    print("End of slides");
    Get.offAndToNamed(Routes.HOME);
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {}

}
