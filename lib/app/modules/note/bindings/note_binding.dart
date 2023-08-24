import 'package:elementa/app/services/notes_service.dart';
import 'package:get/get.dart';
import 'package:elementa/app/modules/note/controllers/note_controller.dart';

class NoteBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<NoteController>(
      () => NoteController(),
    );
    Get.lazyPut<NotesService>(
      () => NotesService(),
    );
  }
}
