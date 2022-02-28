
import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/data/models/note_model.dart';
import 'package:elementa/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:elementa/app/modules/experiment/views/components/note_card.dart';
import 'package:elementa/app/modules/experiment/views/components/sending_notes.dart';
import 'package:elementa/app/modules/experiment/views/components/transcribing_notes.dart';
import 'package:elementa/app/services/notes_service.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:elementa/app/widgets/advanced_transition.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NotesTab extends StatelessWidget {
  ExperimentController experimentController = Get.find<ExperimentController>();
  final List<NoteModel> notes;
  final Function(NoteModel) onTap;
  final Function() onSendToEln;
  final Function() onTranscribeAllNotes;
  final Function() cancelMultiSelect;
  final LoadingState transcriptionState;
  final SelectingState selectingState;
  final LoadingState sendToElnState;
  NotesTab({required this.notes, required this.onTap, required this.onSendToEln, required this.sendToElnState,
    required this.onTranscribeAllNotes, required this.transcriptionState, required this.selectingState, required this.cancelMultiSelect});
  @override
  Widget build(BuildContext context) {
    if (sendToElnState == LoadingState.waiting){
      return Container(
        child:
        SendingNotesOverlay(),
      );
    }
    else if (transcriptionState == LoadingState.waiting) {
      return Container(
        child:
          TranscribingNotesOverlay(),
      );
    }
    else {

      return Column(
        children: [
          Expanded(
            child: Container(
              padding: EdgeInsets.all(20),
              child: buildChild(),
            ),
          ),
          SizedBox(height: 10),
          Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _getMultiSelectButtons(),
                SizedBox(width: 10,),
                //_getSendToElnButton(),
                // SizedBox(width: 10),
              ]
          ),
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
                  return AdvancedTransition(
                      child: NoteCard(
                    note: notes[index],
                    onTap: onTap,
                  ));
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
              color: UiConstants.informationTextColor,
              size: 40,
            )),
        SizedBox(
          height: 20,
        ),
        Text(
          "No notes added yet.",
          style: TextStyle(color: UiConstants.informationTextColor),
        )
      ],
    );
  }


  _getSendToElnButton() {
    if (notes.length == 0 || selectingState == SelectingState.multi) return Container();
    if (sendToElnState == LoadingState.done)
      return ElevatedButton(
        style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(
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
      backgroundColor: UiConstants.primaryColor,
    );
  }

  _getMultiSelectButtons() {
    if (selectingState == SelectingState.multi) {
      return Row(
        children: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                primary: UiConstants.informationTextColor,
                shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12))),
          onPressed: () {
              cancelMultiSelect();
          },
          child: Text(
              "Cancel".toUpperCase(),
                style: Theme
              .of(Get.context!)
              .textTheme
              .button,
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
            onPressed: () {
              experimentController.deleteMultipleNotes();
            },
            child: Text(
              "Delete".toUpperCase(),
              style: Theme
                  .of(Get.context!)
                  .textTheme
                  .button,
            ),
          ),
          // ),
          // SizedBox(
          //   width: 10,
          // ),
          // ElevatedButton(
          //   style: ElevatedButton.styleFrom(
          //       primary: UiConstants.primaryColor,
          //       shape: RoundedRectangleBorder(
          //       borderRadius: BorderRadius.circular(12))),
          //   onPressed: () {
          //     cancelMultiSelect();
          //   },
          //   child: Text(
          //     "Send".toUpperCase(),
          //     style: Theme
          //         .of(Get.context!)
          //         .textTheme
          //         .button,
          //   ),
          // ),
        ]);
    }
    else{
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
      backgroundColor: UiConstants.primaryColor,
    );
  }
}
