import 'package:carousel_slider/carousel_slider.dart';
import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/modules/eln/controllers/eln_controller.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:elementa/app/widgets/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:elementa/app/app_constants.dart';
import 'package:get/get.dart';


class Carousel extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _CarouselWithIndicatorState();
  }
}

class _CarouselWithIndicatorState extends State<Carousel> {
  ElnController controller = Get.find<ElnController>();
  int activeIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        // padding: EdgeInsets.fromLTRB(40, 0, 40, 0),
          width: double.infinity,
          child: !controller.prevApi()? CarouselSlider.builder(
            options: CarouselOptions(
                height: 400,
                enlargeCenterPage: true,
                enlargeStrategy: CenterPageEnlargeStrategy.height,
                enableInfiniteScroll: false,
                onPageChanged: (index, reason) =>
                {(
                    setState(() => {
                    activeIndex = index,
                    controller.setIndex(index)} )
                ),
                }),
            itemCount: AppConstants.elnTitles.length,
            itemBuilder: (BuildContext context, int index, int realIndex) {
              final connectionTitle = AppConstants.elnTitles[index];
              final connectionDescription = AppConstants.elnDescriptions[index];
              final connectionImage = AppConstants.elnImages[index];
              return buildImage(connectionTitle, connectionDescription, connectionImage, index);
            },
          ) : CarouselSlider.builder(
            options: CarouselOptions(
                height: 400,
                enlargeCenterPage: true,
                enlargeStrategy: CenterPageEnlargeStrategy.height,
                enableInfiniteScroll: false,
                onPageChanged: (index, reason) =>
                {(
                    setState(() => {
                      activeIndex = index,
                      controller.setIndex(index)} )
                ),
                }),
            itemCount: 1,
            itemBuilder: (BuildContext context, int index, int realIndex) {
              final connectionTitle = AppConstants.elnTitles[controller.getIndexPrevAPI()];
              final connectionDescription = AppConstants.elnDescriptions[controller.getIndexPrevAPI()];
              final connectionImage = AppConstants.elnImages[controller.getIndexPrevAPI()];
              return buildImage(connectionTitle, connectionDescription, connectionImage, index);
            },
          )
      ),
    );
  }
}

Widget buildImage(String connectionTitle, String connectionDescription, String connectionImage, int index) => Container(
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
                connectionImage,
                fit: BoxFit.contain,
                height: double.infinity,
                width: double.infinity, timeout: Duration(seconds: 5), errorWidget: ErrorWidget("Error loading pic"),
              ),
            ),
          ),
          Text(
              connectionTitle,
              style: Theme.of(Get.context!).textTheme.headline1
          ),
          SizedBox(
            height: 10,
          ),
          Text(
            connectionDescription,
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
