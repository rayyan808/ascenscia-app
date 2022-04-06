import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/modules/experiment/views/components/note_card.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:elementa/app/widgets/main_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:elementa/app/modules/note/controllers/note_controller.dart';

class NoteView extends GetView<NoteController> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<NoteController>(
      builder: (noteController) => Scaffold(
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
                  _getNoteByState(noteController),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Only show delete when edit is not active
                      if (noteController.noteState == NoteState.normal) FloatingActionButton(
                        heroTag: 'delete',
                        onPressed: (noteController.deleteNote),
                        tooltip: 'delete',
                        backgroundColor: UiConstants.redAccent,
                        mini: true,
                        child: Icon(Icons.delete),
                      ),
                      !noteController.note.isImage ? FloatingActionButton(
                        heroTag: 'play',
                        onPressed: (noteController.playNote),
                        tooltip: 'play',
                        mini: true,
                        backgroundColor: UiConstants.primaryColor,
                        child: Icon(Icons.play_arrow),
                      ) : Container(),
                      !noteController.note.isImage ? FloatingActionButton(
                          heroTag: 'edit',
                        onPressed: (noteController.noteState == NoteState.edit
                            ? noteController.save
                            : noteController.edit),
                        tooltip: 'edit',
                        mini: true,
                        backgroundColor: UiConstants.primaryColor,
                        child: noteController.noteState == NoteState.edit
                            ? Icon(Icons.save)
                            : Icon(Icons.edit)
                        ): Container(),
                      if (noteController.noteState == NoteState.normal) FloatingActionButton(
                        heroTag: 'share',
                        onPressed: (noteController.shareNote),
                        tooltip: 'share',
                        mini: true,
                        backgroundColor: UiConstants.primaryColor,
                        child: Icon(Icons.share),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          )),
    );
  }

  _getNoteByState(NoteController noteController) {
    if (noteController.noteState == NoteState.edit)
      return Padding(
        padding: EdgeInsets.only(bottom: 20),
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
    else
      return Container(
        width: double.infinity,
        child: NoteCard(
          note: noteController.note, onTap: (NoteModel ) {   },
        ),
      );
  }
}
