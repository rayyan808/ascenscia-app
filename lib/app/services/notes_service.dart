import 'dart:async';
import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/data/api/notes_api.dart';
import 'package:elementa/app/data/models/note_model.dart';
import 'package:elementa/app/services/elementa_service.dart';
import 'package:elementa/app/services/user_stats_service.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../data/models/experiment_model.dart';

class NotesService extends GetxService {
  NotesApi notesApi = Get.find<NotesApi>();
  UserStatsService userStatsService = Get.find<UserStatsService>();
  ElementaService elementaService = Get.find<ElementaService>();
  List<NoteModel> notes = [];
  StreamController<NoteModel> controller =
      StreamController<NoteModel>.broadcast();

  void deleteNote(note) {
    var index = notes.indexOf(note);
    if (index != -1) notes.removeAt(index);
  }


  void addNote(NoteModel noteModel) async {
    if (noteModel.description == "initial") {
      print(
          "[NOTE SERVICE] Saving untranscribed note.");
    }
    userStatsService.addNotesTakenCount();
    notes.add(noteModel);
  }


  void clearAllNotes(){
    notes = [];
  }
  Future<void> sendToElementa(filePath, transcript) async {
    elementaService.uploadNoteAudio(filePath, transcript);
  }
  Future<bool> sendToServer(expirmentId) async {
    List noteDescriptions = [];
    int resultsID = 0;

    // Sending notes count is used to check if it is the last note
    int sendingNotesCount = 0;
    int notesLen = checkLengthNotesElab();
    String notesDescriptions = "";
    try {
      for (var note in notes) {
        if (note.serverState == NoteModelServerState.sent) {
          print('note that was sent found!');
        }
        else {
          if (note.isImage == true) {
            print("Image note found, throwing through notes api..");
            await notesApi.createNote(
                note, expirmentId, notesDescriptions, resultsID).then((value) {
              note.serverState = NoteModelServerState.sent;
              controller.add(note);
            }).catchError((onError) {
              note.serverState = NoteModelServerState.failed;
              controller.add(note);
              throw new Exception();
            });
          }
          else {
            // ADD DESCRIPTION TO ONE STRING
            notesDescriptions = notesDescriptions + note.elabFormatting();
            print(notesDescriptions);
            sendingNotesCount++;
            if (sendingNotesCount == notesLen) {
              await notesApi.createNote(
                  note, expirmentId, notesDescriptions, resultsID).then((
                  value) {
                for (note in notes) {
                  note.serverState = NoteModelServerState.sent;
                  controller.add(note);
                }
              }).catchError((onError) {
                note.serverState = NoteModelServerState.failed;
                controller.add(note);
                throw new Exception();
              });
            }
          }
        }
      }
      return true;
    } on PlatformException catch (ex) {
      print(ex.message);
      return false;
    }
  }
  Future<bool> sendToServerLabFolder(ExperimentModel experimentModel) async {
    try {
      for (var note in notes) {
          var entryID = experimentModel.studyID;
        await notesApi.createNote(note, entryID, [], 0).then((value) {
          note.serverState = NoteModelServerState.sent;
          controller.add(note);
        });/*.catchError((onError) {
          
          note.serverState = NoteModelServerState.failed;
          controller.add(note);
          throw new Exception("Error during note upload to ELN");
        });*/
      }
      return true;
    } on PlatformException catch (ex) {
      print(ex.message);
      return false;
    }
  }

  Future<bool> sendNotesToServerRSpace(experimentID) async {
    // Current ids and their contents are retrieved, index of normal notes is 0
    List originalHTMLText = await notesApi.getOriginalHtmlStepsRSpace(
        experimentID);
    // print('original html text + ' + originalHTMLText.toString());

    // Get id of the the general notes section, and the original content
    String generalNotesContent = originalHTMLText[0]['content'].toString();
    var generalNotesID = originalHTMLText[0]['id'].toString();

    // Sending normal notes count is used to check if it is the last normal note
    int sendingNormalNotesCount = 0;
    int normalNotesLen = checkLengthGeneralNotesRSpace();
    // print('normal notes count = ' + normalNotesLen.toString());


    try {
    for (var note in notes) {
      if (note.serverState != NoteModelServerState.sent){
        if(note.isImage == true){
          var img = 'img';
          await notesApi.createNote(note, experimentID, img, 0).then((value) {
            note.serverState = NoteModelServerState.sent;
            controller.add(note);
          }).catchError((onError) {
            note.serverState = NoteModelServerState.failed;
            controller.add(note);
            throw new Exception();
          });
        }
      else if (note.isStepNote == true) {
        // print("the original html text for this step: " +
        //     originalHTMLText[note.stepNumber].toString());

        // THE THE ID OF THE STEPNOTE AND THE ORIGINAL CONTENT (WE ADD THE PLUS 1 BECAUSE THE 0th INDEX IS FOR NORMAL NOTES)
        var id = originalHTMLText[note.stepNumber + 1]['id'].toString();
        String content = originalHTMLText[note.stepNumber + 1]['content']
            .toString();

        // ADD THE CONTENT
        content = content +
            ''' \n <p><strong><span style="color: #e03e2d;"> Elementa step note taken at ${note
                .timeStamp.substring(0, 17).replaceAll("T", " ")} ${note
                .description} ${note
                .translation} </span></strong></p>''';

        // MAKE A NEW JSON
        var mapping = new Map();
        mapping['id'] = id;
        mapping['content'] = content;

        // SEND TO API
        await notesApi.createNote(note, experimentID, mapping, 0).then((value) {
          note.serverState = NoteModelServerState.sent;
          controller.add(note);
        }).catchError((onError) {
          note.serverState = NoteModelServerState.failed;
          controller.add(note);
          throw new Exception();
        });

        // IF ITS A NORMAL NOTE, KEEP ADDING UNTIL WE HAVE THE LAST NORMAL NOTE, THEN SEND TO SERVER
      } else {
        // ADD THE GENERAL NOTE TO THE CONTENT
        generalNotesContent = generalNotesContent +
            ''' \n <p><strong><span style="color: #e03e2d;"> Note taken at ${note
                .timeStamp.substring(0, 17).replaceAll("T", " ")}  ${note.description} ${note
                .translation} </span></strong></p>''';

        sendingNormalNotesCount++;

        // LAST NORMAL NOTE WAS ADDED, SENDING TO API
        if(sendingNormalNotesCount == normalNotesLen) {
          // print('normal notes count reached + ' + generalNotesContent);
          // Make a new json
          var mapping = new Map();
          mapping['id'] = generalNotesID;
          mapping['content'] = generalNotesContent;
          await notesApi.createNote(note, experimentID, mapping, 0).then((
              value) {
            // SET ALL GENERAL NOTES TO SENT
            for (note in notes) {
              if (note.isStepNote == false) {
                note.serverState = NoteModelServerState.sent;
                controller.add(note);
              }
            }
          }).catchError((onError) {
            note.serverState = NoteModelServerState.failed;
            controller.add(note);
            throw new Exception();
          });
        }
        }
      }}
        return true;
      } on PlatformException catch (ex) {
        print(ex.message);
        return false;
      }
  }

  // ALL NORMAL NOTES
  int checkLengthGeneralNotesRSpace(){
    var count = 0;
    for (var note in notes){
      if (note.isStepNote == false && note.isImage == false) {
        // print('normal note found');
        count++;
      }
    }
    return count;
  }

  // ALL NOTES BUT THE IMG NOTES
  int checkLengthNotesElab(){
    var count = 0;
    for (var note in notes){
      if (note.isImage == false && note.serverState != NoteModelServerState.sent) {
        count++;
      }
    }
    return count;
  }




  Future<bool> sendToServerGoogleDrive(ExperimentModel experiment) async {
      return await notesApi.createNote_Google(notes, experiment.name, experiment.studyID);
  }

  void reset() {
    notes = [];
  }
}
