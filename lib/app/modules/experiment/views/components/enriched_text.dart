import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/modules/experiment/controllers/timer_controller.dart';
import 'package:ascenscia/app/modules/experiment/views/components/highlighted_text/highlighted_factory.dart';
import 'package:ascenscia/app/services/protocol_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/main.dart';
import 'package:flutter/material.dart';

class EnrichedText extends StatelessWidget {
  final TimerController timerController;
  final String text;
  final int? protocolStepIndex;
  final bool isSingleView;
  final bool isLockedScreen;

  EnrichedText({
    required this.timerController,
    required this.text,
    this.protocolStepIndex,
    this.isSingleView = false,
    this.isLockedScreen = false,
  });

  final RegExp timeUnitRegExp = RegExp(
      r'\b-?\d+([.,]\d+)?(?:-\d+([.,]\d+)?)?\s?(?:second|s|seconds|sec|secs|minute|minutes|min|mins|hour|hours|hr|hrs|h)\b');

  final RegExp temperatureRegExp = RegExp(
      r'\b-?\d+([.,]\d+)?(?:-\d+([.,]\d+)?)?\s?(?:(°C|celsius|centigrade)|(°F|fahrenheit))\b');

  final RegExp liquidRegExp = RegExp(
      r'\b-?\d+([.,]\d+)?(?:-\d+([.,]\d+)?)?\s?(?:l|liter|liters|ml|milliliter|milliliters|μl|μL|µL|µl|microliter|microliters|gal|gallon|gallons|fl oz|fluid ounce|fluid ounces)\b');

  final RegExp massRegExp = RegExp(
      r'\b-?\d+([.,]\d+)?(?:-\d+([.,]\d+)?)?\s?(?:kg|kilogram|kilograms|g|gram|grams|mg|milligram|milligrams|μg|µg|microgram|micrograms|t|tonne|tonnes|metric ton|metric tons)\b');

  final RegExp changeableRegExp= RegExp(r'<in>(.*?)<\/in>');

  @override
  Widget build(BuildContext context) {
    final textSpans = <InlineSpan>[];

    text.splitMapJoin(
      RegExp(
          '(${changeableRegExp.pattern})|(${timeUnitRegExp.pattern})|(${liquidRegExp.pattern})|(${temperatureRegExp.pattern})|(${massRegExp.pattern})'),
      onMatch: (match) {
        final matchedText = match.group(0)!;
        textSpans.add(
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            style: isSingleView
                ? Theme.of(context)
                    .textTheme
                    .displayLarge!
                    .copyWith(fontSize: 20)
                : Theme.of(context)
                    .textTheme
                    .displayLarge!
                    .copyWith(fontSize: 14),
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: 50),
              child: HighLightFactory.create(
                  label: matchedText,
                  context: context,
                  isSingleView: isSingleView,
                  onTap: () => {
                    // OPEN MODAL TO CHANGE THE TEXT HERE
                    _showEditModal(context, matchedText, protocolStepIndex!)
                  },
                  onLongPress: () {
                    List<int>? timerList = parseTimeStringToList(matchedText);

                    if (timerList != null && timerList.isNotEmpty) {
                      timerController.setTimer(timerList[0], timerList[1],
                          timerList[2], 'Timer for step $protocolStepIndex');
                    }
                  }),
            ),
          ),
        );
        return matchedText;
      },
      onNonMatch: (nonMatch) {
        textSpans.add(
          TextSpan(
            text: nonMatch,
            style: isSingleView
                ? Theme.of(context).textTheme.displayLarge!.copyWith(
                    fontSize: 20,
                    //height: 1.0,
                    color: isLockedScreen ? Colors.grey : null)
                : Theme.of(context)
                    .textTheme
                    .displayLarge!
                    .copyWith(fontSize: 14, height: 1.6),
          ),
        );
        return nonMatch;
      },
    );

    return RichText(
      text: TextSpan(
        children: textSpans,
        style: isSingleView
            ? Theme.of(context).textTheme.displayLarge!.copyWith(fontSize: 20)
            : Theme.of(context).textTheme.displayLarge!.copyWith(fontSize: 14),
      ),
    );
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
}

void _showEditModal(BuildContext context, String currentText, int protocolStep) {
    TextEditingController controller = TextEditingController();
    ProtocolAPIService protocolService = getIt<ProtocolAPIService>();
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: UiConstants.secondaryColor,
          title: Text(
                                      "Edit value",
                                      style: Theme.of(context)
                                          .textTheme
                                          .displayLarge!
                                          .copyWith(
                                              color: Colors.white,
                                              fontSize: 20),
                                    ),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(
              labelText: "New Value",
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
              child:Text(
                                            "Cancel",
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelLarge,
                                          ),
            ),
            ElevatedButton(
              onPressed: () {
                String newValue = controller.text;
                if (newValue.isNotEmpty) {
                  protocolService.changeValueFromInput(newValue, protocolStep);
                  Navigator.of(context).pop(); // Close the dialog
                }
              },
              child: Text("Save"),
            ),
          ],
        );
      },
    );
  }
