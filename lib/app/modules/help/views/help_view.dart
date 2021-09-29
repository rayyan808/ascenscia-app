import 'package:elementa/app/ui_constants.dart';
import 'package:elementa/app/widgets/main_app_bar.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../controllers/help_controller.dart';
import 'components/feedback_dialog.dart';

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
                          text: "Hey Elementa",
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: UiConstants.informationTextColor,
                              fontSize: 18)),
                      TextSpan(
                          text: '"\n and then say your command',
                          style: TextStyle(
                              color: UiConstants.informationTextColor,
                              fontSize: 18)),
                    ])),
                SizedBox(
                  height: 30,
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
                  height: 30,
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
                          text: "Next Step",
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: UiConstants.informationTextColor,
                              fontSize: 18)),
                      TextSpan(
                          text: '", "',
                          style: TextStyle(
                              color: UiConstants.informationTextColor,
                              fontSize: 15)),
                      TextSpan(
                          text: "Previous Step",
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: UiConstants.informationTextColor,
                              fontSize: 18)),
                      TextSpan(
                          text: '", or ',
                          style: TextStyle(
                              color: UiConstants.informationTextColor,
                              fontSize: 18)),
                      TextSpan(
                          text: "Repeat Step",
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
                  height: 30,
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
                              '".\nif you want to make a note for certain step say\n"',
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
                    ])),
                SizedBox(
                  height: 120,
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
