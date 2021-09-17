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
              'Note Details',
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
                      if (noteController.noteState == NoteState.normal) ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          primary: UiConstants.redAccent,
                        ),
                        onPressed: () {
                          controller.deleteNote();
                        },
                        child: Text(
                          "Delete".toUpperCase(),
                          style: Theme.of(context).textTheme.button,
                        ),
                      ),
                      SizedBox(
                        width: 50,
                      ),
                      OutlinedButton(
                        onPressed: noteController.playNote,
                        child: Text(
                          "Play".toUpperCase(),
                          style: Theme.of(context)
                              .textTheme
                              .button!
                              .copyWith(color: UiConstants.secondaryColor),
                        ),
                      ),
                      ElevatedButton(
                        onPressed: noteController.noteState == NoteState.edit
                            ? noteController.save
                            : noteController.edit,
                        child: Text(
                          noteController.noteState == NoteState.edit
                              ? "Save".toUpperCase()
                              : "Edit".toUpperCase(),
                          style: Theme.of(context).textTheme.button,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      ElevatedButton.icon(
                        icon: Text('SHARE', style: Theme.of(context).textTheme.button ),
                        label: Icon(Icons.share, size: 16),
                        onPressed: () => { },
                      ),
                    ],
                  )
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
          note: noteController.note, onTap: (NoteModel ) { print("note_view: note tap (flutter uypdate)");  },
        ),
      );
  }
}
