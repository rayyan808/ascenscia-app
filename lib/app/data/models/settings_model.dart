class SettingsModel {
  bool isDataPrivate = false;
  bool darkMode = false;
  bool agreementSigned = false;
  bool showLockscreenOverlay = false;
  bool onPremiseMode = false;
  String accessToken = "empty";
  String refreshToken = "";
  String elementaUrl = "empty";
  String onPremiseURL = "empty";
  String elementaToken = "empty";
  String elementaRefreshToken = "empty";
  String rootURL = "empty";
  String elementaUsername = "empty";
  String elementaOrganization = "empty";
  String translationLanguage = "FR";
  String wakeword = 'ascenscia.table';
  bool admin = false;
  String currentAPI = "empty";
  String voiceSpeed = "+0";
  String language = "en-US";
  String researchField = "empty";
  String ttsLanguage = "en-US";
  String protocolTTSLanguage = "en-US";
  String secret = "empty";
  String applicationID = "empty";
  String elnOrganization = "empty";

  SettingsModel(
      {required this.isDataPrivate,
      required this.darkMode,
      required this.elementaUsername,
      required this.elementaToken,
      required this.elementaUrl,
      required this.accessToken,
      required this.rootURL,
      required this.currentAPI,
      required this.wakeword,
      required this.language,
      required this.voiceSpeed,
      required this.ttsLanguage,
      required this.onPremiseMode,
      required this.onPremiseURL,
      required this.protocolTTSLanguage,
      required this.translationLanguage,
      required this.agreementSigned,
      required this.showLockscreenOverlay,
      required this.elementaOrganization,
      required this.applicationID,
      required this.secret,
      required this.elnOrganization,
      required this.elementaRefreshToken,
      required this.refreshToken});

  SettingsModel.fromJson(Map<String, dynamic> json) {
    this.elnOrganization = json['elnOrganization'];
    this.applicationID = json['applicationID'];
    this.secret = json['secret'];
    this.elementaUsername = json['elementaUsername'];

    this.refreshToken = json['refreshToken'];
    this.accessToken = json['accessToken'];
    this.elementaOrganization = json['elementaOrganization'];
    this.elementaUrl = json['elementaUrl'];
    this.rootURL = json['rootURL'];
    this.currentAPI = json['API'];
    this.voiceSpeed = json['voiceSpeed'];
    this.wakeword = json['wakeword'];
    this.onPremiseURL = json['onPremiseURL'];
    this.elementaToken = json['elementaToken'];
    this.language = json['language'];
    this.translationLanguage = json['translationLanguage'];
    this.ttsLanguage = json['ttsLanguage'];
    this.protocolTTSLanguage = json['protocolTTSLanguage'];
    this.agreementSigned = json['agreementSigned'];
    this.showLockscreenOverlay = json['showLockscreenOverlay'];
    this.elementaRefreshToken = json['elementaRefreshToken'];
    this.onPremiseMode = json['onPremiseMode'];
    return;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['elnOrganization'] = this.elnOrganization;
    data['applicationID'] = this.applicationID;
    data['secret'] = this.secret;
    data['elementaUsername'] = this.elementaUsername;
    data['tutorialVirgin'] = this.tutorialVirgin;
    data['refreshToken'] = this.refreshToken;
    data['accessToken'] = this.accessToken;
    data['elementaRefreshToken'] = this.elementaRefreshToken;
    data['elementaOrganization'] = this.elementaOrganization;
    data['elementaUrl'] = this.elementaUrl;
    data['rootURL'] = this.rootURL;
    data['voiceSpeed'] = this.voiceSpeed;
    data['wakeword'] = this.wakeword;
    data['API'] = this.currentAPI;
    data['onPremiseURL'] = this.onPremiseURL;
    data['elementaToken'] = this.elementaToken;
    data['language'] = this.language;
    data['translationLanguage'] = this.translationLanguage;
    data['ttsLanguage'] = this.ttsLanguage;
    data['protocolTTSLanguage'] = this.protocolTTSLanguage;
    data['agreementSigned'] = this.agreementSigned;
    data['showLockscreenOverlay'] = this.showLockscreenOverlay;
    data['onPremiseMode'] = this.onPremiseMode;
    return data;
  }
}
