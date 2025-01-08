import 'package:ascenscia/app/modules/experiment/controllers/timer_controller.dart';
import 'package:ascenscia/app/modules/experiment/views/components/highlighted_text.dart';
import 'package:flutter/material.dart';

class EnrichedTextWidget extends StatelessWidget {
  final TimerController timerController;
  final String text;
  final int protocolStepIndex;

  EnrichedTextWidget(
      {required this.timerController,
      required this.text,
      required this.protocolStepIndex});

  final RegExp timeUnitRegex = RegExp(
      r'\b-?\d+(\.\d+)?(?:-\d+(\.\d+)?)?\s?(?:second|s|seconds|sec|secs|minute|minutes|min|mins|hour|hours|hr|hrs|h|day|days|d|week|weeks|wk|wks|month|months|mo|mos|year|years|yr|yrs|min)\b');

  @override
  Widget build(BuildContext context) {
    final textSpans = <InlineSpan>[];

    text.splitMapJoin(
      timeUnitRegex,
      onMatch: (match) {
        final matchedText = match.group(0)!;

        textSpans.add(
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            style: Theme.of(context)
                .textTheme
                .displayLarge!
                .copyWith(fontSize: 16),
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: 50),
              child: HighlightedTextWidget(
                timerController: timerController,
                text: matchedText,
                protocolStep: protocolStepIndex,
              ),
            ),
          ),
        );
        return matchedText;
      },
      onNonMatch: (nonMatch) {
        textSpans.add(
          TextSpan(
              text: nonMatch,
              style: Theme.of(context)
                  .textTheme
                  .displayLarge!
                  .copyWith(fontSize: 14, height: 1.6)),
        );
        return nonMatch;
      },
    );

    return RichText(
      text: TextSpan(
        children: textSpans,
        style: Theme.of(context)
            .textTheme
            .displayLarge!
            .copyWith(fontSize: 16, height: 1.6),
      ),
    );
  }
}


