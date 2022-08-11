
import 'dart:convert';
import 'dart:io';

import 'package:elementa/app/app_api_url.dart';
import 'package:elementa/app/data/models/note_model.dart';
import 'package:elementa/app/services/google_service.dart';
import 'package:elementa/app/services/network_service.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:get/get.dart';
import 'package:sprintf/sprintf.dart';


class NotesApi extends GetxService {
  NetworkService networkService = Get.find<NetworkService>();
  SettingsService settingsService = Get.find<SettingsService>();

  Future<bool> createNote(NoteModel note, experimentID, noteDescriptions, sendBool) async {
     var api = settingsService.getAPI();
    switch (api) {
      case "ElabJournal":
        if(note.isImage){
          return await createPhotoNote_ElabJournal(note, experimentID);
        }
        else{
          return createNote_ElabJournal(note, experimentID);
        }
      case "RSpace":
        if(note.isImage){
          return await createPhotoNote_RSPace(note);
        }
        else if(note.isStepNote){
          return  createStepNote_RSPace(experimentID, noteDescriptions);
        }
        else{
          return  createNote_RSPace(experimentID, noteDescriptions, sendBool);
        }
      case "LabFolder":
        return await createNote_LabFolder(note, experimentID); //noteDescription overloaded with projectID
      default:
        print("[NOTE API] [ERROR] No valid API found in User Settings.");
        return false;
    }
  }
  /* Called when ElabJournal API is active */
  Future<bool> createNote_ElabJournal(NoteModel note, experimentID) async {
    var response = await networkService.post(
        sprintf(AppApiUrl.sections, [experimentID]),
        body: {"sectionType": "PARAGRAPH", "sectionHeader": "Elementa Note"});
    var expJournalID = response.data;
    response = await networkService.put(
        sprintf(AppApiUrl.sectionContent, [expJournalID]),
        body: note.toServer());
    return true;
  }

  /* Called when Labfolder API is active */
  Future<bool> createNote_LabFolder(NoteModel note, entryID) async {
    //Utilize entryID to append a note
    print("Adding note to $entryID");
    var response;
    if(!note.isImage){
        response = await networkService.post( 
        sprintf(LabFolderApi.notes, []),
        body: {"entry_id": entryID, "content": note.toServerLabFolder()});
    } else {
      var requestUrl = sprintf(LabFolderApi.noteImage, [entryID.toString(), note.audioFile.substring(note.audioFile.lastIndexOf('/')+1)]);
      print(requestUrl);
      List<int> fileData = File(note.audioFile).readAsBytesSync();
      response = await networkService.postImg(requestUrl,
      body: Stream.fromIterable(fileData.map((e) => [e])),
      //query: {"entry_id": entryID.toString()}, //create a Stream<List<int>>
      headers:{
        "contentType" : 'image/jpeg', // set content-length
      });
    }
    print("Status code for note creation: ${response.statusCode}");
    return true;
  }

  Future<String> createEntryLabFolder(experimentID) async{
    // CHECK IF THERE IS AN ENTRY CALLED ELEMENTA NOTES
    var response =
    await networkService.get(sprintf(LabFolderApi.protocols, [{"title" : "Elementa Notes", "expand" : "project"}]));
    if(response.data[0]["project_id"] == experimentID) {
      print('This project ID has an Elementa Notes entry section');
        return response.data['id'].toString();
      }
    else{
      // Make a new entry called "elementa notes"
      var response = await networkService.post(
          sprintf(LabFolderApi.newEntry, [experimentID]),
          body: {"project_id": experimentID.toString(), "title": "Elementa Notes"});
      return response.data['id'].toString();
    }
  }
  /* Called when ElabJournal API is active */
  Future<bool> createPhotoNote_ElabJournal(NoteModel note, experimentID) async {
    List<int> postData = File(note.audioFile).readAsBytesSync();
    var response2 = await 
    networkService.post(
        sprintf(AppApiUrl.sections, [experimentID]),
        body: {"sectionType": "IMAGE", "sectionHeader": "Elementa Photo Note"},
        headers: {"contentType" : 'application/json'}).then((response) => {
          print('first response: $response'),
        networkService.postImg(
  sprintf(AppApiUrl.images, [response.data, note.audioFile.substring(note.audioFile.lastIndexOf('/')+1)]),
  body: Stream.fromIterable(postData.map((e) => [e])), //create a Stream<List<int>>
  headers:{
      "contentType" : 'image/jpeg', // set content-length
    },
  ).then((value) => {
    print('the reponse after image upload was: $value')
  }).whenComplete(() => {print("FINALLY.")})
  });
    
    
    return true;
  }

  /* Called when RSpace API is active */
  Future<bool> createStepNote_RSPace(experimentID, updateNotes) async {
    print('we are now in the put command');
    var notes = json.encode(updateNotes);
    var decoded = json.decode(notes);
    print(notes);
    String id = decoded['id'];
    String content = decoded['content'];
    var response = await networkService.put(
        sprintf(RSpaceApi.protocols, [experimentID]),
        body:  {"fields": [
          {
            'id' : id,
            'content' : content
          }
        ]});
    print(response);
    return true;
  }

  Future<bool> createNote_RSPace(experimentID, updateNotes, sendBool) async {
    print('we are now in the put command');
    print('normal notes');
    var notes = json.encode(updateNotes);
    var decoded = json.decode(notes);
    print(notes);
    String id = decoded['id'];
    String content = decoded['content'];

    var response = await networkService.put(
        sprintf(RSpaceApi.protocols, [experimentID]),
        body:  {"fields": [
          {
            'id' : id,
            'content' : content
          }
        ]});
    print(response);
    return true;
  }

  /* Photo note for RSpace */
  Future<bool> createPhotoNote_RSPace(NoteModel note) async {
    print('uploading photo to RSPace');
    print('${note.audioFile}');
    var response = await networkService.postMultiPart(
        sprintf(RSpaceApi.images, []), note.audioFile);
    print(response);
    return true;
  }

//   Future<int>getRSpaceResultsID(experimentID) async{
//     // TODO DONT DO THIS API CALL FOR EVERY NOTE
//     var response = await networkService.get(sprintf(RSpaceApi.protocols, [experimentID]));
//     // SAVE ID
//     var resultsID = response.data['fields'][3]['id'] as int;
//     return resultsID;
// }

  // Future<String> getNotesRSpace(experimentID) async {
  //   NetworkService networkService = Get.find<NetworkService>();
  //   String originalNotes;
  //   var x = await networkService.get(sprintf(RSpaceApi.protocols, [experimentID]));
  //   originalNotes = x.data['fields'][3]['content'].toString();
  //   return originalNotes;
  // }

  Future<List<Map<dynamic,dynamic>>> getOriginalHtmlStepsRSpace(experimentID) async {
    var htmlStepsWithFieldID = <Map>[];
    // GET ALL ORIGINAL STEPS IN HTML AND PUT IN LIST
    var x = await networkService.get(sprintf(RSpaceApi.protocols, [experimentID]));
    var sections = x.data['fields'];
    var protocolSections = sections.where((element) => element['name'].toString().contains('Protocol Step'));

    // GET GENERAL NOTE SECTION AND ADD AT INDEX 0
    var noteSection = sections.where((element) => element['name'].toString() == "Elementa Notes").toList();
    var generalMapping = new Map();
    generalMapping['id'] = noteSection[0]['id'];
    generalMapping['content'] = noteSection[0]['content'];
    htmlStepsWithFieldID.add(generalMapping);

    // LOOP OVER PROTOCOL STEPS AND ADD TO HTMLSTEPS
    var listedProcs = protocolSections.toList();
    for(int i=0; i< protocolSections.length; i++) {
      var element = listedProcs[i];
      var mapping = new Map();
      mapping['id'] = element['id'];
      mapping['content'] = element['content'];
      htmlStepsWithFieldID.add(mapping);
    }
    return htmlStepsWithFieldID;
  }


  Future<bool> createNote_Google(List<NoteModel> notes, String experimentName, dynamic experimentID) async {
    GoogleService googleService = Get.find<GoogleService>();
    return await googleService.saveNotes(notes, experimentName, experimentID);
  }
}
