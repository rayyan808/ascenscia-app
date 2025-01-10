import 'package:ascenscia/app/ui_constants.dart';

class RegexParsers{  


  List<String> extractTimerStrings(String text) {
        final matches = TextChecks().timeUnitRegExp.allMatches(text);
        return matches.map((match) => match.group(0)!).toList();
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