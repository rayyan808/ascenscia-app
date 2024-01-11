import 'dart:io';

import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/models/note_model.dart';
import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/services/notes_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/app/utilities/hex_color.dart';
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
  SettingsService settingsService = Get.find<SettingsService>();
  NotesService notesService = Get.find<NotesService>();
  @override
  Widget build(BuildContext context) {
    return InkWell(
        onLongPress: () {
          controller.multiSelectedNote(widget.note);
        },
        onTap: () {
          print(controller.selectingState);
          if (controller.selectingState == SelectingState.multi) {
            controller.multiSelectedNote(widget.note);
          } else {
            if (!widget.note.isImage) {
              widget.onTap.call(widget.note);
            }
          }
        },
        child: Hero(
            tag: "note-card-${widget.note.id}",
            child: Material(
              type: MaterialType.transparency,
              child: Padding(
                padding: const EdgeInsets.only(
                    bottom: 20.0, left: 2, right: 2, top: 2),
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(30),
                  decoration: widget.note.isMultiSelected == true
                      ? BoxDecoration(
                          border: Border.all(
                            color: Theme.of(context)
                                .colorScheme
                                .primary
                                .withOpacity(0.8),
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                                color: HexColor("#efefef"),
                                spreadRadius: 1,
                                blurRadius: 1)
                          ],
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(10))
                      : BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(10)),
                  child: Material(
                    type: MaterialType.transparency,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            widget.note.isStepNote == true
                                ? Container(
                                    margin: EdgeInsets.only(right: 0),
                                    child: Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 10),
                                      child: Container(
                                          height: 24,
                                          // padding: EdgeInsets.all(5),
                                          decoration: BoxDecoration(
                                              color: UiConstants.secondaryColor,
                                              borderRadius:
                                                  BorderRadius.circular(5)),
                                          child: Center(
                                            widthFactor: 1.5,
                                            child: Text(
                                              settingsService.getAPI() ==
                                                      "LabOperator"
                                                  ? "Note for step ${controller.currentStepLabOperator}.${controller.currentSubStep}"
                                                  : "Note for step ${widget.note.stepNumber + 1}, ${controller.protocolNamesList[widget.note.protocolNumber]}",
                                              style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold),
                                            ),
                                          )),
                                    ),
                                  )
                                : Container(),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Container(
                                  height: 24,
                                  // padding: EdgeInsets.all(5),
                                  decoration: BoxDecoration(
                                      color: UiConstants.secondaryColor,
                                      borderRadius: BorderRadius.circular(5)),
                                  child: Center(
                                    widthFactor: 1.2,
                                    child: Text(
                                      "${widget.note.timeStamp.substring(0, 16).replaceAll('T', ' ')}",
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  )),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Container(
                                  height: 24,
                                  // padding: EdgeInsets.all(5),
                                  decoration: BoxDecoration(
                                      color: widget.note.serverState ==
                                              NoteModelServerState.sent
                                          ? Colors.green
                                          : widget.note.serverState ==
                                                  NoteModelServerState.failed
                                              ? UiConstants.redAccent
                                              : widget.note.serverState ==
                                                      NoteModelServerState
                                                          .editedNotSent
                                                  ? UiConstants.redAccent
                                                  : widget.note.serverState ==
                                                          NoteModelServerState
                                                              .editedSent
                                                      ? Colors.green
                                                      : UiConstants
                                                          .informationTextColor,
                                      borderRadius: BorderRadius.circular(5)),
                                  child: Center(
                                    widthFactor: 1.2,
                                    child: Text(
                                      widget.note.serverState ==
                                              NoteModelServerState.sent
                                          ? "Note sent"
                                          : widget.note.serverState ==
                                                  NoteModelServerState.failed
                                              ? "Note sending failed"
                                              : widget.note.serverState ==
                                                      NoteModelServerState
                                                          .editedNotSent
                                                  ? "Note edited, not sent"
                                                  : widget.note.serverState ==
                                                          NoteModelServerState
                                                              .editedSent
                                                      ? "Note edited, sent"
                                                      : "Note not sent",
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  )),
                            )
                          ],
                        ),
                        _getBody(context),
                      ],
                    ),
                  ),
                ),
              ),
            )));
  }

  Widget _getBody(BuildContext context) {
    // if (widget.note.isImage){
    //   debugPrint('found an image!');
    //   return Image.file(File(widget.note.audioFile));
    // }
    if (widget.note.transcriptState == NoteModelTranscriptState.waiting) {
      return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              primary: Theme.of(context).colorScheme.primary,
            ),
            onPressed: () {
              setState(() {
                _trancribingLoadingState = true;
              });
              notesService.getNoteTranscript(widget.note);
            },
            child: Text(
              "get transcription".toUpperCase(),
              style: Theme.of(context).textTheme.button,
            ),
          ));
    } else if (widget.note.transcriptState == NoteModelTranscriptState.done) {
      return IntrinsicHeight(
        child: Stack(
          children: [
            Column(children: [
              widget.note.isImage
                  ? Image.file(File(widget.note.audioFile))
                  : Text(
                      widget.note.description,
                      style: Theme.of(context)
                          .textTheme
                          .displayLarge!
                          .copyWith(fontSize: 16),
                    ),
              if (widget.note.translation != "")
                SizedBox(
                  height: 10,
                ),
              if (widget.note.translation != "")
                Container(
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                      color: Theme.of(context).shadowColor,
                      borderRadius: BorderRadius.circular(5)),
                  child: Text(
                    widget.note.translation,
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(fontSize: 16),
                  ),
                )
            ]),
            //_getOverLay()
          ],
        ),
      );
    } else if (_trancribingLoadingState == true) {
      return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                primary: Theme.of(context).colorScheme.primary,
              ),
              onPressed: () {
                print(widget.note.transcriptState);
              },
              child: LinearProgressIndicator(color: Colors.white)));
    }
    return Container();
  }

  // _getOverLay() {
  //   if (widget.note.serverState == NoteModelServerState.sent)
  //     return Container(
  //       color: Colors.white70,
  //       width: double.infinity,
  //       // height: context.size.height,
  //       child: Center(
  //           child: Icon(
  //         Icons.check_circle,
  //         size: 50,
  //         color: Colors.green,
  //       )),
  //     );
  //   if (widget.note.serverState == NoteModelServerState.failed)
  //     return Container(
  //       color: Colors.white70,
  //       width: double.infinity,
  //       // height: double.infinity,
  //       child: Center(
  //           child: Icon(
  //         Icons.error_outline,
  //         size: 50,
  //         color: UiConstants.redAccent,
  //       )),
  //     );
  //   else
  //     return Container();
  // }
}
