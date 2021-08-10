import 'package:elementa/app/modules/eln/views/components/carousel.dart';
import 'package:elementa/app/routes/app_pages.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:elementa/app/modules/eln/controllers/eln_controller.dart';

class ElnView extends GetView<ElnController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: EdgeInsets.all(20),
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(gradient: UiConstants.mainBackgroundGradient),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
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
              Expanded(child: Carousel()),
              SizedBox(
                height: 20,
              ),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Get.toNamed(Routes.LOGIN);
                  },
                  child: Text(
                    "Choose".toUpperCase(),
                    style: Theme.of(Get.context!).textTheme.button,
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
