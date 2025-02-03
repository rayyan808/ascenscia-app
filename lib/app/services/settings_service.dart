import 'package:ascenscia/app/data/models/settings_model.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/main.dart';
import 'package:flutter/foundation.dart';
import 'package:get_storage/get_storage.dart';

import '/app/app_config.dart';

class SettingsService {
  NotificationService notificationService = getIt<NotificationService>();
  final box = GetStorage();

  late SettingsModel currentSettings = new SettingsModel(
      isDataPrivate: false,
      darkMode: false,
      muteProtocolSteps: false,
      smartProtocolStepsEnabled: true,
      elementaUsername: "",
      elementaToken: "",
      elementaOrganization: "",
      elementaUrl: "",
      onPremiseURL: "",
      accessToken: "empty",
      elnOrganization: "empty",
      voiceSpeed: "+0",
      voiceSensitivity: "aggressive",
      voiceCutOffTime: 4,
      voiceReactivation: 4,
      bluetoothProfile: "empty",
      rootURL: "empty",
      currentAPI: "empty",
      voiceInputLanguage: "en-US",
      translationLanguage: "fr",
      ttsLanguage: "en-US",
      ssmlLanguage: "en-US",
      ssmlSpeaker: "en-US-JennyNeural",
      ttsSpeaker: "en-US-JennyNeural",
      applicationID: "empty",
      secret: "empty",
      wakeword: 'ascenscia.table',
      agreementSigned: false,
      showLockscreenOverlay: false,
      onPremiseMode: false,
      elementaRefreshToken: "empty",
      refreshToken: '',
      luisAppID: '',
      organizationName: '');

  SettingsService() {
    loadSettings();
  }
  SettingsModel loadSettings() {
    this.currentSettings.luisAppID = box.read('luisAppID') != null
        ? box.read('luisAppID')
        : "e76c5d71-abeb-4968-ac13-f92471a2a127";
    this.currentSettings.applicationID =
        box.read('applicationID') != null ? box.read('applicationID') : "empty";
    this.currentSettings.voiceSpeed =
        box.read('voiceSpeed') != null ? box.read('voiceSpeed') : "+0";
    this.currentSettings.voiceSensitivity =
        box.read('voiceSensitivity') ?? "aggressive";
    this.currentSettings.voiceCutOffTime = box.read('voiceCutOffTime') ?? 4;
    this.currentSettings.voiceReactivation = box.read('voiceReactivation') ?? 4;
    this.currentSettings.bluetoothProfile =
        box.read('bluetoothProfile') ?? "Normal";
    this.currentSettings.elnOrganization = box.read('elnOrganization') != null
        ? box.read('elnOrganization')
        : "empty";
    this.currentSettings.secret =
        box.read('secret') != null ? box.read('secret') : "empty";
    this.currentSettings.elementaToken =
        box.read('elementaToken') != null ? box.read('elementaToken') : "";
    this.currentSettings.accessToken =
        box.read('accessToken') != null ? box.read('accessToken') : "empty";
    this.currentSettings.refreshToken =
        box.read('refreshToken') != null ? box.read('refreshToken') : "empty";

    this.currentSettings.elementaRefreshToken =
        box.read('elementaRefreshToken') != null
            ? box.read('elementaRefreshToken')
            : "empty";
    this.currentSettings.elementaUsername = box.read('elementaUsername') != null
        ? box.read('elementaUsername')
        : "";
    this.currentSettings.elementaOrganization =
        box.read('elementaOrganization') != null
            ? box.read('elementaOrganization')
            : "";
    this.currentSettings.elementaUrl =
        box.read('elementaUrl') != null ? box.read('elementaUrl') : "";
    this.currentSettings.rootURL =
        box.read('rootURL') != null ? box.read('rootURL') : "empty";
    this.currentSettings.darkMode = box.read('darkMode') ?? false;
    this.currentSettings.currentAPI =
        box.read('API') != null ? box.read('API') : "empty";
    this.currentSettings.isDataPrivate = box.read('isDataPrivate') ?? false;
    this.currentSettings.voiceInputLanguage =
        box.read('voiceInputLanguage') ?? "en-US";
    this.currentSettings.ssmlSpeaker =
        box.read('ssmlSpeaker') ?? "en-US-JennyNeural";
    this.currentSettings.ttsSpeaker =
        box.read('ttsSpeaker') ?? "en-US-JennyNeural";
    this.currentSettings.ttsLanguage = box.read('ttsLanguage') ?? "en-US";
    this.currentSettings.ssmlLanguage = box.read('ssmlLanguage') ?? "en-US";
    this.currentSettings.translationLanguage =
        box.read('translationLanguage') ?? "FR";
    this.currentSettings.wakeword = box.read('wakeword') ?? "ascenscia.table";
    this.currentSettings.agreementSigned = box.read('agreementSigned') ?? false;
    this.currentSettings.showLockscreenOverlay =
        box.read('showLockscreenOverlay') ?? false;
    this.currentSettings.onPremiseMode = box.read('onPremiseMode') ?? false;
    this.currentSettings.onPremiseURL =
        box.read('onPremiseURL') != null ? box.read('onPremiseURL') : "";
    this.currentSettings.organizationName = box.read('organizationName') != null
        ? box.read('organizationName')
        : "";
    this.currentSettings.muteProtocolSteps = box.read('muteProtocolSteps') ?? false;
    this.currentSettings.smartProtocolStepsEnabled = box.read('smartProtocolStepsEnabled') ?? true;
    return this.currentSettings;
  }

  void setElementaUsername(String str) {
    this.currentSettings.elementaUsername = str;
  }

  String getElementaUsername() {
    var mem = box.read('elementaUsername');
    return mem == null ? "" : this.currentSettings.elementaUsername;
  }

  void makeAdmin() {
    this.currentSettings.admin = true;
  }

  void unmakeAdmin() {
    this.currentSettings.admin = false;
  }

  bool agreementSigned() {
    return this.currentSettings.agreementSigned;
  }

  bool muteProtocolSteps() {
    return this.currentSettings.muteProtocolSteps;
  }

    bool smartProtocolStepsEnabled() {
    return this.currentSettings.smartProtocolStepsEnabled;
  }

  void setLockscreenOverlay(bool val) {
    this.currentSettings.showLockscreenOverlay = val;
  }

  bool getLockscreenOverlay() {
    return this.currentSettings.showLockscreenOverlay;
  }

  void setAgreementSigned(bool val) {
    this.currentSettings.agreementSigned = val;
  }

  void setSpeakProtocolSteps(bool val) {
    this.currentSettings.muteProtocolSteps = val;
    box.write('muteProtocolSteps', val);
  }

  void setSmartProtocolStepsEnabled(bool val) {
    this.currentSettings.smartProtocolStepsEnabled = val;
    box.write('smartProtocolStepsEnabled', val);
  }

  void setAPI(String apiName) {
    this.currentSettings.currentAPI = apiName;
    box
        .write('API', apiName)
        .then((_) => {print("New API value saved: $apiName")});
  }

  String getAPI() {
    return this.currentSettings.currentAPI;
  }

  void setDataPrivacy(bool val) {
    this.currentSettings.isDataPrivate = val;
    box.write('isDataPrivate', val);
  }

  bool getDataPrivacy() {
    return this.currentSettings.isDataPrivate;
  }

  void setElnOrganization(String val) {
    this.currentSettings.elnOrganization = val;
    box.write('elnOrganization', this.currentSettings.elnOrganization);
  }

  String getElnOrganization() {
    return this.currentSettings.elnOrganization;
  }

  void resetAscensciaCredentials() {
    setElementaToken("");
    setElementaUsername("");
    setElementaRefreshToken("");
    setElementaOrganization("");
  }

  void setDarkMode(bool val) {
    this.currentSettings.darkMode = val;
    box.write('darkMode', val);
  }

  bool getDarkMode() {
    return this.currentSettings.darkMode;
  }

  void setELNOrganization(String org) {
    this.currentSettings.elnOrganization = org;
    box.write('elnOrganization', org);
  }

  void setElementaOrganization(String org) {
    this.currentSettings.elementaOrganization = org;
    box.write('elementaOrganization', org);
  }

  void setElementaUrl(String url) {
    this.currentSettings.elementaUrl = url;
    box.write('elementaUrl', url);
  }

  void setonPremiseURL(String url) {
    this.currentSettings.onPremiseURL = url;
    AppConfig.onPremiseEndpoint = url;
    box.write('onPremiseURL', url);
  }

  void setAccessToken(String token) {
    this.currentSettings.accessToken = token;
    box.write('accessToken', token);
  }

  String getAccessToken() {
    return this.currentSettings.accessToken;
  }

  void setRefreshToken(String token) {
    this.currentSettings.refreshToken = token;
    box.write('refreshToken', token);
  }

  String getRefreshToken() {
    return this.currentSettings.refreshToken;
  }

  void setElementaRefreshToken(String token) {
    this.currentSettings.elementaRefreshToken = token;
    box.write('elementaRefreshToken', token);
  }

  String getElementaRefreshToken() {
    return this.currentSettings.elementaRefreshToken;
  }

  String getELNOrganization() {
    return this.currentSettings.elnOrganization;
  }

  String getElementaOrganization() {
    return this.currentSettings.elementaOrganization;
  }

  String getElementaUrl() {
    return this.currentSettings.elementaUrl;
  }

  String getonPremiseURL() {
    return this.currentSettings.onPremiseURL;
  }

  void setOAuthCredentials(String appID, String privKey, String organization) {
    this.currentSettings.applicationID = appID;
    this.currentSettings.secret = privKey;
    this.currentSettings.elnOrganization = organization;
  }

  Map<String, String> getOAuthCredentials() {
    return {
      "applicationID": this.currentSettings.applicationID,
      "secret": this.currentSettings.secret,
      "organization": this.currentSettings.elnOrganization
    };
  }

  void setVoiceInputLanguage(String lan) {
    this.currentSettings.voiceInputLanguage = lan;
    box.write('language', lan);
  }

  void setTTSLanguage(String lan) {
    this.currentSettings.ttsLanguage = lan;
    box.write('ttsLanguage', lan);
  }

  String getTTSLanguage() {
    return this.currentSettings.ttsLanguage;
  }

  String getSSMLLanguage() {
    return this.currentSettings.ssmlLanguage;
  }

  String getVoiceInputLanguage() {
    return this.currentSettings.voiceInputLanguage;
  }

  String getSSMLSpeaker() {
    return this.currentSettings.ssmlSpeaker;
  }

  void setSSMLSpeaker(String speaker) {
    this.currentSettings.ssmlSpeaker = speaker;
  }

  String getTTSSpeaker() {
    return this.currentSettings.ttsSpeaker;
  }

  void setTTSSpeaker(String speaker) {
    this.currentSettings.ttsSpeaker = speaker;
  }

  void setTranslationLanguage(String lan) {
    this.currentSettings.translationLanguage = lan;
    box.write('translationLanguage', lan);
  }

  String getTranslationLanguage() {
    return this.currentSettings.translationLanguage;
  }

  void setWakeword(String wakeword) {
    this.currentSettings.wakeword = wakeword;
    box.write('wakeword', wakeword);
  }

  String getWakeword() {
    return this.currentSettings.wakeword;
  }

  void setOrganizationName(String name) {
    this.currentSettings.organizationName = name;
    box.write('organizationName', this.currentSettings.organizationName);
  }

  String? getOrganizationName() {
    return this.currentSettings.organizationName;
  }

  String getLuisAppID() {
    return this.currentSettings.luisAppID;
  }

  void setLuisAppID(String val) {
    this.currentSettings.luisAppID = val;
    box.write('luisAppID', val);
  }

  Future<void> saveSettings() async {
    debugPrint("Writing Settings file..");
    box.write('luisAppID', this.currentSettings.luisAppID);
    box.write('darkMode', this.currentSettings.darkMode);
    box.write('admin', this.currentSettings.admin);
    box.write('isDataPrivate', this.currentSettings.isDataPrivate);
    box.write('voiceInputLanguage', this.currentSettings.voiceInputLanguage);
    box.write('ttsLanguage', this.currentSettings.ttsLanguage);

    box.write('ssmlSpeaker', this.currentSettings.ssmlSpeaker);
    box.write('ttsSpeaker', this.currentSettings.ttsSpeaker);
    box.write('ssmlLanguage', this.currentSettings.ssmlLanguage);
    box.write('translationLanguage', this.currentSettings.translationLanguage);
    box.write('wakeword', this.currentSettings.wakeword);
    box.write('agreementSigned', this.currentSettings.agreementSigned);
    box.write(
        'showLockscreenOverlay', this.currentSettings.showLockscreenOverlay);
    box.write('voiceSpeed', this.currentSettings.voiceSpeed);
    box.write('voiceSensitivity', this.currentSettings.voiceSensitivity);
    box.write('voiceCutOffTime', this.currentSettings.voiceCutOffTime);
    box.write('voiceReactivation', this.currentSettings.voiceReactivation);
    box.write('bluetoothProfile', this.currentSettings.bluetoothProfile);
    box.write('muteProtocolSteps', this.currentSettings.muteProtocolSteps);
    saveCredentials();
  }

  void saveCredentials() async {
    box.write('applicationID', this.currentSettings.applicationID);
    box.write('secret', this.currentSettings.secret);
    box.write('elnOrganization', this.currentSettings.elnOrganization);
    box.write('elementaUsername', this.currentSettings.elementaUsername);
    box.write('refreshToken', this.currentSettings.refreshToken);
    box.write('accessToken', this.currentSettings.accessToken);
    box.write('elementaToken', this.currentSettings.elementaToken);
    box.write(
        'elementaRefreshToken', this.currentSettings.elementaRefreshToken);
    box.write('elementaUrl', this.currentSettings.elementaUrl);
    box.write('rootURL', this.currentSettings.rootURL);
    box.write('API', this.currentSettings.currentAPI);
    box.write('onPremiseMode', this.currentSettings.onPremiseMode);
    box.write('onPremiseURL', this.currentSettings.onPremiseURL);
  }

  bool hasValidElabJournalQR() {
    if (currentSettings.accessToken == "empty" ||
        currentSettings.rootURL == "empty") {
      return false;
    } else {
      return true;
    }
  }

  String getSavedRootURL() {
    return currentSettings.rootURL;
  }

  void setElnCredentials(String apiName, String accessTok, String rtURL) {
    this.currentSettings.currentAPI = apiName;
    this.currentSettings.accessToken = accessTok;
    this.currentSettings.rootURL = rtURL;
    saveCredentials();
  }

  void resetELNCredentials() {
    setElnCredentials("empty", "empty", "empty");
  }

  List<String> getCredentials() {
    return [this.currentSettings.accessToken, this.currentSettings.rootURL];
  }

  void setToken(String v) {
    this.currentSettings.accessToken = v;
    box.write('accessToken', v);
  }

  String getToken() {
    return this.currentSettings.accessToken;
  }

  void setElementaToken(String v) {
    this.currentSettings.elementaToken = v;
    box.write('elementaToken', v);
  }

  String getElementaToken() {
    var mem = box.read('elementaToken');
    return mem == null ? "" : this.currentSettings.elementaToken;
  }

  void setVoiceSpeed(String speed) {
    this.currentSettings.voiceSpeed = speed;
    box.write('voiceSpeed', speed);
  }

  String getVoiceSpeed() {
    return this.currentSettings.voiceSpeed;
  }

  void setVoiceSensitivity(String sensitivity) {
    this.currentSettings.voiceSensitivity = sensitivity;
    box.write('voiceSensitivity', sensitivity);
  }

  String getVoiceSensitivity() {
    return this.currentSettings.voiceSensitivity;
  }

  void setVoiceCutOffTime(int cutOffTime) {
    this.currentSettings.voiceCutOffTime = cutOffTime;
    box.write('voiceCutOffTime', cutOffTime);
  }

  int getVoiceCutOffTime() {
    return this.currentSettings.voiceCutOffTime;
  }

  void setVoiceReactivation(int reactivation) {
    this.currentSettings.voiceReactivation = reactivation;
    box.write('voiceReactivation', reactivation);
  }

  int getVoiceReactivation() {
    return this.currentSettings.voiceReactivation;
  }

  void setBluetoothProfile(String bluetoothProfile) {
    this.currentSettings.bluetoothProfile = bluetoothProfile;
    box.write('bluetoothProfile', bluetoothProfile);
  }

  String getBluetoothProfile() {
    return this.currentSettings.bluetoothProfile;
  }

  void setResearchField(String researchField) {
    this.currentSettings.researchField = researchField;
  }

  String getResearchField() {
    return this.currentSettings.researchField;
  }

  void setOnPremiseMode(bool val) {
    this.currentSettings.onPremiseMode = val;
  }

  bool getOnPremiseMode() {
    return this.currentSettings.onPremiseMode;
  }

  void printCredentials() {
    print("Credentials: [" +
        currentSettings.accessToken +
        " | " +
        currentSettings.rootURL +
        "], user must use QR");
  }

  void setSSMLLanguage(String lan) {
    this.currentSettings.ssmlLanguage = lan;
    box.write('ssmlLanguage', lan);
  }
}
