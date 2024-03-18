import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/models/note_model.dart';
import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/modules/experiment/views/components/note_card.dart';
import 'package:ascenscia/app/modules/experiment/views/components/sending_notes.dart';
import 'package:ascenscia/app/modules/experiment/views/components/summarizing_notes.dart';
import 'package:ascenscia/app/modules/experiment/views/components/transcribing_notes.dart';
import 'package:ascenscia/app/services/notes_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/app/widgets/confirm_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NotesTab extends StatelessWidget {
  ExperimentController experimentController = Get.find<ExperimentController>();
  NotesService notesService = Get.find<NotesService>();
  BuildContext? context = Get.context;
  final List<NoteModel> notes;
  final Function(NoteModel) onTap;
  final Function() onSendToEln;
  final Function() onTranscribeAllNotes;
  final Function() cancelMultiSelect;
  final LoadingState transcriptionState;
  final SelectingState selectingState;
  final LoadingState sendToElnState;
  final LoadingState summarizingState;
  NotesTab(
      {required this.notes,
      required this.onTap,
      required this.onSendToEln,
      required this.sendToElnState,
      required this.onTranscribeAllNotes,
      required this.transcriptionState,
      required this.selectingState,
      required this.summarizingState,
      required this.cancelMultiSelect});
  @override
  Widget build(BuildContext context) {
    if (sendToElnState == LoadingState.waiting) {
      return Container(
        child: SendingNotesOverlay(),
      );
    } else if (transcriptionState == LoadingState.waiting) {
      return Container(
        child: TranscribingNotesOverlay(),
      );
    } else if (summarizingState == LoadingState.waiting) {
      return Container(
        child: SummarizingNotesOverlay(),
      );
    } else {
      return Column(
        children: [
          Expanded(
            child: Container(
              padding: EdgeInsets.all(20),
              child: buildChild(),
            ),
          ),
          SizedBox(height: 10),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            _getMultiSelectButtons(),
            SizedBox(
              width: 10,
            ),
            //_getSendToElnButton(),
            // SizedBox(width: 10),
          ]),
          SizedBox(
            height: 20,
          )
        ],
      );
    }
  }

  Widget buildChild() {
    if (notes.length > 0)
      return Column(
        children: [
          Expanded(
              child: Container(
            padding: EdgeInsets.all(5),
            child: ListView.builder(
                itemCount: notes.length,
                itemBuilder: (context, index) {
                  return NoteCard(
                    note: notes[index],
                    onTap: onTap,
                  );
                }),
          ))
        ],
      );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      // mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          height: 100,
        ),
        Container(
            padding: EdgeInsets.all(5),
            child: Icon(
              Icons.notes_rounded,
              color: Theme.of(context!).indicatorColor,
              size: 40,
            )),
        SizedBox(
          height: 20,
        ),
        Text(
          "No notes added yet.",
          style: TextStyle(color: Theme.of(context!).indicatorColor),
        )
      ],
    );
  }

  _getSendToElnButton() {
    if (notes.length == 0 || selectingState == SelectingState.multi)
      return Container();
    if (sendToElnState == LoadingState.done)
      return ElevatedButton(
        style: ElevatedButton.styleFrom(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12))),
        onPressed: () {
          onSendToEln();
        },
        child: Text(
          "Send all".toUpperCase(),
          style: Theme.of(Get.context!).textTheme.button,
        ),
      );
    return CircularProgressIndicator(
      backgroundColor: Theme.of(context!).colorScheme.primary,
    );
  }

  _getMultiSelectButtons() {
    if (selectingState == SelectingState.multi) {
      return Row(children: [
        ElevatedButton(
          style: ElevatedButton.styleFrom(
              primary: Theme.of(context!).indicatorColor,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12))),
          onPressed: () {
            cancelMultiSelect();
          },
          child: Text(
            "Cancel".toUpperCase(),
            style: Theme.of(Get.context!)
                .textTheme
                .labelLarge!
                .copyWith(color: Colors.white),
          ),
        ),
        SizedBox(
          width: 30,
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
              primary: UiConstants.redAccent,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12))),
          onPressed: () async {
            var confirmDelete = await Get.dialog(ConfirmDialog(title: DialogTitles.areYouSure, content: DialogMessage.deleteNote, cancelAction: DialogActions.cancel, proceedAction: DialogActions.delete));
            if (confirmDelete) {
              notesService.deleteMultipleNotes();
            }
          },
          child: Text(
            "Delete".toUpperCase(),
            style: Theme.of(Get.context!).textTheme.button,
          ),
        ),
      ]);
    } else {
      return Container();
    }
  }

  _getTranscribeAllNotesButton() {
    if (notes.length == 0) return Container();
    if (sendToElnState == LoadingState.done)
      return ElevatedButton(
        onPressed: () {
          onTranscribeAllNotes();
        },
        child: Text(
          "Transcribe all".toUpperCase(),
          style: Theme.of(Get.context!).textTheme.button,
        ),
      );
    return CircularProgressIndicator(
      backgroundColor: Theme.of(context!).colorScheme.primary,
    );
  }
}
