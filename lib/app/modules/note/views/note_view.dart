import 'dart:io';

import 'package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart';
import 'package:badges/badges.dart';
import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/modules/experiment/views/components/note_card.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/app/widgets/main_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:get/get.dart';
import 'package:ascenscia/app/modules/note/controllers/note_controller.dart';

class NoteView extends GetView<NoteController> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<NoteController>(
      builder: (noteController) => Scaffold(
          bottomNavigationBar: _animatedNavBarNotes(),
          extendBody: true,
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerDocked,
          floatingActionButton:
              noteController.noteState != NoteState.edit ? _fab() : _fabSave(),
          appBar: MainAppBAar(
            title: Text(
              'Note details',
              style: Theme.of(context).textTheme.displayLarge,
            ),
            leading: IconButton(
              icon: Icon(
                Icons.arrow_back,
                color: Theme.of(context).colorScheme.onBackground,
              ), //BACK BUTTON
              onPressed: () async {
                Get.back();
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
                  color: Theme.of(context).colorScheme.background),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Only show delete when edit is not active
                      Container(
                        child: noteController.noteState != NoteState.loading
                            ? noteController.showNotePlayControls
                                ? Row(
                                    children: [
                                      !noteController.note.isImage
                                          ? noteController.notePlayState ==
                                                  NoteState.playing
                                              ? FloatingActionButton(
                                                  onPressed:
                                                      noteController.pauseNote,
                                                  heroTag: 'pause',
                                                  tooltip: 'pause',
                                                  mini: true,
                                                  backgroundColor:
                                                      Theme.of(context)
                                                          .colorScheme
                                                          .primary,
                                                  child: Icon(Icons.pause),
                                                )
                                              : FloatingActionButton(
                                                  heroTag: 'play',
                                                  onPressed:
                                                      (noteController.playNote),
                                                  tooltip: 'play',
                                                  mini: true,
                                                  backgroundColor:
                                                      Theme.of(context)
                                                          .colorScheme
                                                          .primary,
                                                  child: Icon(Icons.play_arrow),
                                                )
                                          : Container(),
                                      FloatingActionButton(
                                        heroTag: 'stop',
                                        onPressed: (noteController.stopNote),
                                        tooltip: 'stop',
                                        backgroundColor: UiConstants.redAccent,
                                        mini: true,
                                        child: Icon(Icons.stop),
                                      ),
                                      Container(
                                        child: Row(
                                          children: [
                                            SizedBox(
                                              width: MediaQuery.of(context)
                                                          .orientation ==
                                                      Orientation.landscape
                                                  ? MediaQuery.of(context)
                                                          .size
                                                          .width *
                                                      0.77
                                                  : MediaQuery.of(context)
                                                          .size
                                                          .width *
                                                      0.51,
                                              child: LinearProgressIndicator(
                                                backgroundColor: UiConstants
                                                    .primaryColorFaded,
                                                value: noteController
                                                    .percentageProgress,
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .secondary,
                                              ),
                                            ),
                                            Container(
                                                width: 40,
                                                height: 30,
                                                decoration: BoxDecoration(
                                                  color: UiConstants
                                                      .primaryColorFaded,
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                ),
                                                child: Center(
                                                  child: Text(
                                                    Platform.isAndroid
                                                        ? '${noteController.durationReadable(noteController.noteDuration)}s'
                                                        : '${noteController.noteDuration}s',
                                                    style: TextStyle(
                                                        color: UiConstants
                                                            .secondaryColor,
                                                        fontSize: 12,
                                                        fontWeight:
                                                            FontWeight.bold),
                                                  ),
                                                )),
                                          ],
                                        ),
                                      )
                                    ],
                                  )
                                : Container()
                            : Container(),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 5,
                  ),
                  _getNoteByState(noteController, context),
                ],
              ),
            ),
          )),
    );
  }

  BuildContext? context = Get.context;

  _animatedNavBarNotes() {
    BuildContext? context = Get.context;
    return GetBuilder<NoteController>(
      builder: (controller) => AnimatedBottomNavigationBar.builder(
        splashColor: Theme.of(context!).colorScheme.background,
        backgroundColor: Theme.of(context!).colorScheme.surface,
        tabBuilder: (int index, bool isActive) {
          final color = isActive
              ? Theme.of(context!).colorScheme.primary
              : Theme.of(context!).indicatorColor.withOpacity(0.5);
          return Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(),
              const SizedBox(height: 4),
            ],
          );
        },
        height: 50,
        activeIndex: 0,
        gapLocation: GapLocation.center,
        notchSmoothness: NotchSmoothness.defaultEdge,
        itemCount: 4, onTap: (int) {},
        //other params
      ),
    );
  }

  _fabSave() {
    NoteController controller = Get.find<NoteController>();
    return FloatingActionButton(
        foregroundColor: Theme.of(context!).colorScheme.secondary,
        backgroundColor: Theme.of(context!).colorScheme.surface,
        child: Icon(
          Icons.save,
          color: Theme.of(context!).colorScheme.secondary,
        ),
        onPressed: controller.save);
  }

  _fab() {
    NoteController controller = Get.find<NoteController>();
    SettingsService settingService = Get.find<SettingsService>();
    return SpeedDial(
      animatedIcon: AnimatedIcons.menu_close,
      foregroundColor: Theme.of(context!).colorScheme.secondary,
      backgroundColor: Theme.of(context!).colorScheme.surface,
      renderOverlay: false,
      children: settingService.getDataPrivacy()
          ? [
              SpeedDialChild(
                  child: Icon(Icons.edit),
                  label: 'Edit note',
                  foregroundColor: Theme.of(context!).colorScheme.secondary,
                  onTap: () => {controller.edit()}),
              SpeedDialChild(
                  child: Icon(Icons.translate),
                  label: 'Translate note',
                  foregroundColor: Theme.of(context!).colorScheme.secondary,
                  onTap: () => {controller.translate()}),
              SpeedDialChild(
                  child: Icon(Icons.star),
                  label: 'Protocolize',
                  foregroundColor: Theme.of(context!).colorScheme.secondary,
                  onTap: () => {controller.protocolizeNote()}),
              SpeedDialChild(
                  child: Icon(Icons.share),
                  label: 'Share note',
                  foregroundColor: Theme.of(context!).colorScheme.secondary,
                  onTap: () => {controller.shareNote()}),
              SpeedDialChild(
                  child: Icon(Icons.delete),
                  label: 'Delete note',
                  foregroundColor: UiConstants.redAccent,
                  onTap: () => controller.deleteNote()),
            ]
          : [
              SpeedDialChild(
                  child: Icon(Icons.edit),
                  label: 'Edit note',
                  foregroundColor: Theme.of(context!).colorScheme.secondary,
                  onTap: () => {controller.edit()}),
              SpeedDialChild(
                  child: Icon(Icons.share),
                  label: 'Share note',
                  foregroundColor: Theme.of(context!).colorScheme.secondary,
                  onTap: () => {controller.shareNote()}),
              SpeedDialChild(
                  child: Icon(Icons.delete),
                  label: 'Delete note',
                  foregroundColor: UiConstants.redAccent,
                  onTap: () => controller.deleteNote()),
            ],
    );
  }

  _getNoteByState(NoteController noteController, BuildContext context) {
    if (noteController.noteState == NoteState.edit)
      return Expanded(
        // padding: EdgeInsets.only(bottom: 20),
        child: Container(
          width: double.infinity,
          child: TextFormField(
            autofocus: true,
            minLines: 3,
            maxLines: 10,
            initialValue: noteController.note.description,
            onChanged: (value) {
              noteController.newNoteDescrption = value;
            },
          ),
        ),
      );
    else if (noteController.noteState == NoteState.loading) {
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
          Text(
            'Protocolizing your note..',
            style: Theme.of(context)
                .textTheme
                .displayLarge!
                .copyWith(fontSize: 18),
          )
        ]),
      );
    } else
      return Container(
        height: 500,
        child: SingleChildScrollView(
            child: NoteCard(
          note: noteController.note,
          onTap: (NoteModel) {},
        )),
      );
  }
}
