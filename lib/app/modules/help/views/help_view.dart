import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/app/widgets/main_app_bar.dart';
import 'package:flutter/material.dart';
import 'dart:io';

import 'package:get/get.dart';

import '../controllers/help_controller.dart';

class HelpView extends GetView<HelpController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MainAppBAar(
        title: Text(
          'Voice commmands',
          style: Theme.of(context).textTheme.displayLarge,
        ),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: Theme.of(context).unselectedWidgetColor
          ),
          onPressed: () async {
            Get.back();
          },
        ),
        actions: [],
      ),
      body: GetBuilder<HelpController>(
          builder: (helpController) => Container(
                decoration:
                    BoxDecoration(color: Theme.of(context).colorScheme.background),
                height: double.infinity,
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(40, 0, 40, 0),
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
                                  text:
                                      '${UiConstants.UIElementsLanguage['wake_me_up_by_saying'][controller.language]}\n"',
                                  style: TextStyle(
                                      color: Theme.of(context).indicatorColor,
                                      fontSize: 18)),
                              TextSpan(
                                  text: "Ascenscia",
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(context).indicatorColor,
                                      fontSize: 18)),
                              TextSpan(
                                  text:
                                      '"\n ${UiConstants.UIElementsLanguage['and_then_say_your_command'][controller.language]}',
                                  style: TextStyle(
                                      color: Theme.of(context).indicatorColor,
                                      fontSize: 18)),
                            ])),
                        SizedBox(
                          height: 20,
                        ),
                        RichText(
                            textAlign: TextAlign.center,
                            text: TextSpan(children: [
                              TextSpan(
                                  text:
                                      '${UiConstants.UIElementsLanguage['start_your_protocol_by_saying'][controller.language]}\n"',
                                  style: TextStyle(
                                      color: Theme.of(context).indicatorColor,
                                      fontSize: 18)),
                              TextSpan(
                                  text:
                                      "${UiConstants.UIElementsLanguage['start_protocol'][controller.language]}",
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(context).indicatorColor,
                                      fontSize: 18)),
                              TextSpan(
                                  text: '"',
                                  style: TextStyle(
                                      color: Theme.of(context).indicatorColor,
                                      fontSize: 18)),
                            ])),
                        SizedBox(
                          height: 20,
                        ),
                        RichText(
                            textAlign: TextAlign.center,
                            text: TextSpan(children: [
                              TextSpan(
                                  text:
                                      '${UiConstants.UIElementsLanguage['navigate_your_protocol_by_saying'][controller.language]}\n"',
                                  style: TextStyle(
                                      color: Theme.of(context).indicatorColor,
                                      fontSize: 18)),
                              TextSpan(
                                  text:
                                      "${UiConstants.UIElementsLanguage['next_previous_repeat_or_jump'][controller.language]}",
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(context).indicatorColor,
                                      fontSize: 18)),
                              // TextSpan(
                              //     text: ", \"Previous\"",
                              //     style: TextStyle(
                              //         fontWeight: FontWeight.bold,
                              //         color: Theme.of(context).indicatorColor,
                              //         fontSize: 18)),
                              // TextSpan(
                              //     text: ", \"Repeat\" ",
                              //     style: TextStyle(
                              //         fontWeight: FontWeight.bold,
                              //         color: Theme.of(context).indicatorColor,
                              //         fontSize: 18)),
                              // TextSpan(
                              //     text: "or \"Jump to ..\". ",
                              //     style: TextStyle(
                              //         fontWeight: FontWeight.bold,
                              //         color: Theme.of(context).indicatorColor,
                              //         fontSize: 18)),
                            ])),
                        SizedBox(
                          height: 20,
                        ),
                        RichText(
                            textAlign: TextAlign.center,
                            text: TextSpan(children: [
                              TextSpan(
                                  text:
                                      '${UiConstants.UIElementsLanguage['make_a_note_by_saying'][controller.language]}\n"',
                                  style: TextStyle(
                                      color: Theme.of(context).indicatorColor,
                                      fontSize: 18)),
                              TextSpan(
                                  text:
                                      "${UiConstants.UIElementsLanguage['make_a_note'][controller.language]}",
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(context).indicatorColor,
                                      fontSize: 18)),
                              TextSpan(
                                  text:
                                      '".\n ${UiConstants.UIElementsLanguage['if_you_want_to_make_a_note_step'][controller.language]} \n"',
                                  style: TextStyle(
                                      color: Theme.of(context).indicatorColor,
                                      fontSize: 18)),
                              TextSpan(
                                  text:
                                      "${UiConstants.UIElementsLanguage['make_a_step_note'][controller.language]}",
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(context).indicatorColor,
                                      fontSize: 18)),
                              TextSpan(
                                  text: '"',
                                  style: TextStyle(
                                      color: Theme.of(context).indicatorColor,
                                      fontSize: 18)),
                            ])),
                        SizedBox(
                          height: 20,
                        ),
                        RichText(
                            textAlign: TextAlign.center,
                            text: TextSpan(children: [
                              TextSpan(
                                  text:
                                      '${UiConstants.UIElementsLanguage['find_your_samples_by_saying'][controller.language]} \n"',
                                  style: TextStyle(
                                      color: Theme.of(context).indicatorColor,
                                      fontSize: 18)),
                              TextSpan(
                                  text:
                                      "${UiConstants.UIElementsLanguage['find_sample'][controller.language]}",
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(context).indicatorColor,
                                      fontSize: 18)),
                              TextSpan(
                                  text:
                                      '".\n${UiConstants.UIElementsLanguage['with_the_sample_number'][controller.language]}',
                                  style: TextStyle(
                                      color: Theme.of(context).indicatorColor,
                                      fontSize: 18)),
                            ])),
                        SizedBox(
                          height: 20,
                        ),
                        RichText(
                            textAlign: TextAlign.center,
                            text: TextSpan(children: [
                              TextSpan(
                                  text:
                                      '${UiConstants.UIElementsLanguage['set_a_timer_by_saying'][controller.language]}\n"',
                                  style: TextStyle(
                                      color: Theme.of(context).indicatorColor,
                                      fontSize: 18)),
                              TextSpan(
                                  text:
                                      '${UiConstants.UIElementsLanguage['set_a_timer'][controller.language]}"',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(context).indicatorColor,
                                      fontSize: 18)),
                            ])),
                                                    SizedBox(
                          height: 20,
                        ),
                        RichText(
                            textAlign: TextAlign.center,
                            text: TextSpan(children: [
                              TextSpan(
                                  text:
                                      '${UiConstants.UIElementsLanguage['ask_how_much_time_is_left'][controller.language]}\n"',
                                  style: TextStyle(
                                      color: Theme.of(context).indicatorColor,
                                      fontSize: 18)),
                              TextSpan(
                                  text:
                                      '${UiConstants.UIElementsLanguage['how_much_time_left'][controller.language]}"',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(context).indicatorColor,
                                      fontSize: 18)),
                            ])),
                        SizedBox(
                          height: 10,
                        ),
                        RichText(
                            textAlign: TextAlign.center,
                            text: TextSpan(children: [
                              TextSpan(
                                  text:
                                      '${UiConstants.UIElementsLanguage['stop_your_timer'][controller.language]}\n"',
                                  style: TextStyle(
                                      color: UiConstants.informationTextColor,
                                      fontSize: 18)),
                              TextSpan(
                                  text:
                                      '${UiConstants.UIElementsLanguage['stop_timer'][controller.language]}"',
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
                                  text:
                                      '${UiConstants.UIElementsLanguage['make_ascenscia_stop_speaking'][controller.language]}\n"',
                                  style: TextStyle(
                                      color: UiConstants.informationTextColor,
                                      fontSize: 18)),
                              TextSpan(
                                  text:
                                      '${UiConstants.UIElementsLanguage['stop_speaking'][controller.language]}"',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: UiConstants.informationTextColor,
                                      fontSize: 18)),
                            ])),
                        SizedBox(
                          height: 20,
                        ),
                        Platform.isIOS ? RichText(
                            textAlign: TextAlign.center,
                            text: TextSpan(children: [
                              TextSpan(
                                  text:
                                      '${UiConstants.UIElementsLanguage['stop_note_by_saying'][controller.language]}\n"',
                                  style: TextStyle(
                                      color: UiConstants.informationTextColor,
                                      fontSize: 18)),
                              TextSpan(
                                  text:
                                      '${UiConstants.UIElementsLanguage['stop_note'][controller.language]}"',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: UiConstants.informationTextColor,
                                      fontSize: 18)), 
                            ])
                            ): Container()  
                      ],
                    ),
                  ),
                ),
              )),
    );
  }
}
