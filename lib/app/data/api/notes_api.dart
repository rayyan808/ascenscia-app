import 'package:elementa/app/app_api_url.dart';
import 'package:elementa/app/data/models/note_model.dart';
import 'package:elementa/app/services/network_service.dart';
import 'package:get/get.dart';
import 'package:sprintf/sprintf.dart';

class NotesApi extends GetxService {
  var networkService = Get.put(NetworkService());

  Future<bool> createNote(NoteModel note, expirmentId) async {
    var response = await networkService.post(
        sprintf(AppApiUrl.sections, [expirmentId]),
        body: {"sectionType": "PARAGRAPH", "sectionHeader": "Elementa Note"});
    var expJournalID = response.data;
    response = await networkService.put(
        sprintf(AppApiUrl.sectionContent, [expJournalID]),
        body: note.toServer());
    return true;
  }
}
