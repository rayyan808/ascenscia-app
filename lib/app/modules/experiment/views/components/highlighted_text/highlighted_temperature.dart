import 'package:ascenscia/app/modules/experiment/views/components/highlighted_text/highlighted_text.dart';
import 'package:flutter/material.dart';

class HighlightedTemperature extends HighlightedText {
  HighlightedTemperature({
    required String label,
    required isSingleView,
  }) : super(
          label: label,
          icon: Icons.thermostat,
          color: Color(0xFF4CAF50),
          isSingleView: isSingleView,
        );
}