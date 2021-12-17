import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/data/models/note_model.dart';
import 'package:elementa/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:elementa/app/utilities/hex_color.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NoteCard extends StatelessWidget {
  final NoteModel note;
  final Function(NoteModel) onTap;
  NoteCard({required this.note, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        onTap.call(note);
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
                        padding: const EdgeInsets.only(bottom: 20),
                        child: Container(
                            height: 30,
                            // padding: EdgeInsets.all(5),
                            decoration: BoxDecoration(
                                color: Colors.black,
                                borderRadius: BorderRadius.circular(5)),
                            child: Center(
                              widthFactor: 1.5,
                              child: Text(
                                "Note for step ${note.stepNumber + 1}",
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold),
                              ),
                            )),
                      )
                    : Container(),
                // Padding(
                //   padding: const EdgeInsets.only(bottom: 20),
                //   child: Container(
                //       height: 30,
                //       // padding: EdgeInsets.all(5),
                //       decoration: BoxDecoration(
                //           //color: note.confidence < 0.7 ? UiConstants.redAccent : Colors.green,
                //           color:
                //           note.confidence < 0.6 ? Colors.redAccent.withOpacity(0.8)
                //               : note.confidence < 0.9 ? Colors.amber.withOpacity(0.7)
                //               : Colors.green.withOpacity(0.8),
                //           borderRadius: BorderRadius.circular(5)),
                //       child: Center(
                //         widthFactor: 1.5,
                //         child: Text(
                //           "Confidence: " + note.confidence.toString(),
                //           style: TextStyle(
                //               color: Colors.white,
                //               fontSize: 12,
                //               fontWeight: FontWeight.bold),
                //         ),
                //       )),
                // ),
                _getBody(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _getBody(BuildContext context) {
    ExperimentController controller = Get.find<ExperimentController>();
    if (note.transcriptState == NoteModelTranscriptState.waiting) {
      return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              primary: UiConstants.primaryColor,
            ),
            onPressed: () {
              print("DOWNLOAD THIS BITCH");
              controller.getNoteTranscript(note);
            },
            child: (note.transcriptState == NoteModelTranscriptState.loading) ? LinearProgressIndicator(color: Colors.white)
                : Text(
              "get transcription".toUpperCase(),
              style: Theme
                  .of(context)
                  .textTheme
                  .button,
            ),
          ));
    }
      return IntrinsicHeight(
        child: Stack(
          children: [
            Text(
              note.description,
              style:
              Theme
                  .of(context)
                  .textTheme
                  .headline1!
                  .copyWith(fontSize: 16),
            ),
            _getOverLay()
          ],
        ),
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
