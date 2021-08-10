import 'package:elementa/app/ui_constants.dart';
import 'package:elementa/app/widgets/cached_network_image.dart';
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
                        "https://www.selectscience.net/images/products/9900_eLabJournal_productimage2021.jpg",//@TODO: Add URL for asset
                    fit: BoxFit.cover,
                    height: double.infinity,
                    width: double.infinity, timeout: Duration(seconds: 5), errorWidget: ErrorWidget("Error loading pic"),
                  ),
                ),
              ),
              Text(
                "Elabjournal",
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
