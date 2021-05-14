import 'package:elementa/app/routes/app_pages.dart';
import 'package:get/get.dart';

class SplashController extends GetxController {
  @override
  void onInit() async {
    await Future.delayed(Duration(seconds: 2));
    Get.offAllNamed(Routes.ELN);
    super.onInit();
  }
}
