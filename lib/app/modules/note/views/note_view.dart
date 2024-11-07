import 'dart:io';

import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/models/note_model.dart';
import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/modules/experiment/state/experiment_state.dart';
import 'package:ascenscia/app/modules/experiment/views/components/note_card.dart';
import 'package:ascenscia/app/modules/note/controllers/note_controller.dart';
import 'package:ascenscia/app/services/notes_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/app/widgets/main_app_bar.dart';
import 'package:ascenscia/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:provider/provider.dart';

class NoteView extends StatefulWidget {
  @override
  State<NoteView> createState() => _NoteViewState();
}

class _NoteViewState extends State<NoteView> with RestorationMixin {
  final SettingsService settingsService = getIt<SettingsService>();
  final NotesService notesService = getIt<NotesService>();
  late ExperimentController experimentController;
  late NoteController noteController;

  RestorableExperimentState experimentState =
      RestorableExperimentState(ExperimentControllerState());
  final RestorableBool isRestored = RestorableBool(false);

  @override
  String? get restorationId => 'note_view';

  @override
  void initState() {
    super.initState();
  }

  @override
  void restoreState(Object? oldBucket, bool initialRestore) {
    registerForRestoration(experimentState, 'experiment_state');
    registerForRestoration(isRestored, 'isRestored');
    if (isRestored.value) {
      print("Restoration of experiment");
      experimentState.value = experimentState.value;
    } else {
      print("First run of experiment");
      final routeArgument = ModalRoute.of(context)?.settings.arguments;
      if (routeArgument != null) {
        print("ROUTE ARGUMENT WASNT NULL");
        // experimentState.value.experimentModel =
        //     ExperimentModel.fromJson(routeArgument as Map<String, dynamic>);
      }
      isRestored.value = true;
    }
    final args =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    NoteModel note = NoteModel.fromJson(args['note']);
    experimentController = ExperimentController(context, experimentState);
    noteController = NoteController(context, note, experimentController);
  }

  @override
  Widget build(BuildContext context) {
    // ExperimentController experimentController =
    //     args['experiment_controller'] as ExperimentController;
    if (context.mounted) {
      print('mounted');
    } else {
      print('not mounted');
    }

    return ChangeNotifierProvider(
        create: (_) => experimentController,
        child: Consumer<ExperimentController>(
            builder: (context, experimentController, _) {
          return PopScope(
            canPop: false,
            child: Builder(
                builder: (context) => SafeArea(
                      top: false,
                      bottom: false,
                      child: Scaffold(
                          //bottomNavigationBar: _animatedNavBarNotes(),
                          extendBody: true,
                          floatingActionButtonLocation:
                              FloatingActionButtonLocation.centerFloat,
                          floatingActionButton: noteController.noteState !=
                                  NoteState.edit
                              ? _fab(context, noteController, settingsService)
                              : _fabSave(context, noteController),
                          appBar: MainAppBAar(
                            title: Text(
                              'Note details',
                              style: Theme.of(context).textTheme.displayLarge,
                            ),
                            leading: IconButton(
                              icon: Icon(
                                Icons.arrow_back,
                                color:
                                    Theme.of(context).colorScheme.onBackground,
                              ), //BACK BUTTON
                              onPressed: () async {
                                Navigator.pop(context);
                                ;
                              },
                            ),
                            actions: [],
                          ),
                          body: SafeArea(
                            child: Container(
                              padding: EdgeInsets.all(20),
                              height: double.infinity,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                  color:
                                      Theme.of(context).colorScheme.background),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  // Only show delete when edit is not active
                                  Container(
                                    child: noteController.noteState !=
                                            NoteState.loading
                                        ? noteController.showNotePlayControls
                                            ? Row(
                                                children: [
                                                  !noteController.note.isImage
                                                      ? noteController
                                                                  .notePlayState ==
                                                              NoteState.playing
                                                          ? FloatingActionButton(
                                                              onPressed:
                                                                  noteController
                                                                      .pauseNote,
                                                              heroTag: 'pause',
                                                              tooltip: 'pause',
                                                              mini: true,
                                                              backgroundColor:
                                                                  Theme.of(
                                                                          context)
                                                                      .colorScheme
                                                                      .primary,
                                                              foregroundColor:
                                                                  Colors.white,
                                                              child: Icon(
                                                                  Icons.pause),
                                                            )
                                                          : FloatingActionButton(
                                                              heroTag: 'play',
                                                              onPressed:
                                                                  (noteController
                                                                      .playNote),
                                                              tooltip: 'play',
                                                              mini: true,
                                                              backgroundColor:
                                                                  Theme.of(
                                                                          context)
                                                                      .colorScheme
                                                                      .primary,
                                                              foregroundColor:
                                                                  Colors.white,
                                                              child: Icon(Icons
                                                                  .play_arrow),
                                                            )
                                                      : Container(),
                                                  FloatingActionButton(
                                                    heroTag: 'stop',
                                                    onPressed: (noteController
                                                        .stopNote),
                                                    tooltip: 'stop',
                                                    backgroundColor:
                                                        UiConstants.redAccent,
                                                    foregroundColor:
                                                        Colors.white,
                                                    mini: true,
                                                    child: Icon(Icons.stop),
                                                  ),
                                                  SizedBox(
                                                    width: 5,
                                                  ),
                                                  Expanded(
                                                    child:
                                                        LinearProgressIndicator(
                                                      backgroundColor:
                                                          UiConstants
                                                              .primaryColorFaded,
                                                      value: noteController
                                                          .percentageProgress,
                                                      color: Theme.of(context)
                                                          .unselectedWidgetColor,
                                                    ),
                                                  ),
                                                  Container(
                                                      width: 40,
                                                      height: 30,
                                                      decoration: BoxDecoration(
                                                        color: UiConstants
                                                            .primaryColorFaded,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(10),
                                                      ),
                                                      child: Center(
                                                        child: Text(
                                                          Platform.isAndroid
                                                              ? '${noteController.durationReadable(noteController.noteDuration)}s'
                                                              : '${noteController.noteDuration}s',
                                                          style: Theme.of(
                                                                  context)
                                                              .textTheme
                                                              .bodySmall!
                                                              .copyWith(
                                                                  fontSize: 12,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold),
                                                        ),
                                                      )),
                                                ],
                                              )
                                            : Container()
                                        : Container(),
                                  ),
                                  SizedBox(
                                    height: 5,
                                  ),
                                  _getNoteByState(noteController, context),
                                ],
                              ),
                            ),
                          )),
                    )),
          );
        }));
  }

  _fabSave(BuildContext context, NoteController controller) {
    return FloatingActionButton(
        foregroundColor: Theme.of(context).colorScheme.secondary,
        backgroundColor: Theme.of(context).colorScheme.surface,
        child: Icon(
          Icons.save,
          color: Theme.of(context).colorScheme.secondary,
        ),
        onPressed: controller.save);
  }

  _fab(BuildContext context, NoteController controller,
      SettingsService settingService) {
    return SpeedDial(
      animatedIcon: AnimatedIcons.menu_close,
      foregroundColor: Theme.of(context).colorScheme.secondary,
      backgroundColor: Theme.of(context).colorScheme.surface,
      renderOverlay: false,
      children: settingService.getDataPrivacy()
          ? [
              SpeedDialChild(
                  child: Icon(Icons.edit),
                  label: 'Edit note',
                  labelStyle: Theme.of(context).textTheme.bodyMedium,
                  foregroundColor: Theme.of(context).colorScheme.secondary,
                  onTap: () => {controller.edit()}),
              SpeedDialChild(
                  child: Icon(Icons.translate),
                  label: 'Translate note',
                  labelStyle: Theme.of(context).textTheme.bodyMedium,
                  foregroundColor: Theme.of(context).colorScheme.secondary,
                  onTap: () => {controller.translate()}),
              SpeedDialChild(
                  child: Icon(Icons.star),
                  label: 'Protocolize',
                  labelStyle: Theme.of(context).textTheme.bodyMedium,
                  foregroundColor: Theme.of(context).colorScheme.secondary,
                  onTap: () => {controller.protocolizeNote()}),
              SpeedDialChild(
                  child: Icon(Icons.share),
                  label: 'Share note',
                  labelStyle: Theme.of(context).textTheme.bodyMedium,
                  foregroundColor: Theme.of(context).colorScheme.secondary,
                  onTap: () => {controller.shareNote()}),
              SpeedDialChild(
                  child: Icon(Icons.delete),
                  label: 'Delete note',
                  labelStyle: Theme.of(context).textTheme.bodyMedium,
                  foregroundColor: UiConstants.redAccent,
                  onTap: () => controller.deleteNote(context)),
            ]
          : [
              SpeedDialChild(
                  child: Icon(Icons.edit),
                  label: 'Edit note',
                  labelStyle: Theme.of(context).textTheme.bodyMedium,
                  foregroundColor: Theme.of(context).colorScheme.secondary,
                  onTap: () => {controller.edit()}),
              SpeedDialChild(
                  child: Icon(Icons.share),
                  label: 'Share note',
                  labelStyle: Theme.of(context).textTheme.bodyMedium,
                  foregroundColor: Theme.of(context).colorScheme.secondary,
                  onTap: () => {controller.shareNote()}),
              SpeedDialChild(
                  child: Icon(Icons.delete),
                  label: 'Delete note',
                  labelStyle: Theme.of(context).textTheme.bodyMedium,
                  foregroundColor: UiConstants.redAccent,
                  onTap: () => controller.deleteNote(context)),
            ],
    );
  }

  _getNoteByState(NoteController controller, BuildContext context) {
    if (controller.noteState == NoteState.edit)
      return Expanded(
        // padding: EdgeInsets.only(bottom: 20),
        child: Container(
          width: double.infinity,
          child: TextFormField(
            autofocus: true,
            minLines: 3,
            maxLines: 10,
            initialValue: controller.note.description,
            style: Theme.of(context)
                .textTheme
                .labelLarge!
                .copyWith(color: Theme.of(context).colorScheme.secondary),
            onChanged: (value) {
              controller.newNoteDescrption = value;
            },
          ),
        ),
      );
    else if (controller.noteState == NoteState.loading) {
      return Container(
        height: 100,
        width: 250,
        //color: Colors.white,
        child: Column(children: [
          CircularProgressIndicator(
              color: Theme.of(context).colorScheme.primary),
          SizedBox(
            height: 20,
          ),
          Text('Protocolizing your note..',
              style: Theme.of(context)
                  .textTheme
                  .labelLarge!
                  .copyWith(color: Theme.of(context).colorScheme.secondary))
        ]),
      );
    } else
      return Container(
        height: 500,
        child: SingleChildScrollView(
            child: NoteCard(
          note: controller.note,
          onTap: (_) {},
          notesService: notesService,
          settingsService: settingsService,
          experimentController: controller.experimentController,
        )),
      );
  }
}
