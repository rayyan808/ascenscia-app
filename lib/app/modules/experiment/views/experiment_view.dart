import 'dart:io';
import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/models/experiment_model.dart';
import 'package:ascenscia/app/data/models/protocol_model.dart';
import 'package:ascenscia/app/data/models/table_model.dart';
import 'package:ascenscia/app/data/models/timer_model.dart';
import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/modules/experiment/controllers/timer_controller.dart';
import 'package:ascenscia/app/modules/experiment/state/experiment_state.dart';
import 'package:ascenscia/app/modules/experiment/state/timer_state.dart';
import 'package:ascenscia/app/modules/experiment/views/components/excel_preview_overlay.dart';
import 'package:ascenscia/app/modules/experiment/views/components/experiment_tab.dart';
import 'package:ascenscia/app/modules/experiment/views/components/notes_tab.dart';
import 'package:ascenscia/app/modules/experiment/views/components/overlay_locked_screen.dart';
import 'package:ascenscia/app/modules/experiment/views/components/protocol_webview.dart';
import 'package:ascenscia/app/modules/experiment/views/components/samples_tab.dart';
import 'package:ascenscia/app/modules/experiment/views/components/timeline_tab.dart';
import 'package:ascenscia/app/modules/table/views/table_view.dart';
import 'package:ascenscia/app/routes/app_routes.dart';
import 'package:ascenscia/app/services/audio_service.dart';
import 'package:ascenscia/app/services/notes_service.dart';
import 'package:ascenscia/app/services/platform_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/services/timeline_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/app/widgets/confirm_dialog.dart';
import 'package:ascenscia/app/widgets/experiment_app_bar.dart';
import 'package:ascenscia/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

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
  AudioService audioService = getIt<AudioService>();
  PlatformService platformService = getIt<PlatformService>();
  final settingsService = getIt<SettingsService>();

  late ExperimentController experimentController;
  late TimerController timerController;
  final RestorableExperimentState experimentState =
      RestorableExperimentState(ExperimentControllerState());
  final RestorableTimerState timerState = RestorableTimerState(TimerState());

  //RestorableInt experimentState.value.selectedIndex = RestorableInt(0);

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

  late List<ProtocolModel> protocols;
  late List<TableModel> tables;
  RestorableBool hasRestored = RestorableBool(false);

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    //registerForRestoration(experimentState.value.selectedIndex, 'bottomNavIndex');
    registerForRestoration(experimentState, 'experiment_state');
    registerForRestoration(timerState, 'timer_state');
    registerForRestoration(hasRestored, 'has_restored');
    if (initialRestore && !hasRestored.value) {
      debugPrint(
          "First run of experiment (hasRestored = ${hasRestored.value})");
      hasRestored.value = true;
      final routeArgument = ModalRoute.of(context)!.settings.arguments;
      if (routeArgument != null) {
        debugPrint("Route argument provided");
        experimentState.value.experimentModel =
            ExperimentModel.fromJson(routeArgument as Map<String, dynamic>);
      } else {
        debugPrint("Restoration of experiment (initialRestore = false)");
        experimentState.value = experimentState.value;
        timerState.value = timerState.value;
      }
    }
    experimentController =
        ExperimentController(context, experimentState, initialRestore);
    timerController = TimerController(timerState);
    timerController.restoreTimers(settingsService.getTTSLanguage());
  }

  @override
  void didUpdateWidget(covariant oldWidget) {
    super.didUpdateWidget(oldWidget);
    timerState.value = timerState.value;
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    protocols = experimentState.value.experimentModel.protocols;
    tables = experimentState.value.experimentModel.tables;
    return MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: experimentController),
          ChangeNotifierProvider.value(value: timerController),
        ],
        child: Consumer2<ExperimentController, TimerController>(
            builder: (context, experimentController, timerController, _) {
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
                                            experimentState
                                                .value.experimentModel.name,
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
                                              color: experimentState.value
                                                          .selectedIndex ==
                                                      index
                                                  ? Theme.of(context)
                                                      .colorScheme
                                                      .primary
                                                  : Theme.of(context)
                                                      .colorScheme
                                                      .secondary,
                                            ),
                                            iconColor: experimentState
                                                        .value.selectedIndex ==
                                                    index
                                                ? Theme.of(context)
                                                    .colorScheme
                                                    .primary
                                                : Theme.of(context)
                                                    .colorScheme
                                                    .secondary,
                                            collapsedIconColor: experimentState
                                                        .value.selectedIndex ==
                                                    index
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
                                                    color: experimentState.value
                                                                .selectedIndex ==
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
                                                  itemCount: protocols.length,
                                                  itemBuilder:
                                                      (context, index) {
                                                    return ListTile(
                                                      title: Text(
                                                        protocols[index].name,
                                                        style: Theme.of(context)
                                                            .textTheme
                                                            .displaySmall!
                                                            .copyWith(
                                                              color: experimentState
                                                                          .value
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
                                                        if (!experimentState
                                                            .value
                                                            .spinnerState) {
                                                          if (experimentState
                                                                  .value
                                                                  .selectedIndex !=
                                                              0) {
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
                                              visible: experimentState.value
                                                          .samples.length <
                                                      1
                                                  ? false
                                                  : true,
                                              child: ListTile(
                                                leading: Icon(iconList[index]),
                                                iconColor: experimentState.value
                                                            .selectedIndex ==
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
                                                          color: experimentState
                                                                      .value
                                                                      .selectedIndex ==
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
                                                  if (!experimentState
                                                      .value.spinnerState) {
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
                                            iconColor: experimentState
                                                        .value.selectedIndex ==
                                                    2
                                                ? Theme.of(context)
                                                    .colorScheme
                                                    .primary
                                                : Theme.of(context)
                                                    .colorScheme
                                                    .secondary,
                                            trailing: Visibility(
                                                visible: experimentState.value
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
                                                    experimentState.value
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
                                                      color: experimentState
                                                                  .value
                                                                  .selectedIndex ==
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
                                              if (!experimentState
                                                  .value.spinnerState) {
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
                                              visible: experimentState
                                                  .value.hasCalculatedValues,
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
                                                  Navigator.pop(
                                                      context); // Close the drawer
                                                  showDialog(
                                                    context: context,
                                                    builder:
                                                        (BuildContext context) {
                                                      return WebViewer(
                                                        experimentState:
                                                            experimentState,
                                                        settingsService:
                                                            settingsService,
                                                      );
                                                    },
                                                  );
                                                },
                                              ));
                                        } else if (index == 5) {
                                          return Visibility(
                                            visible:
                                                experimentState.value.hasTables,
                                            child: ExpansionTile(
                                              leading: Icon(
                                                iconList[5],
                                                color: experimentState.value
                                                            .selectedIndex ==
                                                        index
                                                    ? Theme.of(context)
                                                        .colorScheme
                                                        .primary
                                                    : Theme.of(context)
                                                        .colorScheme
                                                        .secondary,
                                              ),
                                              iconColor: experimentState.value
                                                          .selectedIndex ==
                                                      index
                                                  ? Theme.of(context)
                                                      .colorScheme
                                                      .primary
                                                  : Theme.of(context)
                                                      .colorScheme
                                                      .secondary,
                                              collapsedIconColor:
                                                  experimentState.value
                                                              .selectedIndex ==
                                                          index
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
                                                      color: experimentState
                                                                  .value
                                                                  .selectedIndex ==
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
                                                    itemCount: tables.length,
                                                    itemBuilder:
                                                        (context, index) {
                                                      return ListTile(
                                                        title: Text(
                                                          tables[index].name,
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
                                                              context); // Close the drawer

                                                          final confirmTableMode =
                                                              await showDialog<
                                                                  bool>(
                                                            context: context,
                                                            builder:
                                                                (BuildContext
                                                                    context) {
                                                              return ConfirmDialog(
                                                                title: DialogTitle
                                                                    .areYouSureBeta,
                                                                content:
                                                                    DialogMessage
                                                                        .tableMode,
                                                              );
                                                            },
                                                          );
                                                          // Check if the user confirmed (true) or dialog was dismissed (null or false)
                                                          if (confirmTableMode ==
                                                              true) {
                                                            experimentController
                                                                .openNormalTable(
                                                                    index);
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
                                              visible: experimentState
                                                  .value.hasCustomSections,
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
                                                  showDialog(
                                                      context: context,
                                                      builder: (BuildContext
                                                          context) {
                                                        return ExcelPreviewOverlay(
                                                          settingsService:
                                                              settingsService,
                                                          experimentState:
                                                              experimentState,
                                                        );
                                                      });
                                                },
                                              ));
                                        } else {
                                          return ListTile(
                                            leading: Icon(iconList[index]),
                                            iconColor: experimentState
                                                        .value.selectedIndex ==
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
                                                      color: experimentState
                                                                  .value
                                                                  .selectedIndex ==
                                                              index
                                                          ? Theme.of(context)
                                                              .colorScheme
                                                              .primary
                                                          : Theme.of(context)
                                                              .colorScheme
                                                              .secondary,
                                                    )),
                                            onTap: () {
                                              if (!experimentState
                                                  .value.spinnerState) {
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
                                    title: Text('Help - Voice Commands',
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
                                          arguments: experimentState
                                                      .value.selectedIndex ==
                                                  5
                                              ? 'table'
                                              : 'experiment');
                                    },
                                  ),
                                  ListTile(
                                    leading: Icon(Icons.repeat),
                                    iconColor:
                                        Theme.of(context).colorScheme.secondary,
                                    title: Text('Cycle Tracker',
                                        style: Theme.of(context)
                                            .textTheme
                                            .displaySmall!
                                            .copyWith(
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .secondary,
                                            )),
                                    onTap: () {
                                      Navigator.pop(
                                          context); // Close the drawer
                                      experimentController
                                          .openCycleTrackerOverlay();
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
                                    onTap: () async {
                                      // Close the drawer
                                      if (await experimentController
                                          .willExitExperiment()) {
                                        timerController.cancelAllTimers();
                                      }
                                    },
                                  ),
                                  Divider(),
                                ],
                              ),
                            )),
                        floatingActionButton: experimentState
                                    .value.loadingState ==
                                LoadingState.noInternet
                            ? Container()
                            : experimentState.value.selectedIndex == 2
                                ? _fab(experimentController)
                                : experimentState.value.selectedIndex == 3
                                    ? _shareButton(experimentController)
                                    : experimentState.value.selectedIndex == 5
                                        ? Container()
                                        : _micButton(experimentController),
                        floatingActionButtonLocation:
                            FloatingActionButtonLocation.centerFloat,
                        extendBody: true,
                        //bottomNavigationBar: _animatedNavBar(),
                        appBar: ExperimentAppBar(
                          title: Text(
                            textList[experimentState.value.selectedIndex],
                            style: Theme.of(context).textTheme.displayMedium,
                          ),
                          actions: [
                            experimentController.currentSource == "Bluetooth"
                                ? Icon(Icons.bluetooth)
                                : experimentController.currentSource == "Wired"
                                    ? Icon(Icons.headset)
                                    : Container(),
                            IconButton(
                              onPressed: () {
                                experimentState.value.screenLocked = true;
                                WakelockPlus.enable();
                                showDialog(
                                  context: context,
                                  barrierDismissible: false,
                                  useSafeArea: false,
                                  builder: (context) => LockedScreenOverlay(
                                    experimentController: experimentController,
                                    timerController: timerController,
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
                                Wrap(
                                  alignment: WrapAlignment.center,
                                  runSpacing: 8.0,
                                  children:
                                      timerController.timerState.value.timers
                                          .where((timer) => timer.timeLeft > 0)
                                          .map(
                                            (timer) => ConstrainedBox(
                                              constraints: BoxConstraints(
                                                minWidth: 60,
                                                maxWidth: 120,
                                              ),
                                              child: IntrinsicWidth(
                                                child: _timer(timer),
                                              ),
                                            ),
                                          )
                                          .toList(),
                                ),
                                Expanded(
                                    child: AnimatedSwitcher(
                                  duration: Duration(milliseconds: 300),
                                  child:
                                      _getChild(experimentController, context),
                                )),
                                experimentState.value.spinnerState
                                    ? Column(children: [
                                        Center(
                                            child: Text(
                                                experimentState
                                                        .value.speechActive
                                                    ? "Speaking.."
                                                    : experimentState
                                                            .value.stopButton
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
                                                        if (experimentState
                                                            .value.stopButton)
                                                          {
                                                            experimentController
                                                                .onStopButtonTap()
                                                          }
                                                        else if (experimentState
                                                            .value.speechActive)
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
                                    : experimentState
                                            .value.connectingToBTAttempt
                                        ? Column(children: [
                                            Center(
                                                child: Text(
                                                    "Connecting to headset..",
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .displaySmall!
                                                        .copyWith(
                                                            fontSize: 12))),
                                            Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  GestureDetector(
                                                      onLongPress: () => {},
                                                      child: SizedBox(
                                                          height: 100,
                                                          child: Lottie.asset(
                                                              'assets/lottie/sound_wave_2.json',
                                                              fit: BoxFit
                                                                  .fitWidth,
                                                              frameRate:
                                                                  FrameRate
                                                                      .max)))
                                                ]),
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
                                    experimentState.value.selectingState !=
                                        SelectingState.multi)
                                  {experimentController.sendToEln()}
                              }),
                  ],
                  if (experimentState.value.currentAPI != "SciNote" ||
                      experimentState.value.currentAPI == "SciNote" &&
                          experimentState.value.protocolModel.descriptions[0]
                                  .textContent !=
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
                        settingsService.getAIMode())
                      SpeedDialChild(
                          child: Icon(Icons.star),
                          label: 'Summarize notes',
                          labelStyle: Theme.of(context).textTheme.bodyMedium,
                          foregroundColor:
                              Theme.of(context).colorScheme.secondary,
                          onTap: () => {notesService.summarizeNotes()})
                  ],
                  if (notesService.notes.length > 1)
                    SpeedDialChild(
                        child: Icon(Icons.delete),
                        label: 'Delete sent notes',
                        labelStyle: Theme.of(context).textTheme.bodyMedium,
                        foregroundColor:
                            Theme.of(context).colorScheme.secondary,
                        onTap: () => {notesService.deleteSentNotes(context)})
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
                visible: experimentState.value.spinnerState == true ||
                        experimentState.value.connectingToBTAttempt == true
                    ? false
                    : true,
                child: experimentState.value.selectedIndex == 2
                    ? FloatingActionButton(
                        backgroundColor: Theme.of(context).colorScheme.surface,
                        elevation: 5,
                        child: Icon(
                          Icons.cloud_upload_outlined,
                          color: notesService.notes.length == 0 ||
                                  experimentState.value.selectingState ==
                                      SelectingState.multi
                              ? Colors.grey
                              : Theme.of(context).colorScheme.secondary,
                          size: 30,
                        ),
                        onPressed: () {
                          if (notesService.notes.length == 0 ||
                              experimentState.value.selectingState ==
                                  SelectingState.multi) {
                            return null;
                          } else {
                            experimentController.sendToEln();
                          }
                        },
                        //params
                      )
                    : experimentState.value.stopButton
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
                        : experimentState.value.spinnerState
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
                                              if (experimentState
                                                      .value.speechActive ==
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
                                onPressed: () =>
                                    {experimentController.onMicTap()},
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Icon(
                                      Icons.mic,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .secondary,
                                      size: 30,
                                    ),
                                    if (experimentController.currentSource ==
                                        MicInput.bt)
                                      Positioned(
                                        top:
                                            6, // Adjusted to fit within the bounds
                                        right: 6,
                                        child: Icon(
                                          Icons.bluetooth,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary,
                                          size:
                                              18, // Slightly increased for visibility
                                        ),
                                      ),
                                    if (experimentController.currentSource ==
                                            MicInput.wired ||
                                        experimentController.currentSource ==
                                            MicInput.usbwired)
                                      Positioned(
                                        top:
                                            6, // Adjusted to fit within the bounds
                                        right: 6,
                                        child: Icon(
                                          Icons.headset,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary,
                                          size:
                                              18, // Slightly increased for visibility
                                        ),
                                      ),
                                  ],
                                ),
                              ))));
  }

  _getChild(ExperimentController experimentController, BuildContext context) {
    // print(experimentState.value.protocolModel);
    if (experimentState.value.selectedIndex == 0)
      return ExperimentTab(
        timerController: timerController,
        api: experimentState.value.currentAPI,
        emptyProtocol: experimentState.value.emptyProtocol,
        experimentModel: experimentState.value.experimentModel,
        overrideWakeword: experimentController.onMicTap,
        protocol: experimentState.value.protocolModel,
        getProtocols: experimentController
            .loadProtocol, //@TODO: confirm application still works after moving to state model
        selectedProtocolStep: experimentState.value.selectedStep,
        settingsService: settingsService,
        platformService: platformService,
        loadingState: experimentState.value.loadingState,
      );
    else if (experimentState.value.selectedIndex == 1) {
      return SamplesTab(samples: experimentState.value.samples);
    } else if (experimentState.value.selectedIndex == 2) {
      return NotesTab(
          context: context,
          onSendToEln: experimentController.sendToEln,
          onTranscribeAllNotes: notesService.transcribeAllNotes,
          sendToElnState: experimentState.value.sendToElnState,
          transcriptionState: experimentState.value.transcriptionState,
          selectingState: experimentState.value.selectingState,
          genericNotesLoadingState:
              experimentState.value.genericNotesLoadingState,
          protocolizingState: experimentState.value.protocolizingState,
          cancelMultiSelect: experimentController.cancelMultiSelect,
          experimentController: experimentController,
          settingsService: settingsService);
    } else if (experimentState.value.selectedIndex == 3) {
      return TimelineTab(
        context: context,
        events: timelineService.events,
        transcriptionState: experimentState.value.transcriptionState,
        experimentController: experimentController,
      );
    } else if (experimentState.value.selectedIndex == 5) {
      return TableView(
          experimentState: experimentState,
          experimentController: experimentController);
    }
  }

  _timer(TimerModel timerModel) {
    bool isNotNumeric(String name) {
      return int.tryParse(name) == null;
    }

    return Builder(
      builder: (controller) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          GestureDetector(
            onLongPress: () {
              if (!experimentState.value.speechActive &&
                  !experimentState.value.spinnerState) {
                timerController.setTimerExpansion(timerModel);
              }
            },
            child: AnimatedContainer(
              duration: Duration(milliseconds: 200),
              padding: EdgeInsets.fromLTRB(10, 5, 10, 5),
              margin: EdgeInsets.fromLTRB(0, 0, 5, 0),
              decoration: BoxDecoration(
                  color: timerModel.expanded
                      ? UiConstants.redAccent
                      : Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(10)),
              child: Row(
                children: [
                  timerModel.expanded
                      ? GestureDetector(
                          onTap: () => {
                                timerController.cancelTimer(timerModel),
                              },
                          child: Icon(
                            Icons.cancel,
                            color: Colors.white,
                          ))
                      : Container(),
                  timerModel.expanded
                      ? SizedBox(
                          width: 5,
                        )
                      : Container(),
                  Column(
                    children: [
                      Container(
                          constraints: BoxConstraints(
                              maxWidth: 60), // Set the maximum width
                          child: Text(
                            timerModel.name.startsWith("for step")
                                ? "Timer ${timerModel.name} \n"
                                : isNotNumeric(timerModel.name)
                                    ? "${timerModel.name}\n"
                                    : "Timer ${timerModel.name} \n",
                            overflow: TextOverflow.ellipsis,
                            maxLines: 2,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall!
                                .copyWith(color: Colors.white),
                          )),
                      Container(
                        height: 24,
                        child: Center(
                          child: Text(timerModel.formatTime(),
                              style: GoogleFonts.openSans(
                                  color: Colors.white,
                                  fontSize: timerModel
                                              .formatTime()
                                              .contains(':') &&
                                          timerModel
                                                  .formatTime()
                                                  .split(':')
                                                  .length ==
                                              3
                                      ? 16 // Smaller font size if hours are included
                                      : 18, // Default font size
                                  fontWeight: FontWeight.w600)),
                        ),
                      )
                    ],
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
