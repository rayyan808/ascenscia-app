import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/modules/eln/controllers/eln_controller.dart';
import 'package:ascenscia/app/modules/eln/views/components/carousel.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/main.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

class ElnView extends GetView<ElnController> {
  final ElnController controller = Get.find<ElnController>();
  final SettingsService settingsService = getIt<SettingsService>();

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: GetBuilder<ElnController>(
          builder: (elnController) => Scaffold(
                backgroundColor: Theme.of(context).colorScheme.background,
                body: SafeArea(
                  child: Container(
                    padding: EdgeInsets.all(20),
                    width: double.infinity,
                    height: double.infinity,
                    decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.background),
                    child: elnController.loadingState == LoadingState.done
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Theme.of(context)
                                          .unselectedWidgetColor,
                                    ),
                                    onPressed: () {
                                      elnController.logOut();
                                    },
                                    child: Text(
                                      "logout".toUpperCase(),
                                      style: Theme.of(Get.context!)
                                          .textTheme
                                          .labelLarge!
                                          .copyWith(fontSize: 16),
                                    ),
                                  )
                                ],
                              ),
                              SizedBox(
                                height: 20,
                              ),
                              Text(
                                "Choose Connection",
                                style: Theme.of(Get.context!)
                                    .textTheme
                                    .displayLarge,
                              ),
                              SizedBox(
                                height: 20,
                              ),
                              Carousel(elnController, settingsService),
                              SizedBox(
                                height: 20,
                              ),
                              SizedBox(
                                height: 45,
                                width: MediaQuery.of(context).size.width * 0.7,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                      backgroundColor: UiConstants.primaryColor,
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12))),
                                  onPressed: () {
                                    elnController.callAPILogin();
                                  },
                                  child: Text(
                                    "Choose".toUpperCase(),
                                    style: Theme.of(Get.context!)
                                        .textTheme
                                        .labelLarge!
                                        .copyWith(fontSize: 16),
                                  ),
                                ),
                              ),
                              SizedBox(
                                height: 20,
                              ),
                            ],
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                                Text('Fetching ELN data..',
                                    textAlign: TextAlign.center,
                                    style: Theme.of(Get.context!)
                                        .textTheme
                                        .displayLarge),
                                SizedBox(
                                  height: 10,
                                ),
                                //Text('${controller.untranscribedNotesCount}', textAlign: TextAlign.center,
                                //style: Theme.of(Get.context!).textTheme.displayLarge),
                                Container(
                                  height: 250,
                                  width: 250,
                                  child: Lottie.asset(
                                      'assets/lottie/loading.json'),
                                ),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    primary:
                                        Theme.of(context).colorScheme.primary,
                                  ),
                                  onPressed: () {
                                    elnController.logOut();
                                  },
                                  child: Text(
                                    "Return to login".toUpperCase(),
                                    style: Theme.of(context).textTheme.button,
                                  ),
                                )
                              ]),
                  ),
                ),
              )),
    );
  }
}
