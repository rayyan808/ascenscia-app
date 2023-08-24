class SettingsModel {
  bool tutorialVirgin = true;
  bool isDataPrivate = false;
  bool agreementSigned = false;
  bool showLockscreenOverlay = false;
  String accessToken = "empty";
  String ascensciaUrl = "empty";
  String ascensciaToken = "empty";
  String rootURL = "empty";
  String ascensciaUsername = "empty";
  String organization = "empty";
  String translationLanguage = "FR";
  String wakeword = 'keyword.table';
  bool admin = false;
  String currentAPI = "empty";
  String language = "en-US";
  String researchField = "empty";
  String ttsLanguage = "en-US";
  SettingsModel(
      {required this.tutorialVirgin,
      required this.isDataPrivate,
      required this.ascensciaUsername,
      required this.ascensciaToken,
      required this.ascensciaUrl,
      required this.accessToken,
      required this.rootURL,
      required this.currentAPI,
      required this.wakeword,
      required this.language,
      required this.ttsLanguage,
      required this.translationLanguage,
      required this.agreementSigned,
      required this.showLockscreenOverlay,
      required this.organization});

  SettingsModel.fromJson(Map<String, dynamic> json) {
    this.tutorialVirgin = json['tutorialVirgin'];
    this.ascensciaUsername = json['ascensciaUsername'];
    this.accessToken = json['accessToken'];
    this.organization = json['organization'];
    this.ascensciaUrl = json['ascensciaUrl'];
    this.rootURL = json['rootURL'];
    this.currentAPI = json['API'];
    this.wakeword = json['wakeword'];
    this.ascensciaToken = json['ascensciaToken'];
    this.language = json['language'];
    this.translationLanguage = json['translationLanguage'];
    this.ttsLanguage = json['ttsLanguage'];
    this.agreementSigned = json['agreementSigned'];
    this.showLockscreenOverlay = json['showLockscreenOverlay'];
    return;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['ascensciaUsername'] = this.ascensciaUsername;
    data['tutorialVirgin'] = this.tutorialVirgin;
    data['accessToken'] = this.accessToken;
    data['organization'] = this.organization;
    data['ascensciaUrl'] = this.ascensciaUrl;
    data['rootURL'] = this.rootURL;
    data['wakeword'] = this.wakeword;
    data['API'] = this.currentAPI;
    data['ascensciaToken'] = this.ascensciaToken;
    data['language'] = this.language;
    data['translationLanguage'] = this.translationLanguage;
    data['ttsLanguage'] = this.ttsLanguage;
    data['agreementSigned'] = this.agreementSigned;
    data['showLockscreenOverlay'] = this.showLockscreenOverlay;
    return data;
  }
}
