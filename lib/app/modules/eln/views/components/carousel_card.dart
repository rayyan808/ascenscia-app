import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/app/widgets/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CarouselCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: Center(
                  child: CachedNetworkImage(
                    url:
                    "https://is5-ssl.mzstatic.com/image/thumb/Purple125/v4/8e/21/68/8e2168d6-f139-4ab3-ba9d-76bb16a81a85/source/512x512bb.jpg",//@TODO: Add URL for asset
                    fit: BoxFit.contain,
                    height: double.infinity,
                    width: double.infinity, timeout: Duration(seconds: 5), errorWidget: ErrorWidget("Error loading pic"),
                  ),
                ),
              ),
              Text(
                "eLabJournal",
                style: Theme.of(Get.context!).textTheme.headline2,
              ),
              SizedBox(
                height: 10,
              ),
              Text(
                "by BioItech",
                style: TextStyle(
                    color: UiConstants.informationTextColor, fontSize: 14),
              ),
              SizedBox(
                height: 30,
              )
            ],
          ),
        ),
      ),
    );
  }
}
