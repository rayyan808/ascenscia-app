import 'dart:io';

import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/data/models/note_model.dart';
import 'package:elementa/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:elementa/app/utilities/hex_color.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NoteCard extends StatefulWidget {
  late final NoteModel note;
  late final Function(NoteModel) onTap;
  NoteCard({required this.note, required this.onTap});

  @override
  State<StatefulWidget> createState() {
    return _NoteCardWithState();
  }
}

class _NoteCardWithState extends State<NoteCard> {
  bool _trancribingLoadingState = false;
  ExperimentController controller = Get.find<ExperimentController>();

  @override
  Widget build(BuildContext context) {
      return InkWell(
      onLongPress: (){
        controller.multiSelectedNote(widget.note);
      },
      onTap: () {
        print(controller.selectingState);
        if(controller.selectingState == SelectingState.multi){
          controller.multiSelectedNote(widget.note);
        }
        else{
          if(!widget.note.isImage){
            widget.onTap.call(widget.note);
          }
        }
      },
      child: Hero(
        tag: "note-card-${widget.note.id}",
        child: Material(
          type: MaterialType.transparency,
          child: Padding(
            padding:
                const EdgeInsets.only(bottom: 20.0, left: 2, right: 2, top: 2),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.all(30),
            decoration: widget.note.isMultiSelected == true ?
            BoxDecoration(
                border: Border.all(
                    color: UiConstants.primaryColor.withOpacity(0.8),
                    width: 2,
              ),boxShadow: [
              BoxShadow(
                  color: HexColor("#efefef"), spreadRadius: 1, blurRadius: 1)
            ], color: Colors.white, borderRadius: BorderRadius.circular(10)):
            BoxDecoration(
                boxShadow: [
              BoxShadow(
                  color: HexColor("#efefef"), spreadRadius: 1, blurRadius: 1)
            ], color: Colors.white, borderRadius: BorderRadius.circular(10)
            ),
            child: Material(
              type: MaterialType.transparency,
              child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    widget.note.isStepNote == true
                        ? Container(
                      margin: EdgeInsets.only(right: 5.0),
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: Container(
                            height: 24,
                            // padding: EdgeInsets.all(5),
                            decoration: BoxDecoration(
                                color: UiConstants.informationTextColor,
                                borderRadius: BorderRadius.circular(5)),
                            child: Center(
                              widthFactor: 1.5,
                              child: Text(
                                "Note for step ${widget.note.stepNumber + 1}",
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold),
                              ),
                            )),
                      ),
                    ) : Container(),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: Container(
                          height: 24,
                          // padding: EdgeInsets.all(5),
                          decoration: BoxDecoration(
                              color: UiConstants.secondaryColor,
                              borderRadius: BorderRadius.circular(5)),
                          child: Center(
                            widthFactor: 1.2,
                            child: Text(
                              "${widget.note.timeStamp.substring(0,16).replaceAll('T', ' ')}",
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold),
                            ),
                          )),
                    )
                  ],
                ),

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
    )
      )
      );
  }

  Widget _getBody(BuildContext context) {
    ExperimentController controller = Get.find<ExperimentController>();
    if (widget.note.isImage){
      print('found an image!');
      return Image.file(File(widget.note.audioFile));
    }
    if (widget.note.transcriptState == NoteModelTranscriptState.waiting) {
      return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              primary: UiConstants.primaryColor,
            ),
            onPressed: () {
              setState(() {
                _trancribingLoadingState = true;
              });
              controller.getNoteTranscript(widget.note);
            },
            child: Text(
              "get transcription".toUpperCase(),
              style: Theme
                  .of(context)
                  .textTheme
                  .button,
            ),
          ));
    } else if(widget.note.transcriptState == NoteModelTranscriptState.done){
      return IntrinsicHeight(
        child: Stack(
          children: [
            Column(
              children :[
                Text(
                    widget.note.description,
                      style:
                      Theme
                          .of(context)
                          .textTheme
                          .headline1!
                          .copyWith(fontSize: 16),
                    ),
                if(widget.note.translation != "") SizedBox(height: 10,),
                if(widget.note.translation != "") Container(
                  padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                        border: Border.all(
                          color: UiConstants.secondaryColor
                        ),boxShadow: [
                      BoxShadow(
                          color: HexColor("#efefef"), spreadRadius: 1, blurRadius: 1)
                    ],
                        color: Colors.white38, borderRadius: BorderRadius.circular(5)),
                  child: Text(
                    widget.note.translation,
                    style:
                    Theme
                        .of(context)
                        .textTheme
                        .headline1!
                        .copyWith(fontSize: 16),
                  ),
                )
              ]
            ),
            _getOverLay()
          ],
        ),
      );
    }
    else if (_trancribingLoadingState == true) {
      return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              primary: UiConstants.primaryColor,
            ),
            onPressed: () {
              print(widget.note.transcriptState);
            },
            child: LinearProgressIndicator(color: Colors.white)
          ));
    }
      return Container();
    }


  _getOverLay() {
    if (widget.note.serverState == NoteModelServerState.sent)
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
    if (widget.note.serverState == NoteModelServerState.failed)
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
