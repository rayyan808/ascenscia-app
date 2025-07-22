import 'dart:io';

import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/models/note_model.dart';
import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/modules/note/views/note_view.dart';
import 'package:ascenscia/app/services/notes_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/main.dart';
import 'package:flutter/material.dart';

class NoteCard extends StatefulWidget {
  final ExperimentController experimentController;
  final SettingsService settingsService;
  final NotesService notesService = getIt<NotesService>();
  late final NoteModel note;
  final bool isSingleNote;

  NoteCard({
    required this.note,
    required this.settingsService,
    required this.experimentController,
    this.isSingleNote = true,
  });

  @override
  State<StatefulWidget> createState() {
    return _NoteCardWithState();
  }
}

class _NoteCardWithState extends State<NoteCard> with RestorationMixin {
  RestorableBool _trancribingLoadingState = RestorableBool(false);

  late SettingsService settingsService;
  NotesService notesService = getIt<NotesService>();

  @override
  String? get restorationId => 'note_card-${widget.note.hashCode}';

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    registerForRestoration(
        _trancribingLoadingState, 'transcribingLoadingState');
  }

  @override
  void initState() {
    super.initState();
    settingsService = widget.settingsService;
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
        onLongPress: () {
          if (notesService.getSelectingState() == SelectingState.multi) {
             widget.experimentController.cancelMultiSelect();
          } else{
            notesService.setMultiSelectedNote(widget.note);
          }
        },
        onTap: () {
          if (notesService.getSelectingState() == SelectingState.multi) {
            notesService.setMultiSelectedNote(widget.note);
          } else {
            if (!widget.note.isImage && !widget.isSingleNote) {
              Navigator.of(context).push(
                MaterialPageRoute(
                  fullscreenDialog: true,
                  builder: ((context) {
                    return NoteView(
                      experimentController: widget.experimentController,
                      noteModel: widget.note,
                    );
                  }),
                ),
              );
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
                                          padding: EdgeInsets.all(5),
                                          decoration: BoxDecoration(
                                              color: UiConstants.secondaryColor,
                                              borderRadius:
                                                  BorderRadius.circular(5)),
                                          child: Center(
                                            widthFactor: 1.5,
                                            child: Text(
                                              settingsService.getAPI() ==
                                                      "LabOperator"
                                                  ? "Note for step ${notesService.experimentState.value.currentStepLabOperator}.${notesService.experimentState.value.currentSubStep}"
                                                  : settingsService.getAPI() ==
                                                          "SciNote"
                                                      ? "Note for step ${widget.note.stepNumber + 1} in ${widget.note.protocolName}"
                                                      : "Note for step ${widget.note.stepNumber + 1}, ${widget.note.protocolName}",
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .displayLarge!
                                                  .copyWith(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Colors.white),
                                            ),
                                          )),
                                    ),
                                  )
                                : Container(),
                                widget.note.isOcrNote == true
                                ? Container(
                                    margin: EdgeInsets.only(right: 0),
                                    child: Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 10),
                                      child: Container(
                                          padding: EdgeInsets.all(5),
                                          decoration: BoxDecoration(
                                              color: UiConstants.secondaryColor,
                                              borderRadius:
                                                  BorderRadius.circular(5)),
                                          child: Center(
                                            widthFactor: 1.5,
                                            child: Text(
                                              "Photo-to-text note",
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .displayLarge!
                                                  .copyWith(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Colors.white),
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
                                      style: Theme.of(context)
                                          .textTheme
                                          .displayLarge!
                                          .copyWith(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white),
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
                                      style: Theme.of(context)
                                          .textTheme
                                          .displayLarge!
                                          .copyWith(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white),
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
    if (widget.note.transcriptState == NoteModelTranscriptState.waiting) {
      return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
            ),
            onPressed: () {
              setState(() {
                _trancribingLoadingState.value = true;
              });
              notesService.getNoteTranscript(widget.note);
            },
            child: Text(
              "get transcription".toUpperCase(),
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ));
    } else if (widget.note.transcriptState == NoteModelTranscriptState.done) {
      return IntrinsicHeight(
        child: Stack(
          children: [
            Column(children: [
             widget.note.isImage
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxHeight: 300, // adjust as needed
                            maxWidth: double.infinity,
                          ),
                          child: Image.file(
                            File(widget.note.audioFile),
                            fit: BoxFit.contain,
                          ),
                        ),
                        if (widget.note.imageCaption.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            "Caption: ${widget.note.imageCaption}",
                            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                                  fontStyle: FontStyle.italic,
                                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                                ),
                          ),
                        ],
                      ],
                    )
                  : Text(
                      widget.note.description,
                      style: Theme.of(context).textTheme.labelLarge!.copyWith(
                          color: Theme.of(context).colorScheme.secondary),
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
                    style: Theme.of(context).textTheme.labelLarge!.copyWith(
                        color: Theme.of(context).colorScheme.secondary),
                  ),
                )
            ]),
          ],
        ),
      );
    } else if (_trancribingLoadingState == true) {
      return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
              ),
              onPressed: () {
                print(widget.note.transcriptState.toString());
              },
              child: LinearProgressIndicator(color: Colors.white)));
    }
    return Container();
  }
}
