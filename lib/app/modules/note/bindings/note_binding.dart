import 'package:ascenscia/app/services/notes_service.dart';
import 'package:get/get.dart';
import 'package:ascenscia/app/modules/note/controllers/note_controller.dart';

class NoteBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<NoteController>(() => NoteController(), fenix: true);
    Get.lazyPut<NotesService>(
      () => NotesService(),
    );
  }
}
