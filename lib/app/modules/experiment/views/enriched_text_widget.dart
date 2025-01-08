import 'package:ascenscia/app/modules/experiment/controllers/timer_controller.dart';
import 'package:flutter/material.dart';

class EnrichedTextWidget extends StatelessWidget {
  final TimerController timerController;
  final String text;

  EnrichedTextWidget({required this.timerController, required this.text});

  final RegExp timeUnitRegex = RegExp(
      r'\b-?\d+(\.\d+)?(?:-\d+(\.\d+)?)?\s?(?:second|s|seconds|sec|secs|minute|minutes|min|mins|hour|hours|hr|hrs|day|days|d|week|weeks|wk|wks|month|months|mo|mos|year|years|yr|yrs|min)\b');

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
              child: HighlightedWidget(
                text: matchedText,
                timerController: timerController,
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

class HighlightedWidget extends StatelessWidget {
  final TimerController timerController;
  final String text;
  const HighlightedWidget(
      {super.key, required this.text, required this.timerController});

  @override
  Widget build(BuildContext context) {
    final IconData iconData = _getRelevantIcon(text);

    return GestureDetector(
      onLongPress: () {
        final timelist = parseTimeStringToList(text);

        if (timelist != null && timelist.isNotEmpty) {
          timerController.setTimer(timelist[0], timelist[1], timelist[2]);
        }
      },
      child: Container(
        margin: EdgeInsets.fromLTRB(0, 0, 0, 0),
        padding: EdgeInsets.fromLTRB(4, 4, 4, 4),
        decoration: BoxDecoration(
          border: Border.all(
              color: Theme.of(context).colorScheme.primary, width: 1.0),
          borderRadius: BorderRadius.circular(4.0),
          color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(iconData,
                size: 16.0, color: Theme.of(context).colorScheme.primary),
            SizedBox(width: 4.0),
            Text(
              text,
              style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                  height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}

List<int>? parseTimeStringToList(String timeString) {
  try {
    final matches = RegExp(
            r'(\d+)\s*(s|sec|secs|seconds|m|min|mins|minutes|h|hr|hour|hours)')
        .allMatches(timeString);

    List<int> timeUnits = [0, 0, 0]; // [hours, minutes, seconds]

    for (var match in matches) {
      final value = int.parse(match.group(1)!);
      final unit = match.group(2)!.toLowerCase();

      switch (unit) {
        case 's':
        case 'sec':
        case 'secs':
        case 'seconds':
          timeUnits[2] = value;
          break;
        case 'm':
        case 'min':
        case 'mins':
        case 'minutes':
          timeUnits[1] = value;
          break;
        case 'h':
        case 'hr':
        case 'hour':
        case 'hours':
          timeUnits[0] = value;
          break;
      }
    }

    return timeUnits;
  } catch (e) {
    return null;
  }
}

IconData _getRelevantIcon(String text) {
  if (text.contains('min') || text.contains('sec') || text.contains('hour')) {
    return Icons.timer; // Time
  }
  return Icons.info; // Default fallback
}
