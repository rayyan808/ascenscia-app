import 'package:flutter/services.dart';

enum TIMELINE_EVENT_TYPE { INTENT, UPLOAD, MEDIA_RECORD, EXPERIMENT_ACTION }

extension TimelineTypeExtension on TIMELINE_EVENT_TYPE {
  String get name {
    switch (this) {
      case TIMELINE_EVENT_TYPE.INTENT:
        return 'Intent';
      case TIMELINE_EVENT_TYPE.MEDIA_RECORD:
        return 'Media Recording';
      case TIMELINE_EVENT_TYPE.UPLOAD:
        return 'Upload';
      case TIMELINE_EVENT_TYPE.EXPERIMENT_ACTION:
        return 'Action';
    }
  }
}

class AppConstants {
  static const exoPlayerChannel = const MethodChannel('elementa.api/exoplayer');

  static List<String> sentences = [
    "yes",
    "under your command",
    "how can i help you",
    "Whats up",
    "Sir yes sir"
  ];

  static List<String> didntUnderstnadsentences = [
    "I did not get that",
    "I am not sure what you mean",
    "come again",
    "try again",
    "are you sure you said the right command",
  ];

  static List<String> elnImages = [
    "assets/images/connection_logos/elabnext.jpg",
    "assets/images/connection_logos/rspace.png",
    // "assets/images/connection_logos/drive.png",
    "assets/images/connection_logos/labfolder.png",
    "assets/images/connection_logos/laboperator.png",
  ];

  static List<String> elnTitles = [
    "eLabJournal",
    "RSpace",
    // "Drive",
    "LabFolder",
    "LabOperator",
  ];

  static List<String> elnDescriptions = [
    "by Bio-ITech",
    "by Research Space",
    // "by Google",
    "by LabForward",
    "by LabForward",
  ];

  static String expirementStorage = "expirementStorage";
}
