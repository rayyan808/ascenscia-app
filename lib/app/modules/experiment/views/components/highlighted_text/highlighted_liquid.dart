import 'package:ascenscia/app/modules/experiment/views/components/highlighted_text/highlighted_text.dart';
import 'package:flutter/material.dart';

class HighlightedLiquid extends HighlightedText {
  HighlightedLiquid({
    required String label,
    required bool isSingleView,
  }) : super(
          label: label,
          icon: Icons.water_drop,
          color: Color(0xFF4A90E2),
          isSingleView: isSingleView,
        );
}
