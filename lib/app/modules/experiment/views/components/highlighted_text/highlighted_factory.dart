import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/modules/experiment/views/components/highlighted_text/highlighted_liquid.dart';
import 'package:ascenscia/app/modules/experiment/views/components/highlighted_text/highlighted_mass.dart';
import 'package:ascenscia/app/modules/experiment/views/components/highlighted_text/highlighted_temperature.dart';
import 'package:ascenscia/app/modules/experiment/views/components/highlighted_text/highlighted_text.dart';
import 'package:ascenscia/app/modules/experiment/views/components/highlighted_text/highlighted_timer.dart';
import 'package:flutter/material.dart';

class HighLightFactory {
  static HighlightedText? create({
    required String label,
    void Function()? onTap,
    void Function()? onLongPress,
    required BuildContext context,
    Color? color,
    IconData? icon,
  }) {
    final category = determineCategory(label);
    switch (category) {
      case HighlightCategory.timer:
        return HighlightedTimer(
          label: label,
          onLongPress: onLongPress,
          context: context,
        );
      case HighlightCategory.temperature:
        return HighlightedTemperature(
          label: label,
        );
      case HighlightCategory.liquidAmount:
        return HighlightedLiquid(
          label: label,
        );
      case HighlightCategory.mass:
        return HighlightedMass(
          label: label,
        );
      case HighlightCategory.other:
        return HighlightedText(
          label: label,
          icon: Icons.abc,
        );
    }
  }

  static HighlightCategory determineCategory(String text) {
    final RegExp timeUnitRegExp = RegExp(
        r'\b-?\d+(\.\d+)?(?:-\d+(\.\d+)?)?\s?(?:second|s|seconds|sec|secs|minute|minutes|min|mins|hour|hours|hr|hrs|h)\b');

    final RegExp temperatureRegExp = RegExp(
        r'\b-?\d+(\.\d+)?(?:-\d+(\.\d+)?)?\s?(?:(°C|celsius|centigrade)|(°F|fahrenheit))\b');

    final RegExp liquidRegExp = RegExp(
        r'\b-?\d+(\.\d+)?(?:-\d+(\.\d+)?)?\s?(?:l|liter|ml|milliliter|μL|μl|microliter|gal|gallon|fl oz|fluid ounce)\b');

    final RegExp massRegExp = RegExp(
        r'\b-?\d+(\.\d+)?(?:-\d+(\.\d+)?)?\s?(?:(kg|kilogram|g|gram|mg|milligram|μg|microgram|t|tonne|metric ton))\b');

    if (text.contains(timeUnitRegExp)) {
      return HighlightCategory.timer;
    } else if (text.contains(temperatureRegExp)) {
      return HighlightCategory.temperature;
    } else if (text.contains(liquidRegExp)) {
      return HighlightCategory.liquidAmount;
    } else if (text.contains(massRegExp)) {
      return HighlightCategory.mass;
    }
    return HighlightCategory.other;
  }
}
