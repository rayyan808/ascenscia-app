import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/app/widgets/main_app_bar.dart';
import 'package:flutter/material.dart';
import 'dart:io';

import 'package:get/get.dart';

import '../controllers/help_controller.dart';

class HelpView extends GetView<HelpController> {
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: MainAppBAar(
          title: Text(
            'Voice commands',
            style: Theme.of(context).textTheme.displayLarge,
          ),
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back,
              color: Theme.of(context).colorScheme.secondary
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
                                    style: Theme.of(context).textTheme.displaySmall!.copyWith(color: Theme.of(context).colorScheme.secondary)),
                                TextSpan(
                                    text: "Ascenscia",
                                    style: Theme.of(context).textTheme.displaySmall!.copyWith(fontWeight: FontWeight.bold, color: UiConstants.primaryColor)),
                                TextSpan(
                                    text:
                                        '"\n ${UiConstants.UIElementsLanguage['and_then_say_your_command'][controller.language]}',
                                    style: Theme.of(context).textTheme.displaySmall!.copyWith(color: Theme.of(context).colorScheme.secondary)),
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
                                    style: Theme.of(context).textTheme.displaySmall!.copyWith(color: Theme.of(context).colorScheme.secondary)),
                                TextSpan(
                                    text:
                                        "${UiConstants.UIElementsLanguage['start_protocol'][controller.language]}",
                                    style: Theme.of(context).textTheme.displaySmall!.copyWith(fontWeight: FontWeight.bold, color: UiConstants.primaryColor)),
                                TextSpan(
                                    text: '"',
                                    style: Theme.of(context).textTheme.displaySmall!.copyWith(color: Theme.of(context).colorScheme.secondary)),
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
                                    style: Theme.of(context).textTheme.displaySmall!.copyWith(color: Theme.of(context).colorScheme.secondary)),
                                TextSpan(
                                    text:
                                        "${UiConstants.UIElementsLanguage['next_previous_repeat_or_jump'][controller.language]}",
                                    style: Theme.of(context).textTheme.displaySmall!.copyWith(fontWeight: FontWeight.bold, color: UiConstants.primaryColor)),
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
                                    style: Theme.of(context).textTheme.displaySmall!.copyWith(color: Theme.of(context).colorScheme.secondary)),
                                TextSpan(
                                    text:
                                        "${UiConstants.UIElementsLanguage['make_a_note'][controller.language]}",
                                    style: Theme.of(context).textTheme.displaySmall!.copyWith(fontWeight: FontWeight.bold, color: UiConstants.primaryColor)),
                                TextSpan(
                                    text:
                                        '"\n ${UiConstants.UIElementsLanguage['if_you_want_to_make_a_note_step'][controller.language]} \n"',
                                    style: Theme.of(context).textTheme.displaySmall!.copyWith(color: Theme.of(context).colorScheme.secondary)),
                                TextSpan(
                                    text:
                                        "${UiConstants.UIElementsLanguage['make_a_step_note'][controller.language]}",
                                    style: Theme.of(context).textTheme.displaySmall!.copyWith(fontWeight: FontWeight.bold, color: UiConstants.primaryColor)),
                                TextSpan(
                                    text: '"',
                                    style: Theme.of(context).textTheme.displaySmall!.copyWith(color: Theme.of(context).colorScheme.secondary)),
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
                                    style: Theme.of(context).textTheme.displaySmall!.copyWith(color: Theme.of(context).colorScheme.secondary)),
                                TextSpan(
                                    text:
                                        "${UiConstants.UIElementsLanguage['find_sample'][controller.language]}",
                                    style:  Theme.of(context).textTheme.displaySmall!.copyWith(fontWeight: FontWeight.bold, color: UiConstants.primaryColor)),
                                TextSpan(
                                    text:
                                        '"\n${UiConstants.UIElementsLanguage['with_the_sample_number'][controller.language]}',
                                    style: Theme.of(context).textTheme.displaySmall!.copyWith(color: Theme.of(context).colorScheme.secondary)),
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
                                    style: Theme.of(context).textTheme.displaySmall!.copyWith(color: Theme.of(context).colorScheme.secondary)),
                                TextSpan(
                                    text:
                                        '${UiConstants.UIElementsLanguage['set_a_timer'][controller.language]}"',
                                    style:  Theme.of(context).textTheme.displaySmall!.copyWith(fontWeight: FontWeight.bold, color: UiConstants.primaryColor)),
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
                                    style: Theme.of(context).textTheme.displaySmall!.copyWith(color: Theme.of(context).colorScheme.secondary)),
                                TextSpan(
                                    text:
                                        '${UiConstants.UIElementsLanguage['how_much_time_left'][controller.language]}"',
                                    style:  Theme.of(context).textTheme.displaySmall!.copyWith(fontWeight: FontWeight.bold, color: UiConstants.primaryColor)),
                              ])),
                          SizedBox(
                            height: 20,
                          ),
                           RichText(
                              textAlign: TextAlign.center,
                              text: TextSpan(children: [
                                TextSpan(
                                    text:
                                        '${UiConstants.UIElementsLanguage['switch_to_protocol_by_saying'][controller.language]}\n"',
                                    style: Theme.of(context).textTheme.displaySmall!.copyWith(color: Theme.of(context).colorScheme.secondary)),
                                TextSpan(
                                    text:
                                        "${UiConstants.UIElementsLanguage['switch_to_protocol'][controller.language]}",
                                    style:  Theme.of(context).textTheme.displaySmall!.copyWith(fontWeight: FontWeight.bold, color: UiConstants.primaryColor)),
                                TextSpan(
                                    text:
                                        '"\n${UiConstants.UIElementsLanguage['with_the_protocol_number'][controller.language]}',
                                    style: Theme.of(context).textTheme.displaySmall!.copyWith(color: Theme.of(context).colorScheme.secondary)),
                          ])),
                          SizedBox(
                            height: 20,
                          ),
                          RichText(
                              textAlign: TextAlign.center,
                              text: TextSpan(children: [
                                TextSpan(
                                    text:
                                        '${UiConstants.UIElementsLanguage['stop_your_timer'][controller.language]}\n"',
                                    style: Theme.of(context).textTheme.displaySmall!.copyWith(color: Theme.of(context).colorScheme.secondary)),
                                TextSpan(
                                    text:
                                        '${UiConstants.UIElementsLanguage['stop_timer'][controller.language]}"',
                                    style:  Theme.of(context).textTheme.displaySmall!.copyWith(fontWeight: FontWeight.bold, color: UiConstants.primaryColor)),
                              ])),
                          SizedBox(
                            height: 20,
                          ),
                          Platform.isIOS ? RichText(
                              textAlign: TextAlign.center,
                              text: TextSpan(children: [
                                TextSpan(
                                    text:
                                        '${UiConstants.UIElementsLanguage['make_ascenscia_stop_speaking'][controller.language]}\n"',
                                    style: Theme.of(context).textTheme.displaySmall!.copyWith(color: Theme.of(context).colorScheme.secondary)),
                                TextSpan(
                                    text:
                                        '${UiConstants.UIElementsLanguage['stop_speaking']}"',
                                    style:  Theme.of(context).textTheme.displaySmall!.copyWith(fontWeight: FontWeight.bold, color: UiConstants.primaryColor)),
                              ])) : Container(),
                          SizedBox(
                            height: 20,
                          ),
                          Platform.isIOS ? RichText(
                              textAlign: TextAlign.center,
                              text: TextSpan(children: [
                                TextSpan(
                                    text:
                                        '${UiConstants.UIElementsLanguage['stop_note_by_saying'][controller.language]}\n"',
                                    style: Theme.of(context).textTheme.displaySmall!.copyWith(color: Theme.of(context).colorScheme.secondary)),
                                TextSpan(
                                    text:
                                        '${UiConstants.UIElementsLanguage['stop_note']}"',
                                    style:  Theme.of(context).textTheme.displaySmall!.copyWith(fontWeight: FontWeight.bold, color: UiConstants.primaryColor)), 
                              ])
                              ): Container()  
                        ],
                      ),
                    ),
                  ),
                )),
      ),
    );
  }
}
