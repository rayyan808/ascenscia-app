import 'package:ascenscia/app/utilities/hex_color.dart';
import 'package:ascenscia/app/widgets/cached_network_image.dart';
import 'package:flutter/material.dart';

class ElnLoginImage extends StatelessWidget {
  final String imageUrl;
  final bool? cachedNetworkImage;

  const ElnLoginImage(
      {super.key, required this.imageUrl, this.cachedNetworkImage});

  @override
  Widget build(BuildContext context) {
    return cachedNetworkImage == true
        ? Container(
            decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(width: 1.0, color: HexColor("#E1E1E1")),
                borderRadius: BorderRadius.circular(10)),
            height: 150,
            width: 150,
            child: Container(
              padding: EdgeInsets.all(5),
              child: CachedNetworkImage(
                url: imageUrl,
                fit: BoxFit.fill,
                height: double.infinity,
                width: double.infinity,
                timeout: Duration(seconds: 5),
                errorWidget: ErrorWidget("Error loading pic"),
              ),
            ),
          )
        : Container(
            height: 150,
            width: 150,
            child: Container(
                padding: EdgeInsets.all(5),
                child: Image.asset(
                  imageUrl,
                  fit: BoxFit.contain,
                  height: double.infinity,
                  width: double.infinity,
                )));
  }
}
