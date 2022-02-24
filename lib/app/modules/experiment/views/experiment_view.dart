import 'dart:io';

import 'package:elementa/app/modules/experiment/views/components/experiment_tab.dart';
import 'package:elementa/app/modules/experiment/views/components/notes_tab.dart';
import 'package:elementa/app/modules/experiment/views/components/overlay_locked_screen.dart';
import 'package:elementa/app/modules/experiment/views/components/samples_tab.dart';
import 'package:elementa/app/routes/app_pages.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:elementa/app/widgets/main_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:elementa/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:badges/badges.dart';
import 'package:wakelock/wakelock.dart';

class ExperimentView extends StatelessWidget {
  final experimentController = Get.find<ExperimentController>();
  final settingsService = Get.find<SettingsService>();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MainAppBAar(
        title: Text(
          'Overview',
          style: Theme.of(context).textTheme.headline1,
        ),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: Colors.black,
          ), //BACK BUTTON
          onPressed: () async {
            await experimentController.willExitExperiment();
            //Get.toNamed(Routes.HOME); //@TOOD: Verify result param
          },
        ),
        actions: [
          //Only show if settingsService.getLockscreenOverlay() == true
          settingsService.getLockscreenOverlay()?
          IconButton(
            icon: Icon(
              Icons.lock,
              color: UiConstants.primaryColor,
            ),
            onPressed: () {
              Wakelock.enable();
              Get.dialog(LockedScreenOverlay());
            },
          ): Container(),
          IconButton(
            icon: Icon(
              Icons.help_outline,
              color: UiConstants.primaryColor,
            ),
            onPressed: () async {
              Get.toNamed(Routes.HELP);
            },
          )
        ],
      ),
      body: GetBuilder<ExperimentController>(
        builder: (_) => Container(
          padding: EdgeInsets.all(0),
          width: double.infinity,
          height: double.infinity,
          decoration:
              BoxDecoration(gradient: UiConstants.mainBackgroundGradient),
          child: SafeArea(
            child: Column(
              children: [
                Divider(),
                DefaultTabController(
                    length: 3,
                    child:
                    IgnorePointer(
                        ignoring: experimentController.spinnerStop,
                        child: TabBar(
                      indicatorColor: UiConstants.primaryColor,
                      labelColor: UiConstants.secondaryColor,
                      labelStyle: Theme.of(context)
                          .textTheme
                          .headline1!
                          .copyWith(fontSize: 13),
                      indicatorWeight: 5,
                      onTap: (index) {
                          experimentController.changeTab(index);
                      },
                      tabs: [
                        Tab(
                          text: "PROTOCOL",
                        ),
                        Tab(
                          text: "SAMPLES",
                        ),
                        Tab(
                          // WHILE NOTES ARE BEING TRANSCRIBED, SHOW SPINNER
                          icon: Badge(
                            showBadge: experimentController.untranscribedNotesBadge == 0 ? false : true,
                            badgeContent:
                            Text( experimentController.untranscribedNotesBadge == 0 ? "" : experimentController.untranscribedNotesBadge.toString(),
                                style: const TextStyle(color: Colors.white, fontSize: 13)),
                            child: Text("NOTES"),
                            animationType: BadgeAnimationType.scale,
                            animationDuration: Duration(milliseconds: 100),
                            position: BadgePosition.topEnd(end: -14, top: -12),
                          ),
                        )
                      ],
                    )),
                ),
                SizedBox(
                  height: 20,
                ),
                Expanded(
                    child: AnimatedSwitcher(
                  duration: Duration(milliseconds: 300),
                  child: _getChild(),
                ))
              ],
            ),
          ),
        ),
      ),
    );
  }

  _getChild() {
    if (experimentController.selectedIndex == 0)
      return ExperimentTab(
          overrideWakeword : experimentController.onMicTap,
          protocols: Platform.isAndroid ? experimentController.androidState.protocols : experimentController.protocols,
          loadingstate: experimentController.loadingState,
          getProtocols: experimentController.getProtocols, //@TODO: confirm application still works after moving to state model
          selectedProtocol: experimentController.selectedStep);
    else if (experimentController.selectedIndex == 1){
      return SamplesTab(
        samples: experimentController.samples,
        stateModel: experimentController.androidState,
      );
    }
    return NotesTab(
      notes: experimentController.notes,
      onTap: experimentController.onNoteTap,
      onSendToEln: experimentController.sendToEln,
      onTranscribeAllNotes: experimentController.transcribeAllNotes,
      sendToElnState: experimentController.sendToElnState,
      transcriptionState: experimentController.transcriptionState,
      selectingState: experimentController.selectingState,
      cancelMultiSelect: experimentController.cancelMultiSelect,
    );
  }
}
