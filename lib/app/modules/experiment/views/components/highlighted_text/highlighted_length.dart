import 'package:ascenscia/app/modules/experiment/views/components/highlighted_text/highlighted_text.dart';
import 'package:flutter/material.dart';

class HighlightedLength extends HighlightedText {
  HighlightedLength({
    required String label,
    required bool isSingleView,
  }) : super(
          label: label,
          icon: Icons.straighten,
          color: Color(0xFF9C27B0),
          isSingleView: isSingleView,
        );
}
