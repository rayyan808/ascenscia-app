import 'package:ascenscia/app/modules/experiment/views/components/highlighted_text/highlighted_text.dart';
import 'package:flutter/material.dart';

class HighlightedChangeable extends HighlightedText {
  HighlightedChangeable ({
    required String label,
    required bool isSingleView,
    Function()? onTap,
  }) : super(
          label: label.replaceAll("<in>", "").replaceAll("</in>", ""),
          icon: Icons.edit,
          color: Color(0xFF4CAF50),
          isSingleView: isSingleView,
          onTap: onTap
        );
}
