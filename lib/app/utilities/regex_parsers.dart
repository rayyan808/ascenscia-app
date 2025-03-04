import 'package:ascenscia/app/ui_constants.dart';

class RegexParsers{  

  static String replaceWrittenNumbers(String text) {
    String pattern = r'\b(' + numberMap.keys.join('|') + r')\b';
    RegExp regex = RegExp(pattern, caseSensitive: false);

    return text.replaceAllMapped(regex, (match) {
      String word = match.group(0)!.toLowerCase();
      return numberMap[word] ?? word;
    });
  }


  List<String> extractTimerStrings(String text) {
        final matches = TextChecks().timeUnitRegExp.allMatches(text);
        return matches.map((match) => match.group(0)!).toList();
  }
  
  
  List<int>? parseTimeStringToList(String timeString) {
  try {
    final matches = RegExp(
            r'(\d+[.,]?\d*)\s*(s|sec|secs|seconds|m|min|mins|minutes|h|hr|hour|hours)')
        .allMatches(timeString);

    List<int> timeUnits = [0, 0, 0]; // [hours, minutes, seconds]

    for (var match in matches) {
      String rawValue = match.group(1)!;
      rawValue = rawValue.replaceAll(',', '.'); // Convert comma to dot for safety
      final value = double.parse(rawValue).toInt(); // Convert safely to integer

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
    print("Error parsing time string: $e");
    return null;
  }
}

}