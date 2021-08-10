import 'package:elementa/app/modules/eln/views/components/carousel_card.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:elementa/app/utilities/hex_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_swiper_null_safety/flutter_swiper_null_safety.dart';
class Carousel extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _CarouselWithIndicatorState();
  }
}

class _CarouselWithIndicatorState extends State<Carousel> {
  int _current = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [1, 2, 3, 4].map((url) {
            int index = [1, 2, 3, 4].indexOf(url);
            return Container(
              // padding: EdgeInsets.all(10),
              width: 10.0,
              height: 10.0,
              margin: EdgeInsets.symmetric(vertical: 10.0, horizontal: 4.0),
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _current == index
                      ? UiConstants.primaryColor
                      : HexColor("#78849E")),
            );
          }).toList(),
        ),
        Expanded(
            child: Container(
          // padding: EdgeInsets.fromLTRB(40, 0, 40, 0),
          width: double.infinity,
          child: Swiper(
              duration: 150,
              itemBuilder: (BuildContext context, int index) {
                return CarouselCard();
              },
              onIndexChanged: (index) {
                setState(() {
                  _current = index;
                });
              },
              itemCount: 4,
              viewportFraction: 0.8,
              scale: 0.9,
              itemHeight: double.infinity,
              itemWidth: double.infinity,
              // indicatorLayout: PageIndicatorLayout.COLOR,
              layout: SwiperLayout.TINDER),
        )),
      ],
    );
  }
}
