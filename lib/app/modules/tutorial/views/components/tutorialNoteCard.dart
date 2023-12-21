import 'dart:io';

import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/models/note_model.dart';
import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/app/utilities/hex_color.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TutorialNoteCard extends StatefulWidget {
  late final NoteModel note;
  late final Function(NoteModel) onTap;
  TutorialNoteCard({required this.note, required this.onTap});

  @override
  State<StatefulWidget> createState() {
    return _TutorialNoteCardWithState();
  }
}

class _TutorialNoteCardWithState extends State<TutorialNoteCard> {

  @override
  Widget build(BuildContext context) {
    return InkWell(
        child: Hero(
            tag: "note-card-${widget.note.id}",
            child: Material(
              color: Theme.of(context!).colorScheme.background,
              child: Padding(
                padding:
                const EdgeInsets.only(bottom: 20.0, left: 2, right: 2, top: 2),
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(30),
                  decoration: widget.note.isMultiSelected == true ?
                  BoxDecoration(
                      border: Border.all(
                        color: Theme.of(context).colorScheme.surface,
                        width: 2,
                      ),boxShadow: [
                    BoxShadow(
                        color: HexColor("#efefef"), spreadRadius: 1, blurRadius: 1)
                  ], color: Theme.of(context!).colorScheme.surface, borderRadius: BorderRadius.circular(10)):
                  BoxDecoration(
                      boxShadow: [
                        BoxShadow(
                            color: HexColor("#efefef"), spreadRadius: 1, blurRadius: 1)
                      ], color: Theme.of(context!).colorScheme.surface, borderRadius: BorderRadius.circular(10)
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
                                        color: Theme.of(context).indicatorColor,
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
                          ],
                        ),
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
    if(widget.note.transcriptState == NoteModelTranscriptState.done){
      return IntrinsicHeight(
        child: Stack(
          children: [
            Column(
                children :[
                  widget.note.isImage ? Image.file(File(widget.note.audioFile)) :
                  Text(
                    widget.note.description,
                    style:
                    Theme
                        .of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(fontSize: 16),
                  ),
                  if(widget.note.translation != "") SizedBox(height: 10,),
                  if(widget.note.translation != "") Container(
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                        border: Border.all(
                            color: Theme.of(context).colorScheme.secondary
                        ),boxShadow: [
                      BoxShadow(
                          color: HexColor("#efefef"), spreadRadius: 1, blurRadius: 1)
                    ],
                        color: Theme.of(context!).colorScheme.surface, borderRadius: BorderRadius.circular(5)),
                    child: Text(
                      widget.note.translation,
                      style:
                      Theme
                          .of(context)
                          .textTheme
                          .displayLarge!
                          .copyWith(fontSize: 16, color: UiConstants.secondaryColor),
                    ),
                  )
                ]
            ),
          ],
        ),
      );
    }
    else{
    return Container();}
  }
}
