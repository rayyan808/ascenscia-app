import 'package:elementa/app/app_api_url.dart';
import 'package:elementa/app/data/converters/XMLParser.dart';
import 'package:elementa/app/data/models/note_model.dart';
import 'package:elementa/app/services/google_service.dart';
import 'package:elementa/app/services/network_service.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:get/get.dart';
import 'package:sprintf/sprintf.dart';

class NotesApi extends GetxService {
  NetworkService networkService = Get.find<NetworkService>();
  GoogleService googleService = Get.find<GoogleService>();
  SettingsService settingsService = Get.find<SettingsService>();
  XMLParser xmlParser = XMLParser();
  Future<bool> createNote(NoteModel note, experimentID) async {
    switch (settingsService.getAPI()) {
      case "ElabJournal":
        return createNote_ElabJournal(note, experimentID);
      case "Google":
        return createNote_XML(note, experimentID);
      default:
        print("[NOTE API] [ERROR] No valid API found in User Settings.");
        return false;
    }
  }
  /* Called when ElabJournal AP is active */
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

  Future<bool> createNote_XML(NoteModel note, String experimentID) async {
    return await xmlParser.createNote(note, experimentID);
  }
}
