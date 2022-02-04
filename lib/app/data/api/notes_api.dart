import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:elementa/app/app_api_url.dart';
import 'package:elementa/app/app_config.dart';
import 'package:elementa/app/data/models/note_model.dart';
import 'package:elementa/app/services/google_service.dart';
import 'package:elementa/app/services/network_service.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:get/get.dart';
import 'package:sprintf/sprintf.dart';

import 'package:firebase_storage/firebase_storage.dart' as firebase_storage;
import 'package:path_provider/path_provider.dart';

class NotesApi extends GetxService {
  NetworkService networkService = Get.find<NetworkService>();
  SettingsService settingsService = Get.find<SettingsService>();
  firebase_storage.FirebaseStorage storage =
      firebase_storage.FirebaseStorage.instance;

  Future<bool> createNote(NoteModel note, experimentID, noteDescriptions, resultsID) async {
     var api = await settingsService.getAPI();
    switch (api) {
      case "ElabJournal":
        return createNote_ElabJournal(note, experimentID);
      case "RSpace":
        return  createNote_RSPace(note, experimentID, noteDescriptions, resultsID);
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

  /* Called when RSpace API is active */
  Future<bool> createNote_RSPace(NoteModel note, experimentID, noteDescriptions, resultsID) async {
    // GET DOCUMENT FOR THE RESULTS ID
    // TODO CREATE NOTE COLLECTION SO ONLY ONE API CALL IS NEEDED
    print(noteDescriptions);
    print('going to put commmand now');
    // USE RESULTS ID FOR PUT
    var response2 = await networkService.put(
        sprintf(RSpaceApi.protocols, [experimentID]),
        body:  {"fields": [
          {
            "id": resultsID,
            "content": note.toServerRSpace(noteDescriptions),
          }
        ]});
    print(response2);
    return true;
  }

  Future<int>getRSpaceResultsID(experimentID) async{
    // TODO DONT DO THIS API CALL FOR EVERY NOTE
    var response = await networkService.get(sprintf(RSpaceApi.protocols, [experimentID]));
    print("response gotten: $response");
    // SAVE ID
    var resultsID = response.data['fields'][3]['id'] as int;
    print("the resultsID = $resultsID");
    return resultsID;
}

  Future<String> getNotesRSpace(experimentID) async {
    NetworkService networkService = Get.find<NetworkService>();
    print("[PROTOCOL API] Getting all RSpace protocols/methods/contents for experiment");
    String originalNotes;
    var x = await networkService.get(sprintf(RSpaceApi.protocols, [experimentID]));
    print("[PROTOCOL API] Found Protocol in RSpace, mapping each field as Protocol Description.");
    originalNotes = x.data['fields'][3]['content'].toString();
    return originalNotes;
  }

  Future<bool> createNote_Google(List<NoteModel> notes, String experimentName) async {
    GoogleService googleService = Get.find<GoogleService>();
    return await googleService.saveNotes(notes, experimentName);
  }
    Future<void> uploadNoteAudio(String filePath, String transcript) async {
    print("[Network Service] Uploading audio data to ELEMENTA storage:  " +
        filePath);
    final Directory? directory = Platform.isAndroid
        ? await getExternalStorageDirectory()
        : await getApplicationDocumentsDirectory();

    var _documentsPath = directory!.path;
    var filename =
        filePath.substring(filePath.lastIndexOf(Platform.pathSeparator));
    var absolutePath = _documentsPath + Platform.pathSeparator + filename;
    File file = File(absolutePath);
    if (file.existsSync()) {
      String filename = getRandString(64) + ".wav";
      print("Saving on-cloud with filename: " + filename);
      // Create your custom metadata.
      firebase_storage.SettableMetadata metadata =
          firebase_storage.SettableMetadata(
        cacheControl: 'max-age=60',
        customMetadata: <String, String>{
          'transcript': transcript,
          'research': AppConfig.researchField,
        },
      );

      try {
        await firebase_storage.FirebaseStorage.instance
            .ref(filename)
            .putFile(file, metadata);
      } on firebase_storage.FirebaseException catch (e) {
        print(e.toString());
      } catch (e) {
        print(e.toString());
      }
    } else {
      print("The File doesn't exist. (incorrect URL?)");
    }
  }
  String getRandString(int len) {
    var random = Random.secure();
    var values = List<int>.generate(len, (i) => random.nextInt(255));
    return base64UrlEncode(values);
  }

}
