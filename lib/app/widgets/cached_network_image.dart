import 'package:flutter/material.dart';

class CachedNetworkImage extends StatelessWidget {
  final String url;
  final BoxFit fit;
  final double height;
  final double width;
  final Widget errorWidget;
  final Duration timeout;
  const CachedNetworkImage(
      {required this.url,
      required this.fit,
      required this.height,
      required this.width,
      required this.errorWidget,
      required this.timeout});

  @override
  Widget build(BuildContext context) {
    return FadeInImage(
      image: NetworkImage(url),
      fit: fit,
      height: height,
      width: width,
      placeholderErrorBuilder: (_, __, ___) {
        return CircularProgressIndicator();
      },
      placeholder: AssetImage(''),
    );
  }
}
