import '/app/app_config.dart';
import 'package:ascenscia/app/data/models/auth_model.dart';
import 'package:ascenscia/app/data/models/settings_model.dart';
import 'package:ascenscia/app/data/models/user_model.dart';
import 'package:ascenscia/app/services/ascenscia_service.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class SettingsService extends GetxService {
  NotificationService notificationService = Get.find();
  AscensciaService ascensciaService = Get.find();
  final box = GetStorage();
  late AuthModel currentUser = new AuthModel(
      token: "initial",
      user: UserModel(
          userID: 0, username: "", email: "", firstName: "", lastName: ""));

  late SettingsModel currentSettings = new SettingsModel(
      tutorialVirgin: true,
      isDataPrivate: false,
      ascensciaUsername: "",
      ascensciaToken: "",
      ascensciaUrl: "",
      accessToken: "empty",
      organization: "empty",
      rootURL: "empty",
      currentAPI: "empty",
      language: "en-US",
      translationLanguage: "fr",
      ttsLanguage: "en-US",
      wakeword: 'keyword.table',
      agreementSigned: false,
      showLockscreenOverlay: false);

  SettingsModel loadSettings() {
    this.currentSettings.ascensciaToken =
        box.read('ascensciaToken') != null ? box.read('ascensciaToken') : "";
    this.currentSettings.accessToken =
        box.read('accessToken') != null ? box.read('accessToken') : "empty";
    this.currentSettings.ascensciaUsername = box.read('ascensciaUsername') != null
        ? box.read('ascensciaUsername')
        : "";
    this.currentSettings.organization =
        box.read('organization') != null ? box.read('organization') : "";
    this.currentSettings.ascensciaUrl =
        box.read('ascensciaUrl') != null ? box.read('ascensciaUrl') : "";
    this.currentSettings.rootURL =
        box.read('rootURL') != null ? box.read('rootURL') : "empty";
    this.currentSettings.tutorialVirgin = box.read('tutorialVirgin') ?? true;
    this.currentSettings.currentAPI =
        box.read('API') != null ? box.read('API') : "empty";
    this.currentSettings.isDataPrivate = box.read('isDataPrivate') ?? false;
    this.currentSettings.language = box.read('language') ?? "en-US";
    this.currentSettings.language = box.read('ttsLanguage') ?? "en-US";
    this.currentSettings.translationLanguage =
        box.read('translationLanguage') ?? "FR";
    this.currentSettings.wakeword = box.read('wakeword') ?? 'keyword.table';
    this.currentSettings.agreementSigned = box.read('agreementSigned') ?? false;
    this.currentSettings.showLockscreenOverlay =
        box.read('showLockscreenOverlay') ?? false;
    return this.currentSettings;
  }

  void setascensciaUsername(String str) {
    this.currentSettings.ascensciaUsername = str;
  }

  String getascensciaUsername() {
    var mem = box.read('ascensciaUsername');
    return mem == null ? "" : this.currentSettings.ascensciaUsername;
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

  void setLockscreenOverlay(bool val) {
    this.currentSettings.showLockscreenOverlay = val;
  }

  bool getLockscreenOverlay() {
    return this.currentSettings.showLockscreenOverlay;
  }

  void setAgreementSigned(bool val) {
    this.currentSettings.agreementSigned = val;
  }

  void setAPI(String apiName) {
    this.currentSettings.currentAPI = apiName;
    box
        .write('API', apiName)
        .then((_) => {print("New API value saved: $apiName")});
    ascensciaService.analytics
        ?.logEvent(name: "set_api_value", parameters: {"api": apiName});
  }

  void setDataPrivacy(bool val) {
    this.currentSettings.isDataPrivate = val;
    box.write('isDataPrivate', val);
  }

  bool getDataPrivacy() {
    return this.currentSettings.isDataPrivate;
  }

  void setOrganization(String org) {
    this.currentSettings.organization = org;
    box.write('organization', org);
  }

  void setascensciaUrl(String url) {
    this.currentSettings.ascensciaUrl = url;
    box.write('ascensciaUrl', url);
  }

  String getOrganization() {
    return this.currentSettings.organization;
  }

  String getascensciaUrl() {
    return this.currentSettings.ascensciaUrl;
  }

  void setLanguage(String lan) {
    this.currentSettings.language = lan;
    notificationService.notifyClient("Language saved to $lan");
    box.write('language', lan);
  }

  void setTTSLanguage(String lan) {
    this.currentSettings.ttsLanguage = lan;
    notificationService.notifyClient("TTS Language saved to $lan");
    box.write('ttsLanguage', lan);
  }

  String getTTSLanguage() {
    return this.currentSettings.ttsLanguage;
  }

  String getLanguage() {
    return this.currentSettings.language;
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

  String getAPI() {
    return this.currentSettings.currentAPI == "empty"
        ? box.read('API')
        : this.currentSettings.currentAPI;
  }

  Future<void> saveSettings() async {
    print("Writing Settings file..");
    box.write('tutorialVirgin', this.currentSettings.tutorialVirgin);
    box.write('admin', this.currentSettings.admin);
    box.write('isDataPrivate', this.currentSettings.isDataPrivate);
    box.write('language', this.currentSettings.language);
    box.write('ttsLanguage', this.currentSettings.ttsLanguage);
    box.write('translationLanguage', this.currentSettings.translationLanguage);
    box.write('wakeword', this.currentSettings.wakeword);
    box.write('agreementSigned', this.currentSettings.agreementSigned);
    box.write(
        'showLockscreenOverlay', this.currentSettings.showLockscreenOverlay);
    saveCredentials();
  }

  Future<void> saveCredentials() async {
    box.write('ascensciaUsername', this.currentSettings.ascensciaUsername);
    box.write('accessToken', this.currentSettings.accessToken);
    box.write('ascensciaToken', this.currentSettings.ascensciaToken);
    box.write('ascensciaUrl', this.currentSettings.ascensciaUrl);
    box.write('rootURL', this.currentSettings.rootURL);
    box.write('API', this.currentSettings.currentAPI);
  }

  bool hasValidElabJournalQR() {
    if (currentSettings.accessToken == "empty" ||
        currentSettings.rootURL == "empty") {
      return false;
    } else {
      return true;
    }
  }

  String getRootURL() {
    return currentSettings.rootURL;
  }

  void setCredentials(String apiName, String accessTok, String rtURL) {
    this.currentSettings.currentAPI = apiName;
    this.currentSettings.accessToken = accessTok;
    this.currentSettings.rootURL = rtURL;
    AppConfig.rootUrl = rtURL;
    saveCredentials();
  }

  List<String> getCredentials() {
    return [this.currentSettings.accessToken, this.currentSettings.rootURL];
  }

  void setToken(String v) {
    this.currentSettings.accessToken = v;
  }

  String getToken() {
    return this.currentSettings.accessToken;
  }

  void setascensciaToken(String v) {
    this.currentSettings.ascensciaToken = v;
  }

  String getascensciaToken() {
    var mem = box.read('ascensciaToken');
    return mem == null ? "" : this.currentSettings.ascensciaToken;
  }

  void setResearchField(String researchField) {
    this.currentSettings.researchField = researchField;
  }

  String getResearchField() {
    return this.currentSettings.researchField;
  }

  void setTutorialVirgin(bool val) {
    this.currentSettings.tutorialVirgin = val;
  }

  bool gettutorialVirgin() {
    return this.currentSettings.tutorialVirgin;
  }

  void printCredentials() {
    print("Credentials: [" +
        currentSettings.accessToken +
        " | " +
        currentSettings.rootURL +
        "], user must use QR");
  }
}
