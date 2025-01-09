import 'package:ascenscia/app/modules/experiment/views/components/highlighted_text/highlighted_text.dart';
import 'package:flutter/material.dart';

class HighlightedTimer extends HighlightedText {
  HighlightedTimer({
    required String label,
    Function()? onLongPress,
    required BuildContext context,
    required bool isSingleView,
  }) : super(
          label: label,
          icon: Icons.timer,
          color: Theme.of(context).colorScheme.primary,
          onLongPress: onLongPress,
          isSingleView: isSingleView,
        );
}
