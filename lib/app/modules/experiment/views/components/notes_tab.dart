import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/modules/experiment/views/components/note_card.dart';
import 'package:ascenscia/app/modules/experiment/views/components/sending_notes.dart';
import 'package:ascenscia/app/modules/experiment/views/components/summarizing_notes.dart';
import 'package:ascenscia/app/modules/experiment/views/components/transcribing_notes.dart';
import 'package:ascenscia/app/services/notes_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/app/widgets/app_state_handler.dart';
import 'package:ascenscia/app/widgets/confirm_dialog.dart';
import 'package:ascenscia/main.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class NotesTab extends StatelessWidget {
  final ExperimentController experimentController;
  final NotesService notesService = getIt<NotesService>();
  final SettingsService settingsService;
  final BuildContext? context;
  final Function() onSendToEln;
  final Function() onTranscribeAllNotes;
  final Function() cancelMultiSelect;
  final LoadingState transcriptionState;
  final SelectingState selectingState;
  final LoadingState sendToElnState;
  final LoadingState genericNotesLoadingState;
  final LoadingState protocolizingState;

  NotesTab(
      {required this.onSendToEln,
      required this.sendToElnState,
      required this.onTranscribeAllNotes,
      required this.transcriptionState,
      required this.selectingState,
      required this.genericNotesLoadingState,
      required this.protocolizingState,
      required this.cancelMultiSelect,
      required this.experimentController,
      required this.settingsService,
      this.context});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: experimentController),
          ChangeNotifierProvider.value(value: notesService),
        ],
        child: Consumer2<ExperimentController, NotesService>(
          builder: (context, experimentController, notesService, _) {
            if (sendToElnState == LoadingState.waiting) {
              return Container(
                child: SendingNotesOverlay(),
              );
            } else if (transcriptionState == LoadingState.waiting) {
              return Container(
                child: TranscribingNotesOverlay(
                    experimentController: experimentController),
              );
            } else if (genericNotesLoadingState == LoadingState.waiting) {
              return Container(
                child: NotesLoadingOverlay(text: 'Working some magic..')
              );
            } else {
              return Column(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: buildChild(context),
                      ),
                    ),
                    SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _getMultiSelectButtons(context),
                        SizedBox(width: 10),
                      ],
                    ),
                    SizedBox(height: 20),
                  ],
              );
            }
          },
        ));
  }

  Widget buildChild(BuildContext context) {
    if (notesService.notes.length > 0)
      return ListView.builder(
          itemCount: notesService.notes.length,
          itemBuilder: (context, index) {
            final reversedIndex = notesService.notes.length - 1 - index;
            return NoteCard(
                isSingleNote: false,
                note: notesService.notes[reversedIndex],
                experimentController: experimentController,
                settingsService: settingsService);
          });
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
              color: Theme.of(context).indicatorColor,
              size: 40,
            )),
        SizedBox(
          height: 20,
        ),
        Text(
          "No notes added yet.",
          style: TextStyle(color: Theme.of(context).indicatorColor),
        )
      ],
    );
  }

  _getMultiSelectButtons(BuildContext context) {
    if (selectingState == SelectingState.multi) {
      return Row(children: [
        ElevatedButton(
          style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).indicatorColor,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12))),
          onPressed: () {
            cancelMultiSelect();
          },
          child: Text(
            "Cancel".toUpperCase(),
            style: Theme.of(context)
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
            backgroundColor: UiConstants.redAccent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: () async {
            var confirmDelete = await showDialog<bool>(
              context: context,
              builder: (BuildContext context) {
                return ConfirmDialog(
                  title: DialogTitle.areYouSure,
                  content: DialogMessage.deleteNote,
                  cancelAction: DialogActions.cancel,
                  proceedAction: DialogActions.delete,
                );
              },
            );

            if (confirmDelete == true) {
              notesService.deleteMultipleNotes();
            }
          },
          child: Text(
            "Delete".toUpperCase(),
            style: Theme.of(context).textTheme.labelLarge,
          ),
        ),
      ]);
    } else {
      return Container();
    }
  }
}
