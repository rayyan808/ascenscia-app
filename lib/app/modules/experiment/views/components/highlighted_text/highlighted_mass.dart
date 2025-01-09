import 'package:ascenscia/app/modules/experiment/views/components/highlighted_text/highlighted_text.dart';
import 'package:flutter/material.dart';

class HighlightedMass extends HighlightedText {
  HighlightedMass({
    required String label,
  }) : super(
          label: label,
          icon: Icons.scale,
          color: Color(0xFFFFA726),
        );
}
