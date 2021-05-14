import 'package:elementa/app/data/api/notes_api.dart';
import 'package:elementa/app/data/api/protocol_api.dart';
import 'package:elementa/app/services/notes_service.dart';
import 'package:elementa/app/services/voice_assistant_service.dart';
import 'package:get/get.dart';
import 'package:elementa/app/modules/experiment/controllers/experiment_controller.dart';

class ExperimentBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ExperimentController>(
      () => ExperimentController(),
    );
    Get.lazyPut<ProtocolApi>(
      () => ProtocolApi(),
    );
    Get.lazyPut<NotesApi>(
      () => NotesApi(),
    );
    Get.lazyPut<VoiceAssistantService>(
      () => VoiceAssistantService(),
    );
    Get.lazyPut<NotesService>(
      () => NotesService(),
    );
  }
}
