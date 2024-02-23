import 'dart:io';
import 'package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart';
import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/modules/experiment/views/components/experiment_tab.dart';
import 'package:ascenscia/app/modules/experiment/views/components/notes_tab.dart';
import 'package:ascenscia/app/modules/experiment/views/components/overlay_locked_screen.dart';
import 'package:ascenscia/app/modules/experiment/views/components/samples_tab.dart';
import 'package:ascenscia/app/modules/experiment/views/components/timeline_tab.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/services/notes_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/services/timeline_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/app/widgets/experiment_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:get/get.dart';
import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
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
  NotesService notesService = Get.find<NotesService>();
  final settingsService = Get.find<SettingsService>();
  int _bottomNavIndex = 0;
  var iconsExperimentHeaders = [Icons.info, Icons.swap_horiz_outlined];
  var textExperimentHeaders = ['Current experiment', 'Switch'];
  var iconList = [Icons.list, Icons.biotech, Icons.notes, Icons.timeline];
  var textList = ['Protocol', 'Samples', 'Notes', 'Timeline'];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Scaffold(
      drawer: Drawer(
        width: 200,
      child: Column(
        children: [
          DrawerHeader(
            child: Column(
              children:[
               Container(
                   //padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                border: Border.all(
                      width: 1.0,
                      color: Theme.of(context).colorScheme.background),
                  borderRadius:
                      BorderRadius.circular(10)),
              height: 80,
              width: 80,
              child: Image.asset(
                "assets/images/ascenscia_icon.png",
                fit: BoxFit.cover,
                height: double.infinity,
                width: double.infinity,
              )),
            ]),
            // decoration: BoxDecoration(
            //   color: Colors.transparent()
            // ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: iconsExperimentHeaders.length,
              itemBuilder: (context, index) {
                return ListTile(
                  leading: Icon(iconsExperimentHeaders[index]),
                  title: Text(textExperimentHeaders[index], style: Theme.of(context).textTheme.displaySmall,),
                  onTap: () {
                    // Handle tap on item
                    Navigator.pop(context); // Close the drawer
                  },
                );
              },
            ),
          ),
          Divider(),
          Expanded(
            flex: 4,
            child: Column(children: [
              ListView.builder(
              itemCount: iconList.length,
              itemBuilder: (context, index) {
                return ListTile(
                  leading: Icon(iconList[index]),
                  title: Text(textList[index], style: Theme.of(context).textTheme.displaySmall,),
                  onTap: () {
                    // Handle tap on item
                    _bottomNavIndex = index;
                    experimentController.changeTab(index);
                    refresh();
                    Navigator.pop(context); // Close the drawer
                  },
                );
              },
            ),

            ],)
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.exit_to_app),
            title: Text('Exit', style: Theme.of(context).textTheme.displaySmall,),
            onTap: () {
              // Handle exit action
              Navigator.pop(context); // Close the drawer
              // Add your exit logic here
            },
          ),
        ],
      ),
    ),
      floatingActionButton: _bottomNavIndex == 2
          ? _fab()
          : _bottomNavIndex == 3
              ? _shareButton()
              : _micButton(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      extendBody: true,
      //bottomNavigationBar: _animatedNavBar(),
      appBar: ExperimentAppBar(
        title: Text(
          textList[_bottomNavIndex],
          style: Theme.of(context).textTheme.displayMedium,
        ),
        // leading: Container(
        //     margin: EdgeInsets.fromLTRB(18, 12, 16, 12),
        //     child: ElevatedButton.icon(
        //       style: ElevatedButton.styleFrom(
        //         primary: Theme.of(context).colorScheme.surface,
        //       ),
        //       onPressed: () {
        //         experimentController.willExitExperiment();
        //       },
        //       icon: Icon(Icons.exit_to_app,
        //           color: Theme.of(context).colorScheme.secondary, size: 20.0),
        //       label: Text(
        //         "Exit",
        //         style: GoogleFonts.rubik(
        //             color: Theme.of(context).colorScheme.secondary,
        //             fontSize: 16,
        //             fontWeight: FontWeight.w400),
        //       ),
        //     )),
        actions: [
          IconButton(
              onPressed: () {
                Wakelock.enable();
                Get.dialog(LockedScreenOverlay());
              },
              icon: Icon(
                Icons.lock,
                color: Theme.of(context).colorScheme.primary,
              )),
          IconButton(
            icon: Icon(Icons.help_outline),
            color: Theme.of(context).colorScheme.primary,
            onPressed: () {
              Get.toNamed(Routes.HELP);
            },
          ),
        ],
      ),
      body: GetBuilder<ExperimentController>(
        builder: (_) => Container(
          padding: EdgeInsets.fromLTRB(0, 0, 0, 50),
          width: double.infinity,
          height: double.infinity,
          decoration:
              BoxDecoration(color: Theme.of(context).colorScheme.background),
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
                                ? Theme.of(context).disabledColor
                                : Theme.of(context).colorScheme.primary,
                            borderRadius: BorderRadius.circular(10)),
                        width: 110,
                        height: 40,
                        child: Row(
                          children: [
                            Container(
                              child: Icon(
                                Icons.timer,
                                color: Theme.of(context).colorScheme.background,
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
    ));
  }

  _fab() {
    return GetBuilder<ExperimentController>(
        builder: (experimentController) => SpeedDial(
              animatedIcon: AnimatedIcons.menu_close,
              foregroundColor: Theme.of(context).colorScheme.secondary,
              backgroundColor: Theme.of(context).colorScheme.surface,
              visible:
                  experimentController.selectingState == SelectingState.single
                      ? true
                      : false,
              children: settingsService.getDataPrivacy()
                  ? [
                      SpeedDialChild(
                          child: Icon(Icons.cloud_upload),
                          label: 'Upload notes',
                          foregroundColor:
                              Theme.of(context).colorScheme.secondary,
                          onTap: () => {
                                if (notesService.notes.length != 0 &&
                                    experimentController.selectingState !=
                                        SelectingState.multi)
                                  {experimentController.sendToEln()}
                              }),
                      SpeedDialChild(
                          child: Icon(Icons.camera_alt),
                          label: 'Add photo note',
                          foregroundColor:
                              Theme.of(context).colorScheme.secondary,
                          onTap: () => {
                                notesService.willMakePhoto(),
                                timelineService.photoTaken()
                              }),
                      SpeedDialChild(
                          child: Icon(Icons.star),
                          label: 'Summarize notes',
                          foregroundColor:
                              Theme.of(context).colorScheme.secondary,
                          onTap: () => {notesService.summarizeNotes()})
                    ]
                  : [
                      SpeedDialChild(
                          child: Icon(Icons.cloud_upload),
                          label: 'Upload notes',
                          foregroundColor:
                              Theme.of(context).colorScheme.secondary,
                          onTap: () => {
                                if (notesService.notes.length != 0 &&
                                    experimentController.selectingState !=
                                        SelectingState.multi)
                                  {experimentController.sendToEln()}
                              }),
                      SpeedDialChild(
                          child: Icon(Icons.camera_alt),
                          label: 'Add photo note',
                          foregroundColor:
                              Theme.of(context).colorScheme.secondary,
                          onTap: () => {notesService.willMakePhoto()}),
                    ],
            ));
  }

  _shareButton() {
    return GetBuilder<ExperimentController>(
        builder: (controller) => SpeedDial(
              animatedIcon: AnimatedIcons.menu_close,
              foregroundColor: Theme.of(context).colorScheme.secondary,
              backgroundColor: Theme.of(context).colorScheme.surface,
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
                    foregroundColor: Theme.of(context).colorScheme.secondary,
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
              backgroundColor: Theme.of(context).colorScheme.surface,
              elevation: 5,
              child: Icon(
                Icons.cloud_upload_outlined,
                color: notesService.notes.length == 0 ||
                        experimentController.selectingState ==
                            SelectingState.multi
                    ? Colors.grey
                    : Theme.of(context).colorScheme.secondary,
                size: 30,
              ),
              onPressed: () {
                if (notesService.notes.length == 0 ||
                    experimentController.selectingState ==
                        SelectingState.multi) {
                  return null;
                } else {
                  experimentController.sendToEln();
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
                  backgroundColor: Theme.of(context).colorScheme.surface,
                  child: Icon(
                    Icons.stop,
                    color: Theme.of(context).colorScheme.secondary,
                    size: 30,
                  ),
                )
              : experimentController.spinnerState
                  ? Stack(
                    alignment: Alignment.center,
                    children: <Widget>[
                      Positioned(child: 
                        Lottie.asset(
                          'assets/lottie/mic_pulse_lila.json',
                          height: 80,
                          width: 80),
                      ),
                      
                      Positioned(child: 
                      InkWell(
                      onLongPress: () =>
                          experimentController.manuallyStopIntentRecognizer(),
                      child: FloatingActionButton(
                        backgroundColor: Theme.of(context).colorScheme.surface,
                        elevation: 4,
                        child: settingsService.currentSettings.darkMode ? 
                        Lottie.asset('assets/lottie/mic_dark.json') : 
                        Lottie.asset('assets/lottie/mic_.json'),
                        onPressed: () {
                          if (experimentController.speechActive == true) {
                            experimentController.onStopTTSTap();
                          }
                        }, //params
                      ))
                      )
                    ],)                  
                  : FloatingActionButton(
                      backgroundColor: Theme.of(context).colorScheme.surface,
                      elevation: 5,
                      child: Icon(
                        Icons.mic,
                        color: Theme.of(context).colorScheme.secondary,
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
        backgroundColor: Theme.of(context).colorScheme.surface,
        splashColor: Theme.of(context).colorScheme.background,
        tabBuilder: (int index, bool isActive) {
          final color = isActive
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).indicatorColor.withOpacity(0.5);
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
                      badgeAnimation: badges.BadgeAnimation.scale(
                          animationDuration: Duration(milliseconds: 100)),
                      child: Icon(
                        iconList[index],
                        size: 24,
                        color: color,
                      ),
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
          selectedProtocolStep: experimentController.selectedStep);
    else if (experimentController.selectedIndex == 1) {
      return SamplesTab(
        samples: experimentController.samples,
        stateModel: experimentController.androidState,
      );
    } else if (experimentController.selectedIndex == 2) {
      return NotesTab(
        notes: notesService.notes,
        onTap: notesService.onNoteTap,
        onSendToEln: experimentController.sendToEln,
        onTranscribeAllNotes: notesService.transcribeAllNotes,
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
