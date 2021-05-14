import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/data/models/note_model.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:elementa/app/utilities/hex_color.dart';
import 'package:flutter/material.dart';

class NoteCard extends StatelessWidget {
  final NoteModel note;
  final Function(NoteModel) onTap;
  NoteCard({this.note, this.onTap});
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        onTap?.call(note);
      },
      child: Hero(
        tag: "note-card-${note.id}",
        child: Padding(
          padding:
              const EdgeInsets.only(bottom: 20.0, left: 2, right: 2, top: 2),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.all(40),
            decoration: BoxDecoration(boxShadow: [
              BoxShadow(
                  color: HexColor("#efefef"), spreadRadius: 1, blurRadius: 1)
            ], color: Colors.white, borderRadius: BorderRadius.circular(10)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                note.isStepNote == true
                    ? Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Container(
                            height: 30,
                            // padding: EdgeInsets.all(5),
                            decoration: BoxDecoration(
                                color: UiConstants.informationTextColor,
                                borderRadius: BorderRadius.circular(5)),
                            child: Center(
                              child: Text(
                                "Protocol note",
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold),
                              ),
                            )),
                      )
                    : Container(),
                _getBody(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _getBody(BuildContext context) {
    if (note.transcriptState == NoteModelTranscriptState.done)
      return IntrinsicHeight(
        child: Stack(
          children: [
            Text(
              note.description ?? "Not transcribed yet.",
              style:
                  Theme.of(context).textTheme.headline1.copyWith(fontSize: 16),
            ),
            _getOverLay()
          ],
        ),
      );
    else
      return Column(
        children: [
          Container(height: 25, width: 25, child: CircularProgressIndicator()),
          SizedBox(
            height: 20,
          ),
          Text("Applying ASR...")
        ],
      );
  }

  _getOverLay() {
    if (note.serverState == NoteModelServerState.sent)
      return Container(
        color: Colors.white70,
        width: double.infinity,
        // height: context.size.height,
        child: Center(
            child: Icon(
          Icons.check_circle,
          size: 50,
          color: Colors.green,
        )),
      );
    if (note.serverState == NoteModelServerState.failed)
      return Container(
        color: Colors.white70,
        width: double.infinity,
        // height: double.infinity,
        child: Center(
            child: Icon(
          Icons.error_outline,
          size: 50,
          color: UiConstants.redAccent,
        )),
      );
    else
      return Container();
  }
}
