import 'package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart';
import 'package:badges/badges.dart';
import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/modules/experiment/views/components/note_card.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:elementa/app/widgets/main_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:get/get.dart';
import 'package:elementa/app/modules/note/controllers/note_controller.dart';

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
              style: Theme.of(context).textTheme.headline1,
            ),
            leading: IconButton(
              icon: Icon(
                Icons.arrow_back,
                color: Colors.black,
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
              decoration:
                  BoxDecoration(gradient: UiConstants.mainBackgroundGradient),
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
                                                      UiConstants.primaryColor,
                                                  child: Icon(Icons.pause),
                                                )
                                              : FloatingActionButton(
                                                  heroTag: 'play',
                                                  onPressed:
                                                      (noteController.playNote),
                                                  tooltip: 'play',
                                                  mini: true,
                                                  backgroundColor:
                                                      UiConstants.primaryColor,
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
                                                color:
                                                    UiConstants.secondaryColor,
                                              ),
                                            ),

                                            // Container(
                                            //   width: 180,
                                            //   height: 8,
                                            //   decoration: BoxDecoration(
                                            //     color: UiConstants.primaryColorFaded,
                                            //     borderRadius: BorderRadius.only(
                                            //       topLeft: Radius.circular(10),
                                            //       bottomLeft: Radius.circular(10),
                                            //     ),
                                            //   ),
                                            // ),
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
                                                    '${noteController.durationReadable(noteController.noteDuration)}s',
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
                      // if (noteController.noteState == NoteState.normal) FloatingActionButton(
                      //   heroTag: 'share',
                      //   onPressed: (noteController.shareNote),
                      //   tooltip: 'share',
                      //   mini: true,
                      //   backgroundColor: UiConstants.primaryColor,
                      //   child: Icon(Icons.share),
                      // ),
                    ],
                  ),
                  SizedBox(
                    height: 5,
                  ),
                  _getNoteByState(noteController, context),
                  // !noteController.note.isImage && noteController.noteState == NoteState.edit ? FloatingActionButton(
                  //     heroTag: 'save',
                  //     onPressed: (noteController.save),
                  //     tooltip: 'save',
                  //     mini: true,
                  //     backgroundColor: UiConstants.primaryColor,
                  //     child: Icon(Icons.save)
                  // ): Container(),
                ],
              ),
            ),
          )),
    );
  }

  _animatedNavBarNotes() {
    return GetBuilder<NoteController>(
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
        foregroundColor: UiConstants.secondaryColor,
        backgroundColor: Colors.white,
        child: Icon(
          Icons.save,
          color: UiConstants.secondaryColor,
        ),
        onPressed: controller.save);
  }

  _fab() {
    NoteController controller = Get.find<NoteController>();
    return SpeedDial(
      animatedIcon: AnimatedIcons.menu_close,
      foregroundColor: UiConstants.secondaryColor,
      backgroundColor: Colors.white,
      renderOverlay: false,
      children: [
        SpeedDialChild(
            child: Icon(Icons.edit),
            label: 'Edit note',
            foregroundColor: UiConstants.secondaryColor,
            onTap: () => {controller.edit()}),
        SpeedDialChild(
            child: Icon(Icons.translate),
            label: 'Translate note',
            foregroundColor: UiConstants.secondaryColor,
            onTap: () => {controller.translate()}),
        SpeedDialChild(
            child: Icon(Icons.star),
            label: 'Protocolize',
            foregroundColor: UiConstants.secondaryColor,
            onTap: () => {controller.protocolizeNote()}),
        SpeedDialChild(
            child: Icon(Icons.share),
            label: 'Share note',
            foregroundColor: UiConstants.secondaryColor,
            onTap: () => {controller.shareNote()}),
        SpeedDialChild(
            child: Icon(Icons.delete),
            label: 'Delete note',
            foregroundColor: UiConstants.redAccent,
            onTap: () => {controller.deleteNote()}),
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
          CircularProgressIndicator(color: UiConstants.primaryColor),
          SizedBox(
            height: 20,
          ),
          Text(
            'Protocolizing your note..',
            style:
                Theme.of(context).textTheme.headline1!.copyWith(fontSize: 18),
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
