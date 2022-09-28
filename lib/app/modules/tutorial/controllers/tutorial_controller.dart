import 'dart:ui';
import 'package:elementa/app/modules/tutorial/views/components/fifthStep.dart';
import 'package:elementa/app/modules/tutorial/views/components/firstStep.dart';
import 'package:elementa/app/modules/tutorial/views/components/fourthStep.dart';
import 'package:elementa/app/modules/tutorial/views/components/secondStep.dart';
import 'package:elementa/app/modules/tutorial/views/components/thirdStep.dart';
import 'package:elementa/app/routes/app_pages.dart';
import 'package:elementa/app/services/activity_service.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intro_slider/intro_slider.dart';

class TutorialController extends GetxController {
  ActivityService activityService = Get.find<ActivityService>();
  List<Slide> slides = [];

  bool firstStepSuccess = false;
  bool secondStepSuccess = false;
  int currentIndex = 0;
  int succesFullActivations = 0;

  bool secondStepFirstActivation = false;
  bool secondStepSecondActivation = false;
  bool secondStepThirdActivation = false;

  bool fourthStepSuccess = false;
  int fourthStepSelectedStep = -1;

  bool fifthStepSuccess = false;
  int fifthStepSelectedStep = 0;

  late Function goToTab;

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
      slides.add(
        Slide(
          title: "Waking me up",
          styleTitle: TextStyle(color: UiConstants.secondaryColor,  fontWeight: FontWeight.bold,
            fontSize: 30.0,),
          centerWidget: firstStep(),
          backgroundColor: Colors.white,
        ),
      );
    slides.add(
      Slide(
        title: "Waking me up",
        styleTitle: TextStyle(color: UiConstants.secondaryColor,  fontWeight: FontWeight.bold,
          fontSize: 30.0,),
        centerWidget: secondStep(),
        backgroundColor: Colors.white,
      ),
    );
    slides.add(
      Slide(
        title: "Nice!",
        styleTitle: TextStyle(color: UiConstants.secondaryColor,  fontWeight: FontWeight.bold,
          fontSize: 30.0,),
        centerWidget: thirdStep(),
        backgroundColor: Colors.white,
      ),
    );
    slides.add(
      Slide(
        title: "Protocol Navigation",
        styleTitle: TextStyle(color: UiConstants.secondaryColor,  fontWeight: FontWeight.bold,
          fontSize: 30.0,),
        centerWidget: fourthStep(),
        backgroundColor: Colors.white,
      ),
    );
    slides.add(
      Slide(
        title: "Protocol Navigation",
        styleTitle: TextStyle(color: UiConstants.secondaryColor,  fontWeight: FontWeight.bold,
          fontSize: 30.0,),
        centerWidget: fifthStep(),
        backgroundColor: Colors.white,
      ),
    );
  }

  void onDonePress() {
    // Do what you want
    print("End of slides");
    Get.offAndToNamed(Routes.HOME);
  }

  void tabChanged(int? index) {
    print(index);
    currentIndex = index!;
    update();
  }

  void onSkipPress(){
    goToTab(currentIndex + 1);
  }

  @override
  void onReady() {
    super.onReady();
    activityService.latchTutorialController();
  }


  @override
  void onClose() {}
}
