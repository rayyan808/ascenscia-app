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

      // Normalize the value to be between 0 and 1.
      final normalizedValue = (maxValue != 0) ? (value / maxValue).clamp(0.0, 1.0) : 0.0;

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
            width: normalizedValue * constraintedWidth,
            height: height,
            decoration: BoxDecoration(
                color: valueColor, borderRadius: BorderRadius.circular(10.0)),
          )
        ],
      );
    });
  }
}
