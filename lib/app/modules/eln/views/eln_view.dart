import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/modules/eln/views/components/carousel.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:elementa/app/widgets/app_state_handler.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:elementa/app/modules/eln/controllers/eln_controller.dart';

class ElnView extends GetView<ElnController> {
  ElnController controller = Get.find<ElnController>();
  @override
  Widget build(BuildContext context) {
    return AppStateHandler(
      onRetry: () => {},
      state: controller.loadingState,
      child: Scaffold(
        body: Container(
          padding: EdgeInsets.all(20),
          width: double.infinity,
          height: double.infinity,
          decoration:
              BoxDecoration(gradient: UiConstants.mainBackgroundGradient),
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: UiConstants.secondaryColor,
                      ),
                      onPressed: () {
                        controller.logOut(true);
                      },
                      child: Text(
                        "logout".toUpperCase(),
                        style: Theme.of(context).textTheme.button,
                      ),
                    )
                  ],
                ),
                SizedBox(
                  height: 20,
                ),
                Text(
                  "Choose Connection",
                  style: Theme.of(Get.context!).textTheme.headline1,
                ),
                SizedBox(
                  height: 20,
                ),
                Carousel(),
                SizedBox(
                  height: 20,
                ),
                SizedBox(
                  height: 45,
                  width: MediaQuery.of(context).size.width * 0.7,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12))),
                    onPressed: () {
                      controller.choose();
                    },
                    child: Text(
                      "Choose".toUpperCase(),
                      style: Theme.of(Get.context!).textTheme.button,
                    ),
                  ),
                ),
                SizedBox(
                  height: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
