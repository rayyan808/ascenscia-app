import 'dart:io';

import 'package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart';
import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/models/table_model.dart';
import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/modules/experiment/views/components/excel_preview_overlay.dart';
import 'package:ascenscia/app/modules/experiment/views/components/experiment_tab.dart';
import 'package:ascenscia/app/modules/experiment/views/components/notes_tab.dart';
import 'package:ascenscia/app/modules/experiment/views/components/overlay_locked_screen.dart';
import 'package:ascenscia/app/modules/experiment/views/components/protocol_webview.dart';
import 'package:ascenscia/app/modules/experiment/views/components/samples_tab.dart';
import 'package:ascenscia/app/modules/experiment/views/components/timeline_tab.dart';
import 'package:ascenscia/app/routes/app_routes.dart';
import 'package:ascenscia/app/services/notes_service.dart';
import 'package:ascenscia/app/services/platform_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/services/timeline_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/app/widgets/confirm_dialog.dart';
import 'package:ascenscia/app/widgets/experiment_app_bar.dart';
import 'package:ascenscia/main.dart';
import 'package:badges/badges.dart' as badges;
import 'package:flutter/material.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:wakelock/wakelock.dart';

class ExperimentView extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _ExperimentViewWithState();
  }
}

class _ExperimentViewWithState extends State<ExperimentView>
    with RestorationMixin {
  void refresh() {
    setState(() {});
  }

  TimelineService timelineService = getIt<TimelineService>();
  NotesService notesService = getIt<NotesService>();
  PlatformService platformService = getIt<PlatformService>();
  final settingsService = getIt<SettingsService>();
  late ExperimentController experimentController;

  RestorableInt _bottomNavIndex = RestorableInt(0);
  var iconsExperimentHeaders = [Icons.info];
  var iconList = [
    Icons.list,
    Icons.biotech,
    Icons.notes,
    Icons.timeline,
    Icons.inventory_sharp,
    Icons.table_view_outlined,
    Icons.calculate
  ];
  var textList = [
    'Protocols',
    'Samples',
    'Notes',
    'Timeline',
    'Original Protocol',
    'Tables',
    'Custom'
  ];
  var sciNoteTextList = [
    'Protocols',
    'Samples',
    'Notes',
    'Timeline',
    'Original Protocol',
    'Tables',
    'Custom'
  ];

  @override
  String? get restorationId => 'experiment_view';

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    registerForRestoration(_bottomNavIndex, 'bottomNavIndex');
  }

   @override
  void initState() {
    super.initState();
    //experimentController = ExperimentController(context); // Initialize once
  }
  

  @override
  Widget build(BuildContext context) {
    // Use ChangeNotifierProvider to manage ExperimentController instance
    return ChangeNotifierProvider(
      create: (_) => ExperimentController(context),
      child: Consumer<ExperimentController>(
        builder: (context, experimentController, _) {
          return PopScope(
              canPop: false,
              child: Builder(
                  builder: (controller) => SafeArea(
                      top: false,
                      bottom: false,
                      child: Scaffold(
                        drawer: Drawer(
                            backgroundColor:
                                Theme.of(context).colorScheme.surface,
                            width: 230,
                            child: SafeArea(
                              child: Column(
                                children: [
                                  Container(
                                    height: 120,
                                    child: DrawerHeader(
                                        child: Column(children: [
                                      Container(
                                          decoration: BoxDecoration(
                                              border: Border.all(
                                                  width: 1.0,
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .background),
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
                                    ])),
                                  ),
                                  Expanded(
                                    flex: 1,
                                    child: ListView.builder(
                                      itemCount: iconsExperimentHeaders.length,
                                      itemBuilder: (context, index) {
                                        return ListTile(
                                          //leading: Icon(iconsExperimentHeaders[index]),
                                          title: Text(
                                            experimentController.experimentName,
                                            style: Theme.of(context)
                                                .textTheme
                                                .displaySmall,
                                          ),
                                          onTap: () {
                                            // Handle tap on item
                                            Navigator.pop(
                                                context); // Close the drawer
                                          },
                                        );
                                      },
                                    ),
                                  ),
                                  Divider(),
                                  Expanded(
                                    flex: 5,
                                    child: ListView.builder(
                                      itemCount: iconList.length,
                                      itemBuilder: (context, index) {
                                        if (index == 0) {
                                          return ExpansionTile(
                                            leading: Icon(
                                              iconList[0],
                                              color:
                                                  _bottomNavIndex.value == index
                                                      ? Theme.of(context)
                                                          .colorScheme
                                                          .primary
                                                      : Theme.of(context)
                                                          .colorScheme
                                                          .secondary,
                                            ),
                                            iconColor:
                                                _bottomNavIndex.value == index
                                                    ? Theme.of(context)
                                                        .colorScheme
                                                        .primary
                                                    : Theme.of(context)
                                                        .colorScheme
                                                        .secondary,
                                            collapsedIconColor:
                                                _bottomNavIndex.value == index
                                                    ? Theme.of(context)
                                                        .colorScheme
                                                        .primary
                                                    : Theme.of(context)
                                                        .colorScheme
                                                        .secondary,
                                            title: Text(
                                              settingsService.getAPI() ==
                                                      "SciNote"
                                                  ? "Steps"
                                                  : textList[0],
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .displaySmall!
                                                  .copyWith(
                                                    color:
                                                        _bottomNavIndex.value ==
                                                                index
                                                            ? Theme.of(context)
                                                                .colorScheme
                                                                .primary
                                                            : Theme.of(context)
                                                                .colorScheme
                                                                .secondary,
                                                  ),
                                            ),
                                            children: [
                                              ListView.builder(
                                                  physics:
                                                      ClampingScrollPhysics(),
                                                  shrinkWrap: true,
                                                  itemCount:
                                                      experimentController
                                                          .protocolNamesList
                                                          .length,
                                                  itemBuilder:
                                                      (context, index) {
                                                    return ListTile(
                                                      title: Text(
                                                        experimentController
                                                                .protocolNamesList[
                                                            index],
                                                        style: Theme.of(context)
                                                            .textTheme
                                                            .displaySmall!
                                                            .copyWith(
                                                              color: experimentController
                                                                          .protocolIndex ==
                                                                      index
                                                                  ? Theme.of(
                                                                          context)
                                                                      .colorScheme
                                                                      .primary
                                                                  : Theme.of(
                                                                          context)
                                                                      .colorScheme
                                                                      .secondary,
                                                            ),
                                                      ),
                                                      onTap: () {
                                                        if (!experimentController
                                                            .spinnerState) {
                                                          if (_bottomNavIndex
                                                                  .value !=
                                                              0) {
                                                            _bottomNavIndex
                                                                .value = 0;
                                                            experimentController
                                                                .changeTab(0);
                                                          }
                                                          experimentController
                                                              .switchProtocols(
                                                                  index);
                                                          Navigator.pop(
                                                              context);
                                                          refresh();
                                                        }
                                                      },
                                                    );
                                                  })
                                            ],
                                          );
                                        } else if (index == 1) {
                                          return Visibility(
                                              visible: experimentController
                                                          .samples.length <
                                                      1
                                                  ? false
                                                  : true,
                                              child: ListTile(
                                                leading: Icon(iconList[index]),
                                                iconColor:
                                                    _bottomNavIndex.value ==
                                                            index
                                                        ? Theme.of(context)
                                                            .colorScheme
                                                            .primary
                                                        : Theme.of(context)
                                                            .colorScheme
                                                            .secondary,
                                                title: Text(textList[index],
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .displaySmall!
                                                        .copyWith(
                                                          color: _bottomNavIndex
                                                                      .value ==
                                                                  index
                                                              ? Theme.of(
                                                                      context)
                                                                  .colorScheme
                                                                  .primary
                                                              : Theme.of(
                                                                      context)
                                                                  .colorScheme
                                                                  .secondary,
                                                        )),
                                                onTap: () {
                                                  if (!experimentController
                                                      .spinnerState) {
                                                    _bottomNavIndex.value =
                                                        index;
                                                    experimentController
                                                        .changeTab(index);
                                                    refresh();
                                                    Navigator.pop(context);
                                                  }
                                                },
                                              ));
                                        } else if (index == 2) {
                                          return ListTile(
                                            leading: Icon(iconList[index]),
                                            iconColor: _bottomNavIndex == 2
                                                ? Theme.of(context)
                                                    .colorScheme
                                                    .primary
                                                : Theme.of(context)
                                                    .colorScheme
                                                    .secondary,
                                            trailing: Visibility(
                                                visible: experimentController
                                                            .untranscribedNotesBadge >
                                                        0
                                                    ? true
                                                    : false,
                                                child: Container(
                                                  padding: EdgeInsets.all(
                                                      8), // Adjust padding as needed
                                                  decoration: BoxDecoration(
                                                    color: Colors
                                                        .red, // Set badge background color
                                                    shape: BoxShape
                                                        .circle, // Set badge border radius
                                                  ),
                                                  child: Text(
                                                    experimentController
                                                        .untranscribedNotesBadge
                                                        .toString(), // Set badge text
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .displaySmall
                                                        ?.copyWith(
                                                            fontSize: 12,
                                                            color:
                                                                Colors.white),
                                                  ),
                                                )),
                                            title: Text(textList[index],
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .displaySmall!
                                                    .copyWith(
                                                      color: _bottomNavIndex ==
                                                              2
                                                          ? Theme.of(context)
                                                              .colorScheme
                                                              .primary
                                                          : Theme.of(context)
                                                              .colorScheme
                                                              .secondary,
                                                    )),
                                            onTap: () {
                                              // Handle tap on item
                                              if (!experimentController
                                                  .spinnerState) {
                                                _bottomNavIndex.value = index;
                                                experimentController
                                                    .changeTab(index);
                                                refresh();
                                                Navigator.pop(
                                                    context); // Close the drawer
                                              }
                                            },
                                          );
                                        } else if (index == 4) {
                                          return Visibility(
                                              visible: experimentController
                                                  .hasCalculatedValues,
                                              child: ListTile(
                                                leading: Icon(iconList[index]),
                                                iconColor: Theme.of(context)
                                                    .colorScheme
                                                    .secondary,
                                                title: Text(
                                                  textList[index],
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .displaySmall,
                                                ),
                                                onTap: () {
                                                  Navigator.pop(context);
                                                  Get.dialog(WebViewer(
                                                    experimentController:
                                                        experimentController,
                                                    settingsService:
                                                        settingsService,
                                                  )); // Close the drawer
                                                  // DO SOMETHING
                                                },
                                              ));
                                        } else if (index == 5) {
                                          return Visibility(
                                            visible:
                                                experimentController.hasTables,
                                            child: ExpansionTile(
                                              leading: Icon(
                                                iconList[5],
                                                color: _bottomNavIndex.value ==
                                                        index
                                                    ? Theme.of(context)
                                                        .colorScheme
                                                        .primary
                                                    : Theme.of(context)
                                                        .colorScheme
                                                        .secondary,
                                              ),
                                              iconColor:
                                                  _bottomNavIndex.value == index
                                                      ? Theme.of(context)
                                                          .colorScheme
                                                          .primary
                                                      : Theme.of(context)
                                                          .colorScheme
                                                          .secondary,
                                              collapsedIconColor:
                                                  _bottomNavIndex.value == index
                                                      ? Theme.of(context)
                                                          .colorScheme
                                                          .primary
                                                      : Theme.of(context)
                                                          .colorScheme
                                                          .secondary,
                                              title: Text(
                                                textList[5],
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .displaySmall!
                                                    .copyWith(
                                                      color: _bottomNavIndex
                                                                  .value ==
                                                              index
                                                          ? Theme.of(context)
                                                              .colorScheme
                                                              .primary
                                                          : Theme.of(context)
                                                              .colorScheme
                                                              .secondary,
                                                    ),
                                              ),
                                              children: [
                                                ListView.builder(
                                                    shrinkWrap: true,
                                                    itemCount:
                                                        experimentController
                                                            .tablesNamesList
                                                            .length,
                                                    itemBuilder:
                                                        (context, index) {
                                                      return ListTile(
                                                        title: Text(
                                                          experimentController
                                                                  .tablesNamesList[
                                                              index],
                                                          style:
                                                              Theme.of(context)
                                                                  .textTheme
                                                                  .displaySmall!
                                                                  .copyWith(
                                                                    color: Theme.of(
                                                                            context)
                                                                        .colorScheme
                                                                        .secondary,
                                                                  ),
                                                        ),
                                                        onTap: () async {
                                                          Navigator.pop(
                                                              context); // CLOSE THE DRAWER
                                                          final bool
                                                              confirmTableMode =
                                                              await Get.dialog(ConfirmDialog(
                                                                  title: DialogTitle
                                                                      .areYouSureBeta,
                                                                  content:
                                                                      DialogMessage
                                                                          .tableMode));
                                                          if (confirmTableMode) {
                                                            // Passing the value

                                                            TableModel
                                                                tableModel =
                                                                experimentController
                                                                    .getTableModel(
                                                                        index);
                                                            await experimentController
                                                                .openTable(
                                                                    tableModel,
                                                                    false,
                                                                    false);
                                                            await platformService
                                                                .stopProtocolMode();
                                                          }
                                                        },
                                                      );
                                                    })
                                              ],
                                            ),
                                          );
                                        } else if (index == 6) {
                                          // EXCEL SECTIONS
                                          return Visibility(
                                              visible: experimentController
                                                  .hasCustomSections,
                                              child: ListTile(
                                                leading: Icon(iconList[index]),
                                                iconColor: Theme.of(context)
                                                    .colorScheme
                                                    .secondary,
                                                title: Text(
                                                  textList[index],
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .displaySmall,
                                                ),
                                                onTap: () {
                                                  // DO SOMETHING
                                                  Navigator.pop(context);
                                                  Get.dialog(
                                                      ExcelPreviewOverlay(
                                                    experimentController:
                                                        experimentController,
                                                    settingsService:
                                                        settingsService,
                                                  ));
                                                },
                                              ));
                                        } else {
                                          return ListTile(
                                            leading: Icon(iconList[index]),
                                            iconColor:
                                                _bottomNavIndex.value == index
                                                    ? Theme.of(context)
                                                        .colorScheme
                                                        .primary
                                                    : Theme.of(context)
                                                        .colorScheme
                                                        .secondary,
                                            title: Text(textList[index],
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .displaySmall!
                                                    .copyWith(
                                                      color: _bottomNavIndex ==
                                                              index
                                                          ? Theme.of(context)
                                                              .colorScheme
                                                              .primary
                                                          : Theme.of(context)
                                                              .colorScheme
                                                              .secondary,
                                                    )),
                                            onTap: () {
                                              if (!experimentController
                                                  .spinnerState) {
                                                _bottomNavIndex.value = index;
                                                experimentController
                                                    .changeTab(index);
                                                refresh();
                                                Navigator.pop(
                                                    context); // Close the drawer
                                              }
                                            },
                                          );
                                        }
                                      },
                                    ),
                                  ),
                                  Divider(),
                                  ListTile(
                                    leading: Icon(Icons.help),
                                    iconColor:
                                        Theme.of(context).colorScheme.secondary,
                                    title: Text('Help',
                                        style: Theme.of(context)
                                            .textTheme
                                            .displaySmall!
                                            .copyWith(
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .secondary,
                                            )),
                                    onTap: () {
                                      Navigator.restorablePushNamed(
                                          context, Routes.HELP,
                                          arguments: HelpType.experiment);
                                    },
                                  ),
                                  ListTile(
                                    leading: Icon(Icons.exit_to_app),
                                    iconColor:
                                        Theme.of(context).colorScheme.secondary,
                                    title: Text('Leave Experiment',
                                        style: Theme.of(context)
                                            .textTheme
                                            .displaySmall!
                                            .copyWith(
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .secondary)),
                                    onTap: () {
                                      Navigator.pop(
                                          context); // Close the drawer
                                      experimentController.willExitExperiment();
                                    },
                                  ),
                                  Divider(),
                                ],
                              ),
                            )),
                        floatingActionButton:
                            experimentController.loadingState ==
                                    LoadingState.noInternet
                                ? Container()
                                : _bottomNavIndex.value == 2
                                    ? _fab(experimentController)
                                    : _bottomNavIndex.value == 3
                                        ? _shareButton(experimentController)
                                        : _micButton(experimentController),
                        floatingActionButtonLocation:
                            FloatingActionButtonLocation.centerFloat,
                        extendBody: true,
                        //bottomNavigationBar: _animatedNavBar(),
                        appBar: ExperimentAppBar(
                          title: Text(
                            textList[_bottomNavIndex.value],
                            style: Theme.of(context).textTheme.displayMedium,
                          ),
                          actions: [
                              IconButton(
                                onPressed: () {
                                  experimentController.screenLocked = true;
                                  Wakelock.enable();
                                  showDialog(
                                    context: context,
                                    barrierDismissible: false,
                                    builder: (context) => LockedScreenOverlay(
                                      experimentController: experimentController,
                                    ),
                                  );
                                },
                                icon: Icon(
                                  Icons.lock,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              ),
                          ],
                        ),
                        body: Builder(
                          builder: (_) => Container(
                            padding: EdgeInsets.fromLTRB(0, 0, 0, 50),
                            width: double.infinity,
                            height: double.infinity,
                            decoration: BoxDecoration(
                                color:
                                    Theme.of(context).colorScheme.background),
                            child: SafeArea(
                              child: Column(children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    experimentController.timerTime != 0
                                        ? _timer(
                                            experimentController,
                                            "Timer 1",
                                            experimentController.timerString,
                                            1,
                                            experimentController
                                                .timerOneExpanded)
                                        : Container(),
                                    experimentController.timerTimeTwo != 0
                                        ? _timer(
                                            experimentController,
                                            "Timer 2",
                                            experimentController.timerStringTwo,
                                            2,
                                            experimentController
                                                .timerTwoExpanded)
                                        : Container(),
                                    experimentController.timerTimeThree != 0
                                        ? _timer(
                                            experimentController,
                                            "Timer 3",
                                            experimentController
                                                .timerStringThree,
                                            3,
                                            experimentController
                                                .timerThreeExpanded)
                                        : Container(),
                                  ],
                                ),
                                Expanded(
                                    child: AnimatedSwitcher(
                                  duration: Duration(milliseconds: 300),
                                  child: _getChild(experimentController, context),
                                )),
                                experimentController.spinnerState
                                    ? Column(children: [
                                        Center(
                                            child: Text(
                                                experimentController
                                                        .speechActive
                                                    ? "Speaking.."
                                                    : experimentController
                                                            .stopButton
                                                        ? "Recording your note.."
                                                        : "Listening for commands..",
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .displaySmall!
                                                    .copyWith(fontSize: 12))),
                                        Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              GestureDetector(
                                                  onLongPress: () => {
                                                        // LOGIC FOR CANCELING HERE
                                                        if (experimentController
                                                            .stopButton)
                                                          {
                                                            experimentController
                                                                .onStopButtonTap()
                                                          }
                                                        else if (experimentController
                                                            .speechActive)
                                                          {
                                                            experimentController
                                                                .onStopTTSTap()
                                                          }
                                                        else
                                                          {
                                                            experimentController
                                                                .manuallyStopIntentRecognizer(),
                                                          }
                                                      },
                                                  child: SizedBox(
                                                      height: 100,
                                                      child: Lottie.asset(
                                                          'assets/lottie/sound_wave_2.json',
                                                          fit: BoxFit.fitWidth,
                                                          frameRate:
                                                              FrameRate.max)))
                                            ]),
                                        Center(
                                            child: Text(
                                                "Tap and hold the wave to cancel",
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .displaySmall!
                                                    .copyWith(fontSize: 10))),
                                      ])
                                    : Container(),
                              ]),
                            ),
                          ),
                        ),
                      ))));
        }));
  }

  _fab(ExperimentController experimentController) {
    return Builder(
        builder: (context) => Padding(
            padding: const EdgeInsets.only(bottom: 20.0),
            child: SpeedDial(
                animatedIcon: AnimatedIcons.menu_close,
                foregroundColor: Theme.of(context).colorScheme.secondary,
                backgroundColor: Theme.of(context).colorScheme.surface,
                visible: experimentController.showNotesFab(),
                children: [
                  ...[
                    if (notesService.notes.isNotEmpty)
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
                  ],
                  if (experimentController.currentAPI != "SciNote" ||
                      experimentController.currentAPI == "SciNote" &&
                          experimentController
                                  .protocolModel.descriptions[0].textContent !=
                              "NO PROTOCOL FOUND")
                    SpeedDialChild(
                        child: Icon(Icons.camera_alt),
                        label: 'Add photo note',
                        labelStyle: Theme.of(context).textTheme.bodyMedium,
                        foregroundColor:
                            Theme.of(context).colorScheme.secondary,
                        onTap: () => {experimentController.willMakePhoto()}),
                  ...[
                    if (notesService.notes.length > 1 &&
                        settingsService.getDataPrivacy())
                      SpeedDialChild(
                          child: Icon(Icons.star),
                          label: 'Summarize notes',
                          labelStyle: Theme.of(context).textTheme.bodyMedium,
                          foregroundColor:
                              Theme.of(context).colorScheme.secondary,
                          onTap: () => {notesService.summarizeNotes()})
                  ],
                ])));
  }

  _shareButton(ExperimentController experimentController) {
    return Builder(
        builder: (controller) => Padding(
            padding: const EdgeInsets.only(bottom: 20.0),
            child: SpeedDial(
              animatedIcon: AnimatedIcons.menu_close,
              foregroundColor: Theme.of(context).colorScheme.secondary,
              backgroundColor: Theme.of(context).colorScheme.surface,
              children: [
                SpeedDialChild(
                    child: Icon(Icons.delete),
                    label: 'Delete Timeline',
                    foregroundColor: UiConstants.redAccent,
                    onTap: () => {experimentController.deleteTimelineEvents()}),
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
            )));
  }

  _micButton(ExperimentController experimentController) {
    return Builder(
        builder: (context) => Padding(
            padding: const EdgeInsets.only(bottom: 20.0),
            child: Visibility(
              visible: experimentController.spinnerState == true ? false : true,
              child: _bottomNavIndex.value == 2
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
                          backgroundColor:
                              Theme.of(context).colorScheme.surface,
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
                                Positioned(
                                    child: InkWell(
                                        onLongPress: () => experimentController
                                            .manuallyStopIntentRecognizer(),
                                        child: FloatingActionButton(
                                          backgroundColor: Theme.of(context)
                                              .colorScheme
                                              .surface,
                                          elevation: 4,
                                          child: settingsService
                                                  .currentSettings.darkMode
                                              ?
                                              // TODO: remove asset when refactored
                                              Lottie.asset(
                                                  'assets/lottie/speaking_wave.json')
                                              : Lottie.asset(
                                                  'assets/lottie/speaking_wave.json'),
                                          onPressed: () {
                                            if (experimentController
                                                    .speechActive ==
                                                true) {
                                              experimentController
                                                  .onStopTTSTap();
                                            }
                                          }, //params
                                        )))
                              ],
                            )
                          : FloatingActionButton(
                              backgroundColor:
                                  Theme.of(context).colorScheme.surface,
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
            )));
  }

  _animatedNavBar(ExperimentController experimentController) {
    return Builder(
      builder: (context) => experimentController.loadingState ==
              LoadingState.noInternet
          ? Container(
              height: 5,
            )
          : AnimatedBottomNavigationBar.builder(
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
                    index == 2 &&
                            experimentController.untranscribedNotesBadge > 0
                        ? badges.Badge(
                            showBadge:
                                experimentController.untranscribedNotesBadge ==
                                        0
                                    ? false
                                    : true,
                            badgeContent: Text(
                                experimentController.untranscribedNotesBadge ==
                                        0
                                    ? ""
                                    : experimentController
                                        .untranscribedNotesBadge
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
                    index != 2 ||
                            experimentController.untranscribedNotesBadge == 0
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
                        style: GoogleFonts.openSans(
                            color: color,
                            fontSize: 12,
                            fontWeight: FontWeight.w600),
                      ),
                    )
                  ],
                );
              },
              height: 70,
              activeIndex: _bottomNavIndex.value,
              gapLocation: GapLocation.center,
              notchSmoothness: NotchSmoothness.defaultEdge,
              onTap: !experimentController.stopButton &&
                      !experimentController.spinnerState
                  ? (index) => {
                        (setState(() {
                          _bottomNavIndex.value = index;
                          experimentController.changeTab(index);
                        }))
                      }
                  : (int) {},
              itemCount: 4,
              //other params
            ),
    );
  }

  _getChild(ExperimentController experimentController, BuildContext context) {
    // print(experimentController.protocolModel);
    if (experimentController.selectedIndex == 0)
      return ExperimentTab(
        context: context,
        api: experimentController.currentAPI,
        emptyProtocol: experimentController.emptyProtocol,
        experimentName: experimentController.experimentName,
        overrideWakeword: experimentController.onMicTap,
        protocol: Platform.isAndroid
            ? experimentController.androidState.protocol
            : experimentController.protocolModel,
        getProtocols: experimentController
            .loadProtocol, //@TODO: confirm application still works after moving to state model
        selectedProtocolStep: experimentController.selectedStep,
        settingsService: settingsService,
        platformService: platformService, loadingState: experimentController.loadingState,
      );
    else if (experimentController.selectedIndex == 1) {
      return SamplesTab(
        samples: experimentController.samples,
        stateModel: experimentController.androidState,
      );
    } else if (experimentController.selectedIndex == 2) {
      return NotesTab(
        context: context,
        notes: notesService.notes,
        onTap: notesService.onNoteTap,
        onSendToEln: experimentController.sendToEln,
        onTranscribeAllNotes: notesService.transcribeAllNotes,
        sendToElnState: experimentController.sendToElnState,
        transcriptionState: experimentController.transcriptionState,
        selectingState: experimentController.selectingState,
        summarizingState: experimentController.summarizingState,
        protocolizingState: experimentController.protocolizingState,
        cancelMultiSelect: experimentController.cancelMultiSelect,
        experimentController: experimentController,
        settingsService: settingsService,
        notesService: notesService,
      );
    }
    return TimelineTab(
      context: context,
      events: timelineService.events,
      transcriptionState: experimentController.transcriptionState,
      experimentController: experimentController,
    );
  }

  // _timer(String timerTitle, String timerTimeString, BuildContext context){
  //   return Container(
  //      padding: EdgeInsets.fromLTRB(10, 5, 10, 5),
  //      margin: EdgeInsets.fromLTRB(5, 0, 5, 0),
  //      alignment: Alignment.center,
  //                           decoration: BoxDecoration(
  //                              color: Theme.of(context).colorScheme.primary,
  //                               borderRadius: BorderRadius.circular(10)),
  //                           // width: 110,
  //                           // height: 40,
  //     child: Column(
  //       children:
  //         [
  //           Container(child: Text(timerTitle, style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.white),)),
  //           Container( child:
  //                                   Text(timerTimeString,
  //                                       style: GoogleFonts.openSans(
  //                                           color: Colors.white,
  //                                           fontSize: 20,
  //                                           fontWeight: FontWeight.w600)),
  //                         )]),
  //   );
  // }

  _timer(ExperimentController experimentController, timerTitle,
      String timerTimeString, int index, bool _isExpanded) {
    return Builder(
        builder: (context) => Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onLongPress: () {
                    if (!experimentController.speechActive &&
                        !experimentController.spinnerState) {
                      experimentController.setTimerExpansion(index);
                    }
                  },
                  child: AnimatedContainer(
                    duration: Duration(milliseconds: 200),
                    padding: EdgeInsets.fromLTRB(10, 5, 10, 5),
                    margin: EdgeInsets.fromLTRB(0, 0, 5, 0),
                    decoration: BoxDecoration(
                        color: _isExpanded
                            ? UiConstants.redAccent
                            : Theme.of(context).colorScheme.primary,
                        borderRadius: BorderRadius.circular(10)),
                    child: Row(children: [
                      _isExpanded
                          ? GestureDetector(
                              onTap: () => {
                                    experimentController.cancelTimer(index),
                                  },
                              child: Icon(
                                Icons.cancel,
                                color: Colors.white,
                              ))
                          : Container(),
                      _isExpanded
                          ? SizedBox(
                              width: 5,
                            )
                          : Container(),
                      Column(children: [
                        Container(
                            child: Text(
                          timerTitle,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium!
                              .copyWith(color: Colors.white),
                        )),
                        Container(
                          child: Text(timerTimeString,
                              style: GoogleFonts.openSans(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600)),
                        )
                      ]),
                    ]),
                  ),
                )
              ],
            ));
  }
}
