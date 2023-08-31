import 'dart:io';
import 'package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart';
import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/modules/experiment/views/components/experiment_tab.dart';
import 'package:elementa/app/modules/experiment/views/components/notes_tab.dart';
import 'package:elementa/app/modules/experiment/views/components/overlay_locked_screen.dart';
import 'package:elementa/app/modules/experiment/views/components/samples_tab.dart';
import 'package:elementa/app/modules/experiment/views/components/timeline_tab.dart';
import 'package:elementa/app/routes/app_pages.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:elementa/app/services/timeline_service.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:elementa/app/widgets/experiment_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:get/get.dart';
import 'package:elementa/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:badges/badges.dart' as badges;
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:share_plus/share_plus.dart';
import 'package:wakelock/wakelock.dart';

class ExperimentView extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _ExperimentViewWithState();
  }
}

class _ExperimentViewWithState extends State<ExperimentView> {
  void refresh() {
    setState(() {});
  }

  ExperimentController experimentController = Get.find<ExperimentController>();
  TimelineService timelineService = Get.find<TimelineService>();
  final settingsService = Get.find<SettingsService>();
  int _bottomNavIndex = 0;
  var iconList = [Icons.list, Icons.biotech, Icons.notes, Icons.timeline];
  var textList = ['Protocol', 'Samples', 'Notes', 'Timeline'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: _bottomNavIndex == 2
          ? _fab()
          : _bottomNavIndex == 3
              ? _shareButton()
              : _micButton(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      extendBody: true,
      bottomNavigationBar: _animatedNavBar(),
      appBar: ExperimentAppBar(
        title: Text(
          textList[_bottomNavIndex],
          style: Theme.of(context).textTheme.headline1,
        ),
        leading: Container(
            margin: EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                primary: Colors.white,
              ),
              onPressed: () {
                experimentController.willExitExperiment();
              },
              icon: Icon(Icons.exit_to_app,
                  color: UiConstants.secondaryColor, size: 20.0),
              label: Text(
                "Exit",
                style: GoogleFonts.karla(
                    color: UiConstants.secondaryColor,
                    fontWeight: FontWeight.w600),
              ),
            )),
        actions: [
          IconButton(
              onPressed: () {
                Wakelock.enable();
                Get.dialog(LockedScreenOverlay());
              },
              icon: Icon(
                Icons.lock,
                color: UiConstants.primaryColor,
              )),
          IconButton(
            icon: Icon(Icons.help_outline),
            color: UiConstants.primaryColor,
            onPressed: () {
              Get.toNamed(Routes.HELP);
            },
          ),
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
                experimentController.timerTime != 0
                    ? SizedBox(
                        height: 5,
                      )
                    : Container(),
                experimentController.timerTime != 0
                    ? Container(
                        alignment: Alignment.center,
                        padding: EdgeInsets.fromLTRB(10, 5, 10, 5),
                        decoration: BoxDecoration(
                            color: experimentController.timerTime == 0
                                ? UiConstants.primaryColorFaded
                                : UiConstants.primaryColor,
                            borderRadius: BorderRadius.circular(10)),
                        width: 110,
                        height: 40,
                        child: Row(
                          children: [
                            Container(
                              child: Icon(
                                Icons.timer,
                                color: UiConstants.backgroundColor,
                              ),
                            ),
                            SizedBox(
                              width: 5,
                            ),
                            experimentController.timerTime == 0
                                ? Text("Inactive",
                                    style: GoogleFonts.karla(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600))
                                : Text("${experimentController.timerString}",
                                    style: GoogleFonts.karla(
                                        color: Colors.white,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w600)),
                          ],
                        ),
                      )
                    : Container(),

                // Divider(),
                // DefaultTabController(
                //     length: 3,
                //     child:
                //     IgnorePointer(
                //         ignoring: experimentController.spinnerStop,
                //         child: TabBar(
                //       indicatorColor: UiConstants.primaryColor,
                //       labelColor: UiConstants.secondaryColor,
                //       labelStyle: Theme.of(context)
                //           .textTheme
                //           .headline1!
                //           .copyWith(fontSize: 13),
                //       indicatorWeight: 5,
                //       onTap: (index) {
                //           experimentController.changeTab(index);
                //       },
                //       tabs: [
                //         Tab(
                //           text: "PROTOCOL",
                //         ),
                //         Tab(
                //           text: "SAMPLES",
                //         ),
                //         Tab(
                //           // WHILE NOTES ARE BEING TRANSCRIBED, SHOW SPINNER
                //           icon: Badge(
                //             showBadge: experimentController.untranscribedNotesBadge == 0 ? false : true,
                //             badgeContent:
                //             Text( experimentController.untranscribedNotesBadge == 0 ? "" : experimentController.untranscribedNotesBadge.toString(),
                //                 style: const TextStyle(color: Colors.white, fontSize: 13)),
                //             child: Text("NOTES"),
                //             animationType: BadgeAnimationType.scale,
                //             animationDuration: Duration(milliseconds: 100),
                //             position: BadgePosition.topEnd(end: -14, top: -12),
                //           ),
                //         )
                //       ],
                //     )),
                // ),
                // SizedBox(
                //   height: 20,
                // ),
                Expanded(
                    child: AnimatedSwitcher(
                  duration: Duration(milliseconds: 300),
                  child: _getChild(),
                )),
              ],
            ),
          ),
        ),
      ),
    );
  }

  _fab() {
    return SpeedDial(
      animatedIcon: AnimatedIcons.menu_close,
      foregroundColor: UiConstants.secondaryColor,
      backgroundColor: Colors.white,
      children: experimentController
              .settingsService.currentSettings.isDataPrivate
          ? [
              SpeedDialChild(
                  child: Icon(Icons.cloud_upload),
                  label: 'Upload notes',
                  foregroundColor: UiConstants.secondaryColor,
                  onTap: () => {
                        if (experimentController.notesHandler.notes.length !=
                                0 &&
                            experimentController.selectingState !=
                                SelectingState.multi)
                          {experimentController.notesHandler.sendToEln()}
                      }),
              SpeedDialChild(
                  child: Icon(Icons.camera_alt),
                  label: 'Add photo note',
                  foregroundColor: UiConstants.secondaryColor,
                  onTap: () =>
                      {experimentController.notesHandler.willMakePhoto()}),
              SpeedDialChild(
                  child: Icon(Icons.star),
                  label: 'Summarize notes',
                  foregroundColor: UiConstants.secondaryColor,
                  onTap: () =>
                      {experimentController.notesHandler.summarizeNotes()})
            ]
          : [
              SpeedDialChild(
                  child: Icon(Icons.cloud_upload),
                  label: 'Upload notes',
                  foregroundColor: UiConstants.secondaryColor,
                  onTap: () => {
                        if (experimentController.notesHandler.notes.length !=
                                0 &&
                            experimentController.selectingState !=
                                SelectingState.multi)
                          {experimentController.notesHandler.sendToEln()}
                      }),
              SpeedDialChild(
                  child: Icon(Icons.camera_alt),
                  label: 'Add photo note',
                  foregroundColor: UiConstants.secondaryColor,
                  onTap: () =>
                      {experimentController.notesHandler.willMakePhoto()}),
            ],
    );
  }

  _shareButton() {
    return GetBuilder<ExperimentController>(
        builder: (controller) => SpeedDial(
              animatedIcon: AnimatedIcons.menu_close,
              foregroundColor: UiConstants.secondaryColor,
              backgroundColor: Colors.white,
              children: [
                SpeedDialChild(
                    child: Icon(Icons.delete),
                    label: 'Delete Timeline',
                    foregroundColor: UiConstants.redAccent,
                    onTap: () => {
                          timelineService.events = [],
                          experimentController.update()
                        }),
                SpeedDialChild(
                    child: Icon(Icons.share),
                    label: 'Share Timeline',
                    foregroundColor: UiConstants.secondaryColor,
                    onTap: () => {
                          if (Platform.isAndroid)
                            {Share.share(timelineService.timelineText())}
                          else
                            {
                              Share.share(timelineService.timelineText(),
                                  sharePositionOrigin:
                                      Rect.fromLTWH(0, 0, 2, 2 / 2))
                            }
                        }),
              ],
            ));
  }

  _micButton() {
    return GetBuilder<ExperimentController>(
      builder: (controller) => _bottomNavIndex == 2
          ? FloatingActionButton(
              backgroundColor: Colors.white,
              elevation: 5,
              child: Icon(
                Icons.cloud_upload_outlined,
                color: experimentController.notesHandler.notes.length == 0 ||
                        experimentController.selectingState ==
                            SelectingState.multi
                    ? Colors.grey
                    : UiConstants.secondaryColor,
                size: 30,
              ),
              onPressed: () {
                if (experimentController.notesHandler.notes.length == 0 ||
                    experimentController.selectingState ==
                        SelectingState.multi) {
                  return null;
                } else {
                  experimentController.notesHandler.sendToEln();
                }
              },
              //params
            )
          : experimentController.stopButton
              ? FloatingActionButton(
                  elevation: 5,
                  onPressed: () {
                    experimentController.onStopButtonTap();
                  },
                  tooltip: 'mic',
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.stop,
                    color: UiConstants.secondaryColor,
                    size: 30,
                  ),
                )
              : experimentController.spinnerState
                  ? InkWell(
                      onLongPress: () =>
                          experimentController.manuallyStopIntentRecognizer(),
                      child: FloatingActionButton(
                        backgroundColor: Colors.white,
                        elevation: 5,
                        child: Lottie.asset('assets/lottie/mic_.json'),
                        onPressed: () {
                          if (experimentController.speechActive == true) {
                            experimentController.onStopTTSTap();
                          }
                        }, //params
                      ))
                  : FloatingActionButton(
                      backgroundColor: Colors.white,
                      elevation: 5,
                      child: Icon(
                        Icons.mic,
                        color: UiConstants.secondaryColor,
                        size: 30,
                      ),
                      onPressed: () {
                        experimentController.onMicTap();
                      },
                      //params
                    ),
    );
  }

  _animatedNavBar() {
    return GetBuilder<ExperimentController>(
      builder: (controller) => AnimatedBottomNavigationBar.builder(
        splashColor: UiConstants.backgroundColor,
        tabBuilder: (int index, bool isActive) {
          final color = isActive
              ? UiConstants.primaryColor
              : UiConstants.informationTextColor.withOpacity(0.5);
          return Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              index == 2 && experimentController.untranscribedNotesBadge > 0
                  ? badges.Badge(
                      showBadge:
                          experimentController.untranscribedNotesBadge == 0
                              ? false
                              : true,
                      badgeContent: Text(
                          experimentController.untranscribedNotesBadge == 0
                              ? ""
                              : experimentController.untranscribedNotesBadge
                                  .toString(),
                          style: const TextStyle(
                              color: Colors.white, fontSize: 8)),
                      animationType: badges.BadgeAnimationType.scale,
                      child: Icon(
                        iconList[index],
                        size: 24,
                        color: color,
                      ),
                      animationDuration: Duration(milliseconds: 100),
                      position: badges.BadgePosition.topEnd(),
                    )
                  : Container(),
              index != 2 || experimentController.untranscribedNotesBadge == 0
                  ? Icon(
                      iconList[index],
                      size: 24,
                      color: color,
                    )
                  : Container(),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  textList[index],
                  maxLines: 1,
                  style: GoogleFonts.karla(
                      color: color, fontSize: 12, fontWeight: FontWeight.w600),
                ),
              )
            ],
          );
        },
        height: 70,
        activeIndex: _bottomNavIndex,
        gapLocation: GapLocation.center,
        notchSmoothness: NotchSmoothness.defaultEdge,
        onTap: !experimentController.stopButton &&
                !experimentController.spinnerState
            ? (index) => {
                  (setState(() => {
                        _bottomNavIndex = index,
                        experimentController.changeTab(index)
                      }))
                }
            : (int) {},
        itemCount: 4,
        //other params
      ),
    );
  }

  _getChild() {
    if (experimentController.selectedIndex == 0)
      return ExperimentTab(
          emptyProtocol: experimentController.emptyProtocol,
          experimentName: experimentController.experimentName,
          overrideWakeword: experimentController.onMicTap,
          protocol: Platform.isAndroid
              ? experimentController.androidState.protocol
              : experimentController.protocolModel,
          loadingstate: experimentController.loadingState,
          getProtocols: experimentController
              .loadProtocol, //@TODO: confirm application still works after moving to state model
          selectedProtocol: experimentController.selectedStep);
    else if (experimentController.selectedIndex == 1) {
      return SamplesTab(
        samples: experimentController.samples,
        stateModel: experimentController.androidState,
      );
    } else if (experimentController.selectedIndex == 2) {
      return NotesTab(
        notes: experimentController.notesHandler.notes,
        onTap: experimentController.notesHandler.onNoteTap,
        onSendToEln: experimentController.notesHandler.sendToEln,
        onTranscribeAllNotes:
            experimentController.notesHandler.transcribeAllNotes,
        sendToElnState: experimentController.sendToElnState,
        transcriptionState: experimentController.transcriptionState,
        selectingState: experimentController.selectingState,
        summarizingState: experimentController.summarizingState,
        cancelMultiSelect: experimentController.cancelMultiSelect,
      );
    }
    return TimelineTab(
      events: timelineService.events,
      transcriptionState: experimentController.transcriptionState,
    );
  }
}
