import 'package:ascenscia/app/modules/autologin/controllers/autologin_controller.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

class AutoLoginView extends StatelessWidget {
  AutoLoginController controller = Get.find<AutoLoginController>();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        padding: const EdgeInsets.all(20.0),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('Waking up assistant..',
              textAlign: TextAlign.center,
              style: Theme.of(Get.context!).textTheme.headline1),
          SizedBox(
            height: 10,
          ),
          //Text('${controller.untranscribedNotesCount}', textAlign: TextAlign.center,
          //style: Theme.of(Get.context!).textTheme.headline1),
          Container(
            height: 250,
            width: 250,
            child: Lottie.asset('assets/lottie/loading.json'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              primary: UiConstants.secondaryColor,
            ),
            onPressed: () {
              controller.logOut(true);
            },
            child: Text(
              "Return to login".toUpperCase(),
              style: Theme.of(context).textTheme.button,
            ),
          )
        ]),
      ),
    );
  }
}
