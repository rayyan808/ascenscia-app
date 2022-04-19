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

  Future<bool> createNote(NoteModel note, experimentID, noteDescriptions, resultsID) async {
     var api = settingsService.getAPI();
    switch (api) {
      case "ElabJournal":
        if(note.isImage){
          return createPhotoNote_ElabJournal(note, experimentID);
        }
        else{
          return createNote_ElabJournal(note, experimentID);
        }
      case "RSpace":
        if(note.isImage){
          return createPhotoNote_RSPace(note);
        }
        else{
          return  createNote_RSPace(note, experimentID, noteDescriptions, resultsID);
        }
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

  /* Called when ElabJournal API is active */
  Future<bool> createPhotoNote_ElabJournal(NoteModel note, experimentID) async {
    print("POSTING IMG..");
    var response = await networkService.post(
        sprintf(AppApiUrl.sections, [experimentID]),
        body: {"sectionType": "IMAGE", "sectionHeader": "Elementa Photo Note"});
    var expJournalID = response.data;
    print('first reponse: $response');
    print('note file name is: ${note.audioFile}');
    String filename = note.audioFile.substring(note.audioFile.lastIndexOf('/')+1);
    print("file name was: $filename");
    networkService.postImg(
        sprintf(AppApiUrl.images, [expJournalID]), note.audioFile, headers: {"Content-Type": "image/jpeg", "Connection": "keep-alive"}, query: {"fileName":filename}).then((res) => {
          print("got response: $res")
        }).catchError((err) => print("Got error: $err"));
    print('the reponse was: $response');
    return true;
  }

  /* Called when RSpace API is active */
  Future<bool> createNote_RSPace(NoteModel note, experimentID, noteDescriptions, resultsID) async {
    // GET DOCUMENT FOR THE RESULTS ID
    // TODO CREATE NOTE COLLECTION SO ONLY ONE API CALL IS NEEDED
    // USE RESULTS ID FOR PUT
    var response2 = await networkService.put(
        sprintf(RSpaceApi.protocols, [experimentID]),
        body:  {"fields": [
          {
            "id": resultsID,
            "content": note.toServerRSpace(noteDescriptions),
          }
        ]});
    return true;
  }

  /* Photo note for RSpace */
  Future<bool> createPhotoNote_RSPace(NoteModel note) async {
    print('uploading photo to RSPace');
    print('${note.audioFile}');
    var response = await networkService.postImg(
        sprintf(RSpaceApi.images, []), note.audioFile);
    print(response);
    return true;
  }

  Future<int>getRSpaceResultsID(experimentID) async{
    // TODO DONT DO THIS API CALL FOR EVERY NOTE
    var response = await networkService.get(sprintf(RSpaceApi.protocols, [experimentID]));
    // SAVE ID
    var resultsID = response.data['fields'][3]['id'] as int;
    return resultsID;
}

  Future<String> getNotesRSpace(experimentID) async {
    NetworkService networkService = Get.find<NetworkService>();
    String originalNotes;
    var x = await networkService.get(sprintf(RSpaceApi.protocols, [experimentID]));
    originalNotes = x.data['fields'][3]['content'].toString();
    return originalNotes;
  }

  Future<bool> createNote_Google(List<NoteModel> notes, String experimentName, dynamic experimentID) async {
    GoogleService googleService = Get.find<GoogleService>();
    return await googleService.saveNotes(notes, experimentName, experimentID);
  }
}
