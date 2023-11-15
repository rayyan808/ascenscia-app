import 'package:get/get.dart';
import 'package:ascenscia/app/modules/elabjournallogin/controllers/elabjournallogin_controller.dart';

class ElabJournalLoginBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ElabJournalLoginController>(
      () => ElabJournalLoginController(),
    );
  }
}
