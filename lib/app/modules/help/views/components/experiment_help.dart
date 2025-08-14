import 'dart:io';

import 'package:ascenscia/app/modules/experiment/views/components/highlighted_text/highlighted_changable.dart';
import 'package:ascenscia/app/modules/help/controllers/help_controller.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/main.dart';
import 'package:flutter/material.dart';

class ExperimentHelp extends StatelessWidget {
  final HelpController helpController;
  SettingsService settingsService = getIt<SettingsService>();

  ExperimentHelp({super.key, required this.helpController});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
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
                          '${UiConstants.UIElementsLanguage['wake_me_up_by_saying'][helpController.language]}\n"',
                      style: Theme.of(context).textTheme.displaySmall!.copyWith(
                          color: Theme.of(context).colorScheme.secondary)),
                  TextSpan(
                      text: "Ascenscia",
                      style: Theme.of(context).textTheme.displaySmall!.copyWith(
                          fontWeight: FontWeight.bold,
                          color: UiConstants.primaryColor)),
                  TextSpan(
                      text:
                          '"\n ${UiConstants.UIElementsLanguage['and_then_say_your_command'][helpController.language]}',
                      style: Theme.of(context).textTheme.displaySmall!.copyWith(
                          color: Theme.of(context).colorScheme.secondary)),
                ])),
            SizedBox(
              height: 20,
            ),
            RichText(
                textAlign: TextAlign.center,
                text: TextSpan(children: [
                  TextSpan(
                      text:
                          '${UiConstants.UIElementsLanguage['start_your_protocol_by_saying'][helpController.language]}\n"',
                      style: Theme.of(context).textTheme.displaySmall!.copyWith(
                          color: Theme.of(context).colorScheme.secondary)),
                  TextSpan(
                      text:
                          "${UiConstants.UIElementsLanguage['start_protocol'][helpController.language]}",
                      style: Theme.of(context).textTheme.displaySmall!.copyWith(
                          fontWeight: FontWeight.bold,
                          color: UiConstants.primaryColor)),
                  TextSpan(
                      text: '"',
                      style: Theme.of(context).textTheme.displaySmall!.copyWith(
                          color: Theme.of(context).colorScheme.secondary)),
                ])),
            SizedBox(
              height: 20,
            ),
            RichText(
                textAlign: TextAlign.center,
                text: TextSpan(children: [
                  TextSpan(
                      text:
                          '${UiConstants.UIElementsLanguage['navigate_your_protocol_by_saying'][helpController.language]}\n"',
                      style: Theme.of(context).textTheme.displaySmall!.copyWith(
                          color: Theme.of(context).colorScheme.secondary)),
                  TextSpan(
                      text:
                          "${UiConstants.UIElementsLanguage['next_previous_repeat_or_jump'][helpController.language]}",
                      style: Theme.of(context).textTheme.displaySmall!.copyWith(
                          fontWeight: FontWeight.bold,
                          color: UiConstants.primaryColor)),
                ])),
            SizedBox(
              height: 20,
            ),
            RichText(
                textAlign: TextAlign.center,
                text: TextSpan(children: [
                  TextSpan(
                      text:
                          '${UiConstants.UIElementsLanguage['make_a_note_by_saying'][helpController.language]}\n"',
                      style: Theme.of(context).textTheme.displaySmall!.copyWith(
                          color: Theme.of(context).colorScheme.secondary)),
                  TextSpan(
                      text:
                          "${UiConstants.UIElementsLanguage['make_a_note'][helpController.language]}",
                      style: Theme.of(context).textTheme.displaySmall!.copyWith(
                          fontWeight: FontWeight.bold,
                          color: UiConstants.primaryColor)),
                  TextSpan(
                      text:
                          '"\n ${UiConstants.UIElementsLanguage['if_you_want_to_make_a_note_step'][helpController.language]} \n"',
                      style: Theme.of(context).textTheme.displaySmall!.copyWith(
                          color: Theme.of(context).colorScheme.secondary)),
                  TextSpan(
                      text:
                          "${UiConstants.UIElementsLanguage['make_a_step_note'][helpController.language]}",
                      style: Theme.of(context).textTheme.displaySmall!.copyWith(
                          fontWeight: FontWeight.bold,
                          color: UiConstants.primaryColor)),
                  TextSpan(
                      text: '"',
                      style: Theme.of(context).textTheme.displaySmall!.copyWith(
                          color: Theme.of(context).colorScheme.secondary)),
                ])),
            SizedBox(
              height: 20,
            ),
            settingsService.getAIMode()
                ? Column(children: [
                    RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(children: [
                          TextSpan(
                              text:
                                  '${UiConstants.UIElementsLanguage['ask_about_your_protocol_step'][helpController.language]}\n',
                              style: Theme.of(context)
                                  .textTheme
                                  .displaySmall!
                                  .copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .secondary)),
                          TextSpan(
                              text:
                                  '${UiConstants.UIElementsLanguage['examples_of_questions'][helpController.language]}\n',
                              style: Theme.of(context)
                                  .textTheme
                                  .displaySmall!
                                  .copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .secondary)),
                          TextSpan(
                              text:
                                  '"${UiConstants.UIElementsLanguage['how_many_milliliters'][helpController.language]}", \n',
                              style: Theme.of(context)
                                  .textTheme
                                  .displaySmall!
                                  .copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: UiConstants.primaryColor)),
                          TextSpan(
                              text:
                                  '"${UiConstants.UIElementsLanguage['how_much_do_i_need'][helpController.language]}"',
                              style: Theme.of(context)
                                  .textTheme
                                  .displaySmall!
                                  .copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: UiConstants.primaryColor)),
                        ])),
                    SizedBox(
                      height: 20,
                    ),
                    RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(children: [
                          TextSpan(
                              text:
                                  '${UiConstants.UIElementsLanguage['start_cycle_tracker_by_saying'][helpController.language]}\n"',
                              style: Theme.of(context)
                                  .textTheme
                                  .displaySmall!
                                  .copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .secondary)),
                          TextSpan(
                              text:
                                  "${UiConstants.UIElementsLanguage['start_cycle_tracker'][helpController.language]}",
                              style: Theme.of(context)
                                  .textTheme
                                  .displaySmall!
                                  .copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: UiConstants.primaryColor)),
                          TextSpan(
                              text: '"',
                              style: Theme.of(context)
                                  .textTheme
                                  .displaySmall!
                                  .copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .secondary)),
                        ])),
                    SizedBox(
                      height: 20,
                    ),
                    RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(children: [
                          TextSpan(
                              text:
                                  '${UiConstants.UIElementsLanguage['add_cycle_by_saying'][helpController.language]}\n"',
                              style: Theme.of(context)
                                  .textTheme
                                  .displaySmall!
                                  .copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .secondary)),
                          TextSpan(
                              text:
                                  "${UiConstants.UIElementsLanguage['add_cycle'][helpController.language]}",
                              style: Theme.of(context)
                                  .textTheme
                                  .displaySmall!
                                  .copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: UiConstants.primaryColor)),
                          TextSpan(
                              text: '"',
                              style: Theme.of(context)
                                  .textTheme
                                  .displaySmall!
                                  .copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .secondary)),
                          TextSpan(
                              text:
                                  ' ${UiConstants.UIElementsLanguage['or'][helpController.language]} "',
                              style: Theme.of(context)
                                  .textTheme
                                  .displaySmall!
                                  .copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .secondary)),
                          TextSpan(
                              text:
                                  "${UiConstants.UIElementsLanguage['complete_cycle'][helpController.language]}",
                              style: Theme.of(context)
                                  .textTheme
                                  .displaySmall!
                                  .copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: UiConstants.primaryColor)),
                          TextSpan(
                              text: '"',
                              style: Theme.of(context)
                                  .textTheme
                                  .displaySmall!
                                  .copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .secondary)),
                        ])),
                    SizedBox(
                      height: 20,
                    ),
                  ])
                : Container(),
            RichText(
                textAlign: TextAlign.center,
                text: TextSpan(children: [
                  TextSpan(
                      text:
                          '${UiConstants.UIElementsLanguage['change_a'][helpController.language]}',
                      style: Theme.of(context).textTheme.displaySmall!.copyWith(
                          color: Theme.of(context).colorScheme.secondary)),
                  WidgetSpan(
                      child: HighlightedChangeable(
                          label: "changable value", isSingleView: true)),
                  TextSpan(
                      text:
                          ' ${UiConstants.UIElementsLanguage['by_saying'][helpController.language]}\n',
                      style: Theme.of(context).textTheme.displaySmall!.copyWith(
                          color: Theme.of(context).colorScheme.secondary)),
                  TextSpan(
                      text:
                          '"${UiConstants.UIElementsLanguage['change_value'][helpController.language]}"',
                      style: Theme.of(context).textTheme.displaySmall!.copyWith(
                          fontWeight: FontWeight.bold,
                          color: UiConstants.primaryColor)),
                  TextSpan(
                      text:
                          '\n${UiConstants.UIElementsLanguage["or_directly_input_a_value_by_saying"][helpController.language]} \n',
                      style: Theme.of(context).textTheme.displaySmall!.copyWith(
                          color: Theme.of(context).colorScheme.secondary)),
                  TextSpan(
                      text:
                          "${UiConstants.UIElementsLanguage['change_the_value_to'][helpController.language]}",
                      style: Theme.of(context).textTheme.displaySmall!.copyWith(
                          fontWeight: FontWeight.bold,
                          color: UiConstants.primaryColor)),
                ])),
            SizedBox(
              height: 20,
            ),
            RichText(
                textAlign: TextAlign.center,
                text: TextSpan(children: [
                  TextSpan(
                      text:
                          '${UiConstants.UIElementsLanguage['sync_changes_with_eln_by_saying'][helpController.language]} \n',
                      style: Theme.of(context).textTheme.displaySmall!.copyWith(
                          color: Theme.of(context).colorScheme.secondary)),
                  TextSpan(
                      text:
                          '"${UiConstants.UIElementsLanguage['sync_protocol'][helpController.language]}"',
                      style: Theme.of(context).textTheme.displaySmall!.copyWith(
                          fontWeight: FontWeight.bold,
                          color: UiConstants.primaryColor)),
                  TextSpan(
                      text:
                          '\n${UiConstants.UIElementsLanguage["or_use_the"][helpController.language]} \n',
                      style: Theme.of(context).textTheme.displaySmall!.copyWith(
                          color: Theme.of(context).colorScheme.secondary)),
                  WidgetSpan(
                    child: Container(
                      margin: EdgeInsets.only(left: 4),
                      padding: EdgeInsets.symmetric(
                          horizontal: 4, vertical: 1), // Minimized padding
                      decoration: BoxDecoration(
                        color: Colors.redAccent
                            .withOpacity(0.2), // Light red background
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: Text(
                        "SYNC NOW",
                        style: TextStyle(
                            fontSize: 10,
                            color: Colors.redAccent,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  TextSpan(
                      text:
                          '\n${UiConstants.UIElementsLanguage["button"][helpController.language]}',
                      style: Theme.of(context).textTheme.displaySmall!.copyWith(
                          color: Theme.of(context).colorScheme.secondary)),
                ])),
            SizedBox(
              height: 20,
            ),
            RichText(
                textAlign: TextAlign.center,
                text: TextSpan(children: [
                  TextSpan(
                      text:
                          '${UiConstants.UIElementsLanguage['find_your_samples_by_saying'][helpController.language]} \n"',
                      style: Theme.of(context).textTheme.displaySmall!.copyWith(
                          color: Theme.of(context).colorScheme.secondary)),
                  TextSpan(
                      text:
                          "${UiConstants.UIElementsLanguage['find_sample'][helpController.language]}",
                      style: Theme.of(context).textTheme.displaySmall!.copyWith(
                          fontWeight: FontWeight.bold,
                          color: UiConstants.primaryColor)),
                  TextSpan(
                      text:
                          '"\n${UiConstants.UIElementsLanguage['with_the_sample_number'][helpController.language]}',
                      style: Theme.of(context).textTheme.displaySmall!.copyWith(
                          color: Theme.of(context).colorScheme.secondary)),
                ])),
            SizedBox(
              height: 20,
            ),
            RichText(
                textAlign: TextAlign.center,
                text: TextSpan(children: [
                  TextSpan(
                      text:
                          '${UiConstants.UIElementsLanguage['set_a_timer_by_saying'][helpController.language]}\n"',
                      style: Theme.of(context).textTheme.displaySmall!.copyWith(
                          color: Theme.of(context).colorScheme.secondary)),
                  TextSpan(
                      text:
                          '${UiConstants.UIElementsLanguage['set_a_timer'][helpController.language]}"',
                      style: Theme.of(context).textTheme.displaySmall!.copyWith(
                          fontWeight: FontWeight.bold,
                          color: UiConstants.primaryColor)),
                ])),
            RichText(
                textAlign: TextAlign.center,
                text: TextSpan(children: [
                  TextSpan(
                      text:
                          '${UiConstants.UIElementsLanguage['set_a_timer_named_intro'][helpController.language]}\n"',
                      style: Theme.of(context).textTheme.displaySmall!.copyWith(
                          color: Theme.of(context).colorScheme.secondary)),
                  TextSpan(
                      text:
                          '${UiConstants.UIElementsLanguage['set_timer_with_name'][helpController.language]}"',
                      style: Theme.of(context).textTheme.displaySmall!.copyWith(
                          fontWeight: FontWeight.bold,
                          color: UiConstants.primaryColor)),
                ])),
            SizedBox(
              height: 20,
            ),
            RichText(
                textAlign: TextAlign.center,
                text: TextSpan(children: [
                  TextSpan(
                      text:
                          '${UiConstants.UIElementsLanguage['ask_how_much_time_is_left'][helpController.language]}\n"',
                      style: Theme.of(context).textTheme.displaySmall!.copyWith(
                          color: Theme.of(context).colorScheme.secondary)),
                  TextSpan(
                      text:
                          '${UiConstants.UIElementsLanguage['how_much_time_left'][helpController.language]}"',
                      style: Theme.of(context).textTheme.displaySmall!.copyWith(
                          fontWeight: FontWeight.bold,
                          color: UiConstants.primaryColor)),
                ])),
            SizedBox(
              height: 20,
            ),
            RichText(
                textAlign: TextAlign.center,
                text: TextSpan(children: [
                  TextSpan(
                      text:
                          '${UiConstants.UIElementsLanguage['stop_your_timer'][helpController.language]}\n"',
                      style: Theme.of(context).textTheme.displaySmall!.copyWith(
                          color: Theme.of(context).colorScheme.secondary)),
                  TextSpan(
                      text:
                          '${UiConstants.UIElementsLanguage['cancel_timer'][helpController.language]}"',
                      style: Theme.of(context).textTheme.displaySmall!.copyWith(
                          fontWeight: FontWeight.bold,
                          color: UiConstants.primaryColor)),
                ])),
            RichText(
                textAlign: TextAlign.center,
                text: TextSpan(children: [
                  TextSpan(
                      text:
                          '${UiConstants.UIElementsLanguage['cancel_timer_named_intro'][helpController.language]}\n"',
                      style: Theme.of(context).textTheme.displaySmall!.copyWith(
                          color: Theme.of(context).colorScheme.secondary)),
                  TextSpan(
                      text:
                          '${UiConstants.UIElementsLanguage['cancel_timer_with_name'][helpController.language]}"',
                      style: Theme.of(context).textTheme.displaySmall!.copyWith(
                          fontWeight: FontWeight.bold,
                          color: UiConstants.primaryColor)),
                ])), // New Command: Set Timer with Name
            SizedBox(
              height: 20,
            ),
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                children: [
                  TextSpan(
                    text:
                        '${UiConstants.UIElementsLanguage['start_step_timer_by_saying'][helpController.language]}\n"',
                    style: Theme.of(context).textTheme.displaySmall!.copyWith(
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                  ),
                  TextSpan(
                    text:
                        '${UiConstants.UIElementsLanguage['start_step_timer'][helpController.language]}"',
                    style: Theme.of(context).textTheme.displaySmall!.copyWith(
                          fontWeight: FontWeight.bold,
                          color: UiConstants.primaryColor,
                        ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 20,
            ),

            RichText(
                textAlign: TextAlign.center,
                text: TextSpan(children: [
                  TextSpan(
                      text:
                          '${UiConstants.UIElementsLanguage['switch_to_protocol_by_saying'][helpController.language]}\n"',
                      style: Theme.of(context).textTheme.displaySmall!.copyWith(
                          color: Theme.of(context).colorScheme.secondary)),
                  TextSpan(
                      text:
                          "${UiConstants.UIElementsLanguage['switch_to_protocol'][helpController.language]}",
                      style: Theme.of(context).textTheme.displaySmall!.copyWith(
                          fontWeight: FontWeight.bold,
                          color: UiConstants.primaryColor)),
                  TextSpan(
                      text:
                          '"\n${UiConstants.UIElementsLanguage['with_the_protocol_number'][helpController.language]}',
                      style: Theme.of(context).textTheme.displaySmall!.copyWith(
                          color: Theme.of(context).colorScheme.secondary)),
                ])),
            SizedBox(
              height: 20,
            ),

            SizedBox(
              height: 20,
            ),
            Platform.isIOS
                ? RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(children: [
                      TextSpan(
                          text:
                              '${UiConstants.UIElementsLanguage['make_ascenscia_stop_speaking'][helpController.language]}\n"',
                          style: Theme.of(context)
                              .textTheme
                              .displaySmall!
                              .copyWith(
                                  color:
                                      Theme.of(context).colorScheme.secondary)),
                      TextSpan(
                          text:
                              '${UiConstants.UIElementsLanguage['stop_speaking']}"',
                          style: Theme.of(context)
                              .textTheme
                              .displaySmall!
                              .copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: UiConstants.primaryColor)),
                    ]))
                : Container(),
            SizedBox(
              height: 20,
            ),
            Platform.isIOS
                ? RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(children: [
                      TextSpan(
                          text:
                              '${UiConstants.UIElementsLanguage['stop_note_by_saying'][helpController.language]}\n"',
                          style: Theme.of(context)
                              .textTheme
                              .displaySmall!
                              .copyWith(
                                  color:
                                      Theme.of(context).colorScheme.secondary)),
                      TextSpan(
                          text:
                              '${UiConstants.UIElementsLanguage['stop_note']}"',
                          style: Theme.of(context)
                              .textTheme
                              .displaySmall!
                              .copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: UiConstants.primaryColor)),
                    ]))
                : Container()
          ],
        ),
      ),
    );
  }
}
