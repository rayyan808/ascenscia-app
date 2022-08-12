class SettingsModel {
  bool surveyVirgin = true;
  bool isDataPrivate = false;
  bool agreementSigned = false;
  bool showLockscreenOverlay = false;
  String accessToken = "empty";
  String rootURL = "empty";
  String elementaUsername = "empty";
  String elementaPassword = "empty";
  String translationLanguage = "fr";
  String wakeword = 'keyword.table';
  bool admin = false;
  String currentAPI = "empty";
  String language = "en-US";
  String researchField = "empty";
  String ttsLanguage = "en-US";
  SettingsModel(
      {required this.surveyVirgin,
      required this.isDataPrivate,
        required this.elementaUsername,
        required this.elementaPassword,
      required this.accessToken,
      required this.rootURL,
      required this.currentAPI,
        required this.wakeword,
        required this.language,
        required this.ttsLanguage,
        required this.translationLanguage,
        required this.agreementSigned,
        required this.showLockscreenOverlay
      });

  SettingsModel.fromJson(Map<String, dynamic> json) {
    this.surveyVirgin = json['surveyVirgin'];
    this.elementaUsername = json['elementaUsername'];
    this.accessToken = json['accessToken'];
    this.rootURL = json['rootURL'];
    this.currentAPI = json['API'];
    this.wakeword = json['wakeword'];
    this.elementaPassword = json['elementaPassword'];
    this.language = json['language'];
    this.translationLanguage = json['translationLanguage'];
    this.ttsLanguage = json['ttsLanguage'];
    this.agreementSigned = json['agreementSigned'];
    this.showLockscreenOverlay = json['showLockscreenOverlay'];
    return;
  }
  
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['elementaUsername'] = this.elementaUsername;
    data['surveyVirgin'] = this.surveyVirgin;
    data['accessToken'] = this.accessToken;
    data['rootURL'] = this.rootURL;
    data['wakeword'] = this.wakeword;
    data['API'] = this.currentAPI;
    data['elementaPassword'] = this.elementaPassword;
    data['language'] = this.language;
    data['translationLanguage'] = this.translationLanguage;
    data['ttsLanguage'] = this.ttsLanguage;
    data['agreementSigned'] = this.agreementSigned;
    data['showLockscreenOverlay'] = this.showLockscreenOverlay;
    return data;
  }
}
