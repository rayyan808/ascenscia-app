import 'package:flutter/material.dart';

class ProgressBar extends StatelessWidget {
  const ProgressBar(
      {super.key,
      required this.value,
      required this.maxValue,
      required this.backgroundColor,
      required this.valueColor,
      this.duration = 600,
      this.height = 8.0});

  final int duration;
  final Color backgroundColor;
  final Color valueColor;
  final double value;
  final int maxValue;
  final double height;

  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (_, constraints) {
      final constraintedWidth = constraints.maxWidth;

      return Stack(
        alignment: Alignment.centerLeft,
        children: [
          AnimatedContainer(
            duration: Duration(milliseconds: 600),
            width: constraintedWidth,
            height: height,
            decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(10.0)),
          ),
          AnimatedContainer(
            duration: Duration(milliseconds: 600),
            width: value * constraintedWidth,
            height: height,
            decoration: BoxDecoration(
                color: valueColor, borderRadius: BorderRadius.circular(10.0)),
          )
        ],
      );
    });
  }
}
