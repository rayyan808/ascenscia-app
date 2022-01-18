
import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/data/models/note_model.dart';
import 'package:elementa/app/modules/experiment/views/components/note_card.dart';
import 'package:elementa/app/modules/experiment/views/components/transcribing_notes.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:elementa/app/widgets/advanced_transition.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NotesTab extends StatelessWidget {
  final List<NoteModel> notes;
  final Function(NoteModel) onTap;
  final Function() onSendToEln;
  final Function() onTranscribeAllNotes;
  final LoadingState transcriptionState;
  final LoadingState sendToElnState;
  NotesTab({required this.notes, required this.onTap, required this.onSendToEln, required this.sendToElnState,
    required this.onTranscribeAllNotes, required this.transcriptionState,});
  @override
  Widget build(BuildContext context) {
    if (transcriptionState == LoadingState.waiting) {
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
                _getSendToElnButton(),
                //SizedBox(width: 10,),
                //_getTranscribeAllNotesButton(),
                //SizedBox(width: 10),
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
    if (notes.length == 0) return Container();
    if (sendToElnState == LoadingState.done)
      return ElevatedButton(
        onPressed: () {
          onSendToEln();
        },
        child: Text(
          "SEND TO ELN".toUpperCase(),
          style: Theme.of(Get.context!).textTheme.button,
        ),
      );
    return CircularProgressIndicator(
      backgroundColor: UiConstants.primaryColor,
    );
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
