import 'package:ascenscia/app/app_constants.dart';
import 'package:ascenscia/app/modules/eln/controllers/eln_controller.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:dots_indicator/dots_indicator.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class Carousel extends StatefulWidget {
  final ElnController elnController;
  final SettingsService settingsService;

  const Carousel(this.elnController, this.settingsService);

  @override
  State<StatefulWidget> createState() {
    return _CarouselWithIndicatorState();
  }
}

class _CarouselWithIndicatorState extends State<Carousel>
    with RestorationMixin {
  late ElnController elnController;
  late SettingsService settingsService;
  RestorableInt activeIndex = RestorableInt(0);

  @override
  void initState() {
    elnController = widget.elnController;
    settingsService = widget.settingsService;
    super.initState();
  }

  @override
  String? get restorationId => 'eln_view';

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    registerForRestoration(activeIndex, 'activeIndex');
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
          // padding: EdgeInsets.fromLTRB(40, 0, 40, 0),
          children: [
            DotsIndicator(
              dotsCount: AppConstants.elnTitles.length,
              position: activeIndex.value,
            ),
            SizedBox(
              height: 20,
            ),
            Expanded(
                child: settingsService.getAPI() == "empty"
                    ? CarouselSlider.builder(
                        options: CarouselOptions(
                            height: 400,
                            enlargeCenterPage: true,
                            enlargeStrategy: CenterPageEnlargeStrategy.height,
                            enableInfiniteScroll: false,
                            onPageChanged: (index, reason) => {
                                  (setState(() => {
                                        activeIndex.value = index,
                                        elnController.setSelectedAPI(UiConstants
                                            .elnTiles.entries
                                            .firstWhere((element) =>
                                                element.value == index)
                                            .key)
                                      })),
                                }),
                        itemCount: AppConstants.elnTitles.length,
                        itemBuilder:
                            (BuildContext context, int index, int realIndex) {
                          final connectionTitle = AppConstants.elnTitles[index];
                          final connectionDescription =
                              AppConstants.elnDescriptions[index];
                          final connectionImage = AppConstants.elnImages[index];
                          return buildImage(connectionTitle,
                              connectionDescription, connectionImage, index, context);
                        },
                      )
                    : CarouselSlider.builder(
                        options: CarouselOptions(
                          height: 400,
                          enlargeCenterPage: true,
                          enlargeStrategy: CenterPageEnlargeStrategy.height,
                          enableInfiniteScroll: false,
                        ),
                        itemCount: 1,
                        itemBuilder:
                            (BuildContext context, int index, int realIndex) {
                          final connectionTitle = AppConstants.elnTitles[
                              UiConstants.elnTiles[settingsService.getAPI()]!];
                          final connectionDescription = AppConstants
                                  .elnDescriptions[
                              UiConstants.elnTiles[settingsService.getAPI()]!];
                          final connectionImage = AppConstants.elnImages[
                              UiConstants.elnTiles[settingsService.getAPI()]!];
                          return buildImage(connectionTitle,
                              connectionDescription, connectionImage, index, context);
                        },
                      )),
          ]),
    );
  }
}

Widget buildImage(String connectionTitle, String connectionDescription,
        String connectionImage, int index, BuildContext context) =>
    Container(
        width: 300,
        child: Card(
          color: Theme.of(context).colorScheme.surface,
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Container(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: Center(
                      child: Image.asset(
                        connectionImage,
                        fit: BoxFit.contain,
                        height: double.infinity,
                        width: double.infinity,
                      ),
                    ),
                  ),
                  Text(connectionTitle,
                      style: Theme.of(context).textTheme.displayLarge),
                  SizedBox(
                    height: 10,
                  ),
                  Text(
                    connectionDescription,
                    style: TextStyle(
                        color: Theme.of(context).indicatorColor,
                        fontSize: 14),
                  ),
                  SizedBox(
                    height: 30,
                  ),
                ],
              ),
            ),
          ),
        ));
