import 'package:elementa/app/ui_constants.dart';
import 'package:elementa/app/widgets/main_app_bar.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../controllers/help_controller.dart';

class HelpView extends GetView<HelpController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MainAppBAar(
        title: Text(
          'Help',
          style: Theme.of(context).textTheme.headline1,
        ),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: Colors.black,
          ),
          onPressed: () async {
            Get.back();
          },
        ), actions: [],
      ),
      body: GetBuilder<HelpController>(
        builder: (helpController) => Container(
          padding: EdgeInsets.fromLTRB(40, 0, 40, 0),
          width: double.infinity,
          height: double.infinity,
          decoration:
              BoxDecoration(gradient: UiConstants.mainBackgroundGradient),
          child: SafeArea(
            child: Column(
              children: [
                Divider(),
                SizedBox(
                  height: 20,
                ),
                RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(children: [
                      TextSpan(
                          text: 'Wake me up by saying \n"',
                          style: TextStyle(
                              color: UiConstants.informationTextColor,
                              fontSize: 18)),
                      TextSpan(
                          text: "Elementa",
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: UiConstants.informationTextColor,
                              fontSize: 18)),
                      TextSpan(
                          text: '"\n and then say your command after the beep',
                          style: TextStyle(
                              color: UiConstants.informationTextColor,
                              fontSize: 18)),
                    ])),
                SizedBox(
                  height: 20,
                ),
                RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(children: [
                      TextSpan(
                          text: 'Start your protocol by saying\n"',
                          style: TextStyle(
                              color: UiConstants.informationTextColor,
                              fontSize: 18)),
                      TextSpan(
                          text: "Start protocol",
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: UiConstants.informationTextColor,
                              fontSize: 18)),
                      TextSpan(
                          text: '"',
                          style: TextStyle(
                              color: UiConstants.informationTextColor,
                              fontSize: 18)),
                    ])),
                SizedBox(
                  height: 20,
                ),
                RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(children: [
                      TextSpan(
                          text: 'Navigate your protocol by saying\n"',
                          style: TextStyle(
                              color: UiConstants.informationTextColor,
                              fontSize: 18)),
                      TextSpan(
                          text: "Next",
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: UiConstants.informationTextColor,
                              fontSize: 18)),
                      TextSpan(
                          text: ", \"Previous\"",
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: UiConstants.informationTextColor,
                              fontSize: 18)),
                      TextSpan(
                          text: ", \"Repeat\" ",
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: UiConstants.informationTextColor,
                              fontSize: 18)),
                      TextSpan(
                          text: "or \"Jump to ..\". ",
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: UiConstants.informationTextColor,
                              fontSize: 18)),
                    ])),
                SizedBox(
                  height: 20,
                ),
                RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(children: [
                      TextSpan(
                          text: 'Make a note by saying\n"',
                          style: TextStyle(
                              color: UiConstants.informationTextColor,
                              fontSize: 18)),
                      TextSpan(
                          text: "Make a note",
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: UiConstants.informationTextColor,
                              fontSize: 18)),
                      TextSpan(
                          text:
                              '".\nIf you want to make a note for certain step say\n"',
                          style: TextStyle(
                              color: UiConstants.informationTextColor,
                              fontSize: 18)),
                      TextSpan(
                          text: "Make step note",
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: UiConstants.informationTextColor,
                              fontSize: 18)),
                      TextSpan(
                          text: '"',
                          style: TextStyle(
                              color: UiConstants.informationTextColor,
                              fontSize: 18)),
                    ])
                ),
                SizedBox(
                  height: 20,
                ),
                RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(children: [
                      TextSpan(
                          text: 'Find your samples by asking\n"',
                          style: TextStyle(
                              color: UiConstants.informationTextColor,
                              fontSize: 18)),
                      TextSpan(
                          text: "Find sample ..",
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: UiConstants.informationTextColor,
                              fontSize: 18)),
                      TextSpan(
                          text:
                          '".\nWith the sample number displayed in the samples section',
                          style: TextStyle(
                              color: UiConstants.informationTextColor,
                              fontSize: 18)),
                    ])
                ),
                SizedBox(
                  height: 20,
                ),
                RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(children: [
                      TextSpan(
                          text: 'Set a timer by saying\n"',
                          style: TextStyle(
                              color: UiConstants.informationTextColor,
                              fontSize: 18)),
                      TextSpan(
                          text: "Set a timer for .. minutes\"",
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: UiConstants.informationTextColor,
                              fontSize: 18)),
                    ])
                ),
                  SizedBox(
                    height: 40,
                  ),
                  ElevatedButton(
                    onPressed: () => {helpController.getFeedback()},
                    style: ElevatedButton.styleFrom(
                      primary: UiConstants.primaryColor,
                    ),
                    child: Text(
                      "Feedback".toUpperCase(),
                      style: Theme.of(context).textTheme.button,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
