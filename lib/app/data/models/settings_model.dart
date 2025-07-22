class SettingsModel {
  bool isAIMode = true;
  bool smartProtocolStepsEnabled = true;
  bool darkMode = false;
  bool agreementSigned = false;
  bool showLockscreenOverlay = false;
  bool onPremiseMode = false;
  bool muteProtocolSteps = false;
  String luisAppID = "";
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
  String voiceSensitivity = "aggressive";
  int voiceCutOffTime = 4;
  int voiceReactivation = 4;
  String voiceInputLanguage = "en-US";
  String bluetoothProfile = "empty";
  String researchField = "empty";
  String ttsLanguage = "en-US";
  String ssmlSpeaker = "en-US-JennyNeural";
  String ttsSpeaker = "en-US-JennyNeural";
  String ssmlLanguage = "en-US";
  String secret = "empty";
  String applicationID = "empty";
  String elnOrganization = "empty";
  String organizationName = '';

  SettingsModel(
      {required this.isAIMode,
      required this.darkMode,
      required this.elementaUsername,
      required this.elementaToken,
      required this.elementaUrl,
      required this.accessToken,
      required this.muteProtocolSteps,
      required this.rootURL,
      required this.currentAPI,
      required this.wakeword,
      required this.voiceInputLanguage,
      required this.voiceSpeed,
      required this.smartProtocolStepsEnabled,
      required this.voiceSensitivity,
      required this.voiceCutOffTime,
      required this.voiceReactivation,
      required this.bluetoothProfile,
      required this.ttsLanguage,
      required this.onPremiseMode,
      required this.onPremiseURL,
      required this.luisAppID,
      required this.ssmlLanguage,
      required this.translationLanguage,
      required this.agreementSigned,
      required this.showLockscreenOverlay,
      required this.elementaOrganization,
      required this.applicationID,
      required this.secret,
      required this.elnOrganization,
      required this.elementaRefreshToken,
      required this.refreshToken,
      required this.organizationName,
      required this.ssmlSpeaker,
      required this.ttsSpeaker});

  SettingsModel.fromJson(Map<String, dynamic> json) {
    this.muteProtocolSteps = json['muteProtocolSteps'];
    this.smartProtocolStepsEnabled = json['smartProtocolStepsEnabled'];
    this.elnOrganization = json['elnOrganization'];
    this.applicationID = json['applicationID'];
    this.secret = json['secret'];
    this.elementaUsername = json['elementaUsername'];
    this.ttsSpeaker = json['ttsSpeaker'];
    this.ssmlSpeaker = json['ssmlSpeaker'];
    this.refreshToken = json['refreshToken'];
    this.accessToken = json['accessToken'];
    this.elementaOrganization = json['elementaOrganization'];
    this.elementaUrl = json['elementaUrl'];
    this.rootURL = json['rootURL'];
    this.currentAPI = json['API'];
    this.voiceSpeed = json['voiceSpeed'];
    this.voiceSensitivity = json['voiceSensitivity'];
    this.voiceCutOffTime = json['voiceCutOffTime'];
    this.voiceReactivation = json['voiceReactivation'];
    this.bluetoothProfile = json['bluetoothProfile'];
    this.wakeword = json['wakeword'];
    this.onPremiseURL = json['onPremiseURL'];
    this.elementaToken = json['elementaToken'];
    this.voiceInputLanguage = json['voiceInputLanguage'];
    this.translationLanguage = json['translationLanguage'];
    this.ttsLanguage = json['ttsLanguage'];
    this.ssmlLanguage = json['ssmlLanguage'];
    this.agreementSigned = json['agreementSigned'];
    this.isAIMode = json['isAIMode'];
    this.showLockscreenOverlay = json['showLockscreenOverlay'];
    this.elementaRefreshToken = json['elementaRefreshToken'];
    this.onPremiseMode = json['onPremiseMode'];
    return;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['elnOrganization'] = this.elnOrganization;
    data['muteProtocolSteps'] = this.muteProtocolSteps;
    data['applicationID'] = this.applicationID;
    data['secret'] = this.secret;
    data['elementaUsername'] = this.elementaUsername;
    data['refreshToken'] = this.refreshToken;
    data['accessToken'] = this.accessToken;
    data['smartProtocolStepsEnabled'] = this.smartProtocolStepsEnabled;
    data['elementaRefreshToken'] = this.elementaRefreshToken;
    data['elementaOrganization'] = this.elementaOrganization;
    data['elementaUrl'] = this.elementaUrl;
    data['rootURL'] = this.rootURL;
    data['voiceSpeed'] = this.voiceSpeed;
    data['voiceSensitivity'] = this.voiceSensitivity;
    data['voiceCutOffTime'] = this.voiceCutOffTime;
    data['voiceReactivation'] = this.voiceReactivation;
    data['bluetoothProfile'] = this.bluetoothProfile;
    data['wakeword'] = this.wakeword;
    data['API'] = this.currentAPI;
    data['onPremiseURL'] = this.onPremiseURL;
    data['elementaToken'] = this.elementaToken;
    data['ttsSpeaker'] = this.ttsSpeaker;
    data['ssmlSpeaker'] = this.ssmlSpeaker;
    data['voiceInputLanguage'] = this.voiceInputLanguage;
    data['translationLanguage'] = this.translationLanguage;
    data['ttsLanguage'] = this.ttsLanguage;
    data['ssmlLanguage'] = this.ssmlLanguage;
    data['agreementSigned'] = this.agreementSigned;
    data['showLockscreenOverlay'] = this.showLockscreenOverlay;
    data['onPremiseMode'] = this.onPremiseMode;
    data['isAIMode'] = this.isAIMode;
    return data;
  }
}
