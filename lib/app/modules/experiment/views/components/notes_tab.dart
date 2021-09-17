
import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/data/models/note_model.dart';
import 'package:elementa/app/modules/experiment/views/components/note_card.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:elementa/app/widgets/advanced_transition.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NotesTab extends StatelessWidget {
  final List<NoteModel> notes;
  final Function(NoteModel) onTap;
  final Function() onSendToEln;
  final LoadingState sendToElnState;
  NotesTab({required this.notes, required this.onTap, required this.onSendToEln, required this.sendToElnState});
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Container(
            padding: EdgeInsets.all(20),
            child: buildChild(),
          ),
        ),
        SizedBox(height: 10),
        Row (
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
        _getSendToElnButton(),
        SizedBox(width: 10),
        _getShareButton(),
        ]
        ),
        SizedBox(
          height: 20,
        )
      ],
    );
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

  _getShareButton() {
    if (notes.length == 0) return Container();
    if (sendToElnState == LoadingState.done)
      return OutlinedButton(
        onPressed: () {
          print("this sends it to where you want");
          //@TODO: MAKE LOGIC FOR MULTIPLE NOTE SENDING (TEXT AND AUDIO)
        },
        child: Text(
          "SHARE NOTES".toUpperCase(),
            style: Theme.of(Get.context!)
              .textTheme
              .button!
              .copyWith(color: UiConstants.secondaryColor),
        ),
      );
    return CircularProgressIndicator(
      backgroundColor: UiConstants.primaryColor,
    );
  }
}
