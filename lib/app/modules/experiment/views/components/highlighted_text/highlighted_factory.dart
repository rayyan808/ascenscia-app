import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/modules/experiment/views/components/highlighted_text/highlighted_changable.dart';
import 'package:ascenscia/app/modules/experiment/views/components/highlighted_text/highlighted_liquid.dart';
import 'package:ascenscia/app/modules/experiment/views/components/highlighted_text/highlighted_mass.dart';
import 'package:ascenscia/app/modules/experiment/views/components/highlighted_text/highlighted_length.dart';
import 'package:ascenscia/app/modules/experiment/views/components/highlighted_text/highlighted_temperature.dart';
import 'package:ascenscia/app/modules/experiment/views/components/highlighted_text/highlighted_text.dart';
import 'package:ascenscia/app/modules/experiment/views/components/highlighted_text/highlighted_timer.dart';
import 'package:flutter/material.dart';

class HighLightFactory {
  static HighlightedText? create({
    required String label,
    void Function()? onTap,
    void Function()? onLongPress,
    bool isSingleView = false,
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
          isSingleView: isSingleView,
        );
      case HighlightCategory.temperature:
        return HighlightedTemperature(
          label: label,
          isSingleView: isSingleView,
        );
      case HighlightCategory.liquidAmount:
        return HighlightedLiquid(
          label: label,
          isSingleView: isSingleView,
        );
      case HighlightCategory.mass:
        return HighlightedMass(label: label, isSingleView: isSingleView);
      case HighlightCategory.length:
        return HighlightedLength(label: label, isSingleView: isSingleView);
      case HighlightCategory.changable:
        return HighlightedChangeable(
            label: label, isSingleView: isSingleView, onTap: onTap);
      case HighlightCategory.other:
        return HighlightedText(label: label, isSingleView: isSingleView);
    }
  }

  static HighlightCategory determineCategory(String text) {
    final RegExp timeUnitRegExp = RegExp(
        r'\b-?\d+([.,]\d+)?(?:-\d+([.,]\d+)?)?\s?(?:second|s|seconds|sec|secs|minute|minutes|min|mins|hour|hours|hr|hrs|h)\b');

    final RegExp temperatureRegExp = RegExp(
        r'\b-?\d+([.,]\d+)?(?:-\d+([.,]\d+)?)?\s?(?:(°C|celsius|centigrade|C)|(°F|fahrenheit))\b');

    final RegExp liquidRegExp = RegExp(
        r'\b-?\d+([.,]\d+)?(?:-\d+([.,]\d+)?)?\s?(?:l|liter|liters|ml|mL|milliliter|milliliters|μl|μL|µL|µl|microliter|microliters|gal|gallon|gallons|fl oz|fluid ounce|fluid ounces)\b');

    final RegExp massRegExp = RegExp(
        r'\b-?\d+([.,]\d+)?(?:-\d+([.,]\d+)?)?\s?(?:kg|kilogram|kilograms|g|gram|grams|mg|milligram|milligrams|μg|µg|microgram|micrograms|t|tonne|tonnes|metric ton|metric tons)\b');

    final RegExp lengthRegExp = RegExp(
        r'\b-?\d+([.,]\d+)?(?:-\d+([.,]\d+)?)?\s?(?:km|kilometer|kilometers|meter|meters|cm|centimeter|centimeters|mm|millimeter|millimeters|μm|µm|micron|microns|micrometer|micrometers|nm|nanometer|nanometers|inch|inches|ft|foot)\b');

    final RegExp changeableRegExp = RegExp(r'<in>(.*?)<\/in>');

    if (text.contains(changeableRegExp)) {
      return HighlightCategory.changable;
    } else if (text.contains(timeUnitRegExp)) {
      return HighlightCategory.timer;
    } else if (text.contains(temperatureRegExp)) {
      return HighlightCategory.temperature;
    } else if (text.contains(liquidRegExp)) {
      return HighlightCategory.liquidAmount;
    } else if (text.contains(massRegExp)) {
      return HighlightCategory.mass;
    } else if (text.contains(lengthRegExp)) {
      return HighlightCategory.length;
    }
    return HighlightCategory.other;
  }
}
