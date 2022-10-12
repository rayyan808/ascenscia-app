import 'package:elementa/app/modules/tutorial/views/components/firstStep.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/tutorial_controller.dart';
import 'package:intro_slider/intro_slider.dart';



class TutorialView extends GetView<TutorialController> {



  @override
  Widget build(BuildContext context) {
    return IntroSlider(
      scrollable: false,
      slides: controller.slides,
      onDonePress: controller.willExitTutorial,
      onTabChangeCompleted: controller.tabChanged,
      refFuncGoToTab: (refFunc) {
        controller.goToTab = refFunc;
      },
      showNextBtn: true,
      onNextPress: controller.willExitTutorial,
      showDoneBtn: false,
      renderNextBtn: controller.renderDoneBtn(),
      renderSkipBtn: controller.renderSkipBtn(),
      showDotIndicator: false,
      showSkipBtn: true,
      sizeDot: 6,
      onSkipPress: controller.onSkipPress,
    );
  }
}
