import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:audioplayers/audioplayers.dart';

class NotificationService extends GetxService {
  BuildContext? context = Get.context;

  void notifyClient(String s) async {
    BuildContext? context = Get.context;
    Get.snackbar("Message: ", s,
        duration: Duration(seconds: 2),
        margin: EdgeInsets.all(10),
        backgroundColor: Theme.of(context!).colorScheme.primary,
        colorText: Colors.white,
        forwardAnimationCurve: Curves.bounceIn,
        snackPosition: SnackPosition.TOP);
  }

  void notifyClientError(String s) async {
    debugPrint("Notfying client: " + s);
    Get.snackbar("Message: ", s,
        duration: Duration(seconds: 3),
        backgroundColor: Colors.red,
        margin: EdgeInsets.all(10),
        instantInit: true,
        colorText: Colors.white,
        forwardAnimationCurve: Curves.bounceIn,
        snackPosition: SnackPosition.TOP);
  }

  void notifyClientSuccess(String s) async {
    debugPrint("Notfying client: " + s);
    Get.snackbar("Message: ", s,
        duration: Duration(seconds: 2),
        margin: EdgeInsets.all(10),
        backgroundColor: Color.fromARGB(255, 5, 130, 9),
        colorText: Colors.white,
        forwardAnimationCurve: Curves.bounceIn,
        snackPosition: SnackPosition.TOP);
  }

  void notifyClientNegative(String s) async {
    debugPrint("Notfying client: " + s);
    Get.snackbar("Message: ", s,
        duration: Duration(seconds: 2),
        backgroundColor: Theme.of(context!).colorScheme.primary,
        colorText: Colors.orangeAccent,
        snackPosition: SnackPosition.TOP);
  }

  void playLocalAudio(String path) async {
    var player = AudioPlayer();
    await player.play(AssetSource(path));
    player.onPlayerComplete.listen((_) {
      player.dispose();
    });
  }
}
