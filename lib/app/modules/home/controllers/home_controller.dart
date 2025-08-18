import 'dart:async';
import 'dart:io';

import 'package:ascenscia/app/app_constants.dart';
import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/app_errors.dart';
import 'package:ascenscia/app/data/api/notebook_api.dart';
import 'package:ascenscia/app/data/models/experiment_collection.dart';
import 'package:ascenscia/app/data/models/experiment_model.dart';
import 'package:ascenscia/app/data/models/protocol_model.dart';
import 'package:ascenscia/app/routes/app_routes.dart';
import 'package:ascenscia/app/services/bluetooth_service.dart';
import 'package:ascenscia/app/services/elementa_service.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/platform_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:vpn_connection_detector/vpn_connection_detector.dart';

import '/app/app_config.dart';

class HomeController extends ChangeNotifier {
  static const bluetoothChannel =
      const MethodChannel('ascenscia.api/bluetooth');
  NotificationService notificationService = getIt<NotificationService>();

  String version = "";
  String buildNumber = "";
  String currentAPI = "";
  late BuildContext context;
  bool deviceSupported = true;
  bool isAdapterReady = false;
  bool isHeadsetReady = false;
  bool bluetoothAvailable = false;
  String appbarTitle = "My experiments";
  String imgUrl = "";

  SettingsService settingsService = getIt<SettingsService>();
  BluetoothService bluetoothService = getIt<BluetoothService>();
  PlatformService platformService = getIt<PlatformService>();
  ElementaService elementaService = getIt<ElementaService>();
  late NotebookAPI notebookAPI;
  ExperimentCollection finalExperimentCollection =
      ExperimentCollection.fromExperimentList([]);

  int selectedIndex = 0;
  int languageIndex = 2;
  int ttsLanguageIndex = 2;
  int ttsProtocolLanguageIndex = 2;
  int translationIndex = 3;
  int wakewordIndex = 2;
  int currentExperimentCollectionLength = 0;
  bool hasMoreExperiments = true;

  int voiceSpeedIndex = 4;
  int voiceSensitivityIndex = 2;
  int voiceCutOffTime = 4;
  int voiceReactivation = 4;
  int bluetoothProfileIndex = 2;

  LoadingState loadingState = LoadingState.waiting;
  LoadingState filterLoadingState = LoadingState.done;
  bool loadingExperimentsForNewPage = false;
  bool bluetoothToggleStatus = false;
  bool lockStudy = true;
  late StreamSubscription<InternetStatus> listener;

  //Future<bool?> bluetoothToggleStatus() => bluetoothService.attemptSwitch();
  String filter = "";
  String language = "English";
  String translationLanguage = "French";
  String ttsLanguage = "English";
  String ttsProtocolLanguage = "English";
  String wakeword = "ascenscia.table";
  String voiceSpeed = "+0";
  String voiceSensitivity = "aggressive";
  String bluetoothProfile = "Normal";
  bool bluetoothManagerBooted = false;
  final vpnDetector = VpnConnectionDetector();

/*This function handles the Callback between Native Code and Dart  */
  Future<dynamic> bluetoothMethodCallHandler(MethodCall methodCall) async {
    switch (methodCall.method) {
      case "status":
        handleStatusChange(methodCall.arguments);
        break;
      case "setToggleValue":
        bluetoothToggleStatus = methodCall.arguments;
        setBluetoothToggle(bluetoothToggleStatus);
        notifyListeners();
        break;
      case "bluetoothEnabled":
        print("BT Hardware set to ${methodCall.arguments}!");
        bluetoothAvailable = methodCall.arguments;
        break;
      default:
        print("Recieved undefined Method Call at Bluetooth Service.");
        break;
    }
    notifyListeners();
  }

/*  @override
  void onClose() async {
    super.onClose();
    await listener.cancel();
  }*/
  HomeController(BuildContext context) {
    this.context = context;
    notebookAPI = getIt<NotebookAPI>();
    currentAPI = settingsService.getAPI();
    notebookAPI.loadAPI(currentAPI, settingsService.getSavedRootURL(),
        settingsService.getAccessToken());
    /*================== Internet Listener Stream =============================*/
    listener =
        InternetConnection().onStatusChange.listen((InternetStatus status) {
      switch (status) {
        case InternetStatus.connected:
          if (loadingState == LoadingState.noInternet)
            //notificationService.notifyClientSuccess(
            //context, "Internet connected!");
            loadingState = LoadingState.done;
          break;
        case InternetStatus.disconnected:
          loadingState = LoadingState.noInternet;
          //notificationService.notifyClientError(context, "Internet failed.");
          break;
      }
    });

    setupEnvironment();
    /*===============================================*/
  }

  void handleStatusChange(String value) {
    switch (value) {
      case "CONNECTED":
        notificationService.notifyClientSuccess(context, "BT connected!");
        setBluetoothToggle(true);
        bluetoothAvailable = true;
        break;
      case "DISCONNECTED":
        notificationService.notifyClientNegative(
            context, "Bluetooth was switched off.");
        setBluetoothToggle(false);
        break;
      case "CONNECTING":
        notificationService.notifyClient(context, "BT Connecting..");
        bluetoothAvailable = false; //Don't let user interact during connection
        break;
      case "ERROR":
        notificationService.notifyClientError(context, "BT ERROR");
        setBluetoothToggle(false);
        bluetoothAvailable = false;
        break;
      case "UNSUPPORTED":
        notificationService.notifyClientError(
            context, "Your OS does not support BT Recording");
        bluetoothAvailable = false;
        setBluetoothToggle(false);
        break;
      case "UNDISCOVERED":
        notificationService.notifyClientNegative(
            context, "No suitable BT Device found. Re-connect.");
        break;
    }
    notifyListeners();
  }

  /* Sets the Bluetooth Toggle boolean value according to native response
  Disables the Toggle Switch if the device does not support Bluetooth Recording */
  Future<bool> attemptSwitch() async {
    try {
      final String result =
          await bluetoothChannel.invokeMethod('activateBluetooth');
      handleStatusChange(result);
    } on PlatformException catch (e) {
      print(e.message);
      return false;
    }
    return bluetoothToggleStatus;
  }

  /* Requests the Native Platform to redirect the user to the OS Bluetooth Settings*/
  void redirectToBluetoothSettings() async {
    try {
      platformService.redirectToBluetoothSettings();
      //handleStatusChange(result);
    } on PlatformException catch (e) {
      print(e.message);
      return;
    }
  }

  void setupEnvironment() async {
    elementaService.createEvent("enter_home", {});
    bluetoothChannel.setMethodCallHandler(bluetoothMethodCallHandler);
    AppConfig.researchField = settingsService.getResearchField();
    getSettings();
    setImgUrl();
    if (Platform.isAndroid && !bluetoothManagerBooted) {
      bluetoothAvailable = await platformService.startBluetoothManager();
      bluetoothManagerBooted = true;
    }
    if (currentAPI == "ClickUp") {
      await Future.delayed(Duration(seconds: 5));
      resetPageData();
      getExperiments(null);
    } else {
      resetPageData();
      getExperiments(null);
    }
  }

  void getSettings() async {
    getVoiceInputLanguage();
    getTTSLanguage();
    getTTSProtocolLanguage();
    getTranslationLanguage();
    getWakeword();
    getVoiceSensitivity();
    getBluetoothProfile();
    getVADCutOff();
    getVADReactivation();
  }

  void setVADSensitivity(int index) {
    switch (index) {
      case 2:
        notificationService.notifyClient(context, "VAD set to very strict");
        settingsService.setVoiceSensitivity("veryAggressive");
        platformService.setVADAggressiveness("veryAggressive");
        break;
      case 3:
        notificationService.notifyClient(context, "VAD set to strict");
        settingsService.setVoiceSensitivity("aggressive");
        platformService.setVADAggressiveness("aggressive");
        break;
      case 4:
        notificationService.notifyClient(context, "VAD set to sensitive");
        settingsService.setVoiceSensitivity("lowBitRate");
        platformService.setVADAggressiveness("lowBitRate");
        break;
      case 5:
        notificationService.notifyClient(context, "VAD set to very sensitive");
        settingsService.setVoiceSensitivity("quality");
        platformService.setVADAggressiveness("quality");
        break;
    }
    getVoiceSensitivity();
    notifyListeners();
  }

  void getVoiceSensitivity() {
    voiceSensitivity = settingsService.getVoiceSensitivity();
    voiceSensitivityIndex = UiConstants.voiceSensitivityEncodings.keys
        .firstWhere((element) =>
            UiConstants.voiceSensitivityEncodings[element] == voiceSensitivity);
    notifyListeners();
  }

  void setVADCutOff(int index) {
    switch (index) {
      case 2:
        notificationService.notifyClient(
            context, "VAD cut off set to very slow");
        settingsService.setVoiceCutOffTime(index);
        platformService.setNoteCutoff(11);
        break;
      case 3:
        notificationService.notifyClient(context, "VAD cut off is set to slow");
        settingsService.setVoiceCutOffTime(index);
        platformService.setNoteCutoff(9);
        break;
      case 4:
        notificationService.notifyClient(
            context, "VAD cut off is set to medium");
        settingsService.setVoiceCutOffTime(index);
        platformService.setNoteCutoff(7);
        break;
      case 5:
        notificationService.notifyClient(context, "VAD cut off is set to fast");
        settingsService.setVoiceCutOffTime(index);
        platformService.setNoteCutoff(5);
        break;
      case 6:
        notificationService.notifyClient(
            context, "VAD cut off is set to very fast");
        settingsService.setVoiceCutOffTime(index);
        platformService.setNoteCutoff(3);
        break;
    }
    getVADCutOff();
    notifyListeners();
  }

  void getVADCutOff() {
    voiceCutOffTime = settingsService.getVoiceCutOffTime();
  }

  void setVADReactivation(int index) {
    switch (index) {
      case 2:
        notificationService.notifyClient(
            context, "VAD reactivation set to very slow");
        settingsService.setVoiceReactivation(index);
        platformService.setGapLimit(7);
        break;
      case 3:
        notificationService.notifyClient(
            context, "VAD reactivation is set to slow");
        settingsService.setVoiceReactivation(index);
        platformService.setGapLimit(5);
        break;
      case 4:
        notificationService.notifyClient(
            context, "VAD reactivation is set to medium");
        settingsService.setVoiceReactivation(index);
        platformService.setGapLimit(3);
        break;
      case 5:
        notificationService.notifyClient(
            context, "VAD reactivation is set to fast");
        settingsService.setVoiceReactivation(index);
        platformService.setGapLimit(2);
        break;
      case 6:
        notificationService.notifyClient(
            context, "VAD reactivation is set to very fast");
        settingsService.setVoiceReactivation(index);
        platformService.setGapLimit(1);
        break;
    }
    getVADReactivation();
    notifyListeners();
  }

  void getVADReactivation() {
    voiceReactivation = settingsService.getVoiceReactivation();
  }

  void setSpeakProtocolSteps(value) {
    settingsService.setSpeakProtocolSteps(value);
  }

  void setSmartProtocolStepsEnabled(value) {
    settingsService.setSmartProtocolStepsEnabled(value);
  }

  void setVoiceSpeed(int index) {
    switch (index) {
      case 2:
        notificationService.notifyClient(
            context, "Voice speed set to very slow");
        settingsService.setVoiceSpeed("-30");
        break;
      case 3:
        notificationService.notifyClient(context, "Voice speed is set to slow");
        settingsService.setVoiceSpeed("-15");
        break;
      case 4:
        notificationService.notifyClient(
            context, "Voice speed is set to medium");
        settingsService.setVoiceSpeed("+0");
        break;
      case 5:
        notificationService.notifyClient(context, "Voice speed is set to fast");
        settingsService.setVoiceSpeed("+15");
        break;
      case 6:
        notificationService.notifyClient(
            context, "Voice speed is set to very fast");
        settingsService.setVoiceSpeed("+30");
        break;
    }
    getVoiceSpeed();
    notifyListeners();
  }

  void getVoiceSpeed() {
    voiceSpeed = settingsService.getVoiceSpeed();
    voiceSpeedIndex = UiConstants.voiceSpeedEncodings.keys.firstWhere(
        (element) => UiConstants.voiceSpeedEncodings[element] == voiceSpeed);
    notifyListeners();
  }

  void setVoiceInputLanguage(String encoding) {
    settingsService.setVoiceInputLanguage(encoding);
    var luisAppID = LuisAppIDs().languageAppIDs[encoding]!;
    settingsService.setLuisAppID(luisAppID);
    settingsService.saveSettings();
    getVoiceInputLanguage();
  }

  void getVoiceInputLanguage() {
    language = settingsService.getVoiceInputLanguage();
    languageIndex = UiConstants.languageEncodings.keys.firstWhere(
        (element) => UiConstants.languageEncodings[element] == language);
    notifyListeners();
  }

  void setTTSLanguage(String encoding) {
    settingsService.setTTSLanguage(encoding);
    settingsService.saveSettings();
    getTTSLanguage();
  }

  void getTTSLanguage() {
    ttsLanguage = settingsService.getTTSLanguage();
    ttsLanguageIndex = UiConstants.languageEncodings.keys.firstWhere(
        (element) => UiConstants.languageEncodings[element] == ttsLanguage);
    notifyListeners();
  }

  void setSSMLSpeaker(String encoding) {
    settingsService.setSSMLSpeaker(AppConstants.speakers[encoding]!);
    settingsService.saveSettings();
    getTTSProtocolLanguage();
  }

  void setSSMLLanguage(String encoding) {
    settingsService.setSSMLLanguage(encoding);
    settingsService.saveSettings();
    getTTSProtocolLanguage();
  }

  void setTTSSpeaker(String encoding) {
    settingsService.setTTSSpeaker(AppConstants.speakers[encoding]!);
    settingsService.saveSettings();
  }

  void getTTSProtocolLanguage() {
    ttsProtocolLanguage = settingsService.getSSMLLanguage();
    ttsProtocolLanguageIndex = UiConstants.languageEncodings.keys.firstWhere(
        (element) =>
            UiConstants.languageEncodings[element] == ttsProtocolLanguage);
    notifyListeners();
  }

  void setWakeword(String encoding) {
    settingsService.setWakeword(encoding);
    settingsService.saveSettings();

    wakeword = settingsService.getWakeword();
    wakewordIndex = UiConstants.wakewordEncodings.keys.firstWhere(
        (element) => UiConstants.wakewordEncodings[element] == wakeword);
    notifyListeners();
  }

  void getWakeword() {
    wakeword = settingsService.getWakeword();
    wakewordIndex = UiConstants.wakewordEncodings.keys.firstWhere(
        (element) => UiConstants.wakewordEncodings[element] == wakeword);
    notifyListeners();
  }

  void setTranslationLanguage(String encoding) {
    settingsService.setTranslationLanguage(encoding);
    settingsService.saveSettings();
    notificationService.notifyClient(
        context, "Translation language set to ${encoding}");

    translationLanguage = settingsService.getTranslationLanguage();
    translationIndex = UiConstants.languageEncodingsTranslation.keys.firstWhere(
        (element) =>
            UiConstants.languageEncodingsTranslation[element] ==
            translationLanguage);
    notifyListeners();
  }

  void getTranslationLanguage() {
    translationLanguage = settingsService.getTranslationLanguage();
    translationIndex = UiConstants.languageEncodingsTranslation.keys.firstWhere(
        (element) =>
            UiConstants.languageEncodingsTranslation[element] ==
            translationLanguage);
    notifyListeners();
  }

  void setSelectedIndex(int index) {
    print("[HOME CONTROLLER] Selected index: $index");
    setAppBarTitle(index);
    this.selectedIndex = index;
    notifyListeners();
  }

  void setImgUrl() {
    var api = settingsService.getAPI();
    switch (api) {
      case ('Google'):
        imgUrl = "assets/images/connection_logos/drive.png";
        break;
      case ('ElabJournal'):
        imgUrl = "assets/images/connection_logos/elab.jpg";
        break;
      case ('RSpace'):
        imgUrl = "assets/images/connection_logos/rspace.png";
        break;
    }
  }

  void setAppBarTitle(int index) {
    switch (index) {
      case 0:
        appbarTitle = "My experiments";
        break;
      case 1:
        appbarTitle = "Settings";
        break;
      case 2:
        appbarTitle = "Profile";
        break;
    }
  }

  void setSilenceWindow(double val) {
    print("[Flutter] Silence Slider $val");
    platformService.setSilenceWindow(val);
  }

  void setLowPass(double val) {
    print("[Flutter] Low Pass $val");
    platformService.setLowPass(val * 0.01);
  }

  Future<void> setQueryParameters(Map<dynamic, String> params) async {
    filterLoadingState = LoadingState.waiting;
    notifyListeners();

    try {
      await notebookAPI.setQueryParameters(params);
      filterLoadingState = LoadingState.done;
    } catch (e) {
      filterLoadingState = LoadingState.error;
      print("Error setting query parameters: $e");
    } finally {
      notifyListeners();
    }
  }

  void setDarkMode(bool darkMode) {
    //Get.changeTheme(!darkMode ? appMainTheme : appDarkTheme);
    settingsService.setDarkMode(darkMode);
  }

  void getExperiments(String? query) async {
    loadingExperimentsForNewPage = true;
    loadingState = LoadingState.waiting;
    try {
      finalExperimentCollection = query == null
          ? await notebookAPI.getAll()
          : await notebookAPI.searchAllExperiments(query);
      if ((finalExperimentCollection.data.length) > 0) {
        print(
            "[HOME CONTROLLER] Experiment API has formulated experiments. Loading State: done");
        if (finalExperimentCollection.data.length <
            currentExperimentCollectionLength + 10) {
          hasMoreExperiments = false;
        }
        loadingState = LoadingState.done;
      } else {
        print(
            "[HOME CONTROLLER] Experiment API returned no data object. Loading State: empty");
        loadingState = LoadingState.empty;
      }
    } on NoInternetException catch (e) {
      loadingState = LoadingState.noInternet;
      notificationService.notifyClientError(context, e.message);
    } on ELNSessionExpired catch (e) {
      notificationService.notifyClientError(context, e.message);
      logoutFromELN();
    } on ELNRequestSyntax catch (e) {
      loadingState = LoadingState.error;
      ErrorConfig.errorMessage = " ${e.message} : ${e.urlRequest}";
      disposeAndRouteTo(Routes.ELN);
    } on Exception catch (e) {
      print("Error during Experiment Collection retrieval. $e");
      loadingState = LoadingState.error;
      ErrorConfig.errorMessage = e.toString();
    } finally {
      loadingExperimentsForNewPage = false;
      print("[Home Controller] UPDATING..");
      notifyListeners();
    }
  }

  void resetPageData() {
    currentExperimentCollectionLength = 0;
    hasMoreExperiments = true;
    notebookAPI.resetPageData();
    notifyListeners();
  }

  void refreshPageData() {
    notebookAPI.refreshPageData();
    notifyListeners();
  }

  void incrementCurrentPage() {
    currentExperimentCollectionLength = finalExperimentCollection.data.length;
    debugPrint("Incrementing Page...");
    notebookAPI.incrementCurrentPage();
  }

  void filterExperiments() async {
    // If the user types in 3 characters, start filtering
    //if(filter.length > 2){
    // Go over each experiment and compare the name with the filter. If its a match add it to the list
    finalExperimentCollection.data.forEach((experimentModel) {
      if (!experimentModel.name.toLowerCase().contains(filter.toLowerCase())) {
        experimentModel.visible = false;
      } else {
        experimentModel.visible = true;
      }
    });
    notifyListeners();
    //}
  }

  onExperimentTap(ExperimentModel experimentModel) async {
    // CHECK FOR VPN
    bool isVpnConnected = await VpnConnectionDetector.isVpnActive();
    // if(isVpnConnected){
    //   notificationService.notifyClientError(context, "You seem to be using a VPN. Please turn it off before you continue");
    //   return;
    // } else{
    //   debugPrint("No vpn connected, continuing");
    // }
    loadingState = LoadingState.waiting;
    notifyListeners();
    resetPageData();
    experimentModel.removeProtocols();
    try {
      List<ProtocolModel> protocols =
          await notebookAPI.getProtocols(experimentModel);
      experimentModel.addProtocols(protocols);
      loadingState = LoadingState.done;
      notifyListeners();
      print("Routing to Experiments");
      Navigator.restorablePushNamedAndRemoveUntil(
          context, Routes.EXPERIMENT, (route) => false,
          arguments: experimentModel.toJson());
      return;
    } catch (e) {
      if (e is ELNProtocolException) {
        ErrorConfig.errorMessage = e.message;
      } else {
        ErrorConfig.errorMessage = e.toString();
      }
      loadingState = LoadingState.error;
      notifyListeners();
      return;
    }
  }

  setBluetoothToggle(bool val) async {
    bluetoothToggleStatus = val;
    notifyListeners();
  }

  setBluetoothProfile(int val) async {
    switch (val) {
      case 2:
        settingsService.setBluetoothProfile("Normal");
        platformService.setBTProfile("Normal");
        break;
      case 3:
        settingsService.setBluetoothProfile("Communication");
        platformService.setBTProfile("Communication");

        break;
      case 4:
        settingsService.setBluetoothProfile("Voice Recognition");
        platformService.setBTProfile("Voice Recognition");

        break;
      case 5:
        settingsService.setBluetoothProfile("Voice Call");
        platformService.setBTProfile("Voice Call");
        break;
      case 6:
        settingsService.setBluetoothProfile("Default");
        platformService.setBTProfile("Default");

        break;
      case 7:
        settingsService.setBluetoothProfile("Unprocessed");
        platformService.setBTProfile("Unprocessed");

        break;
    }
    getBluetoothProfile();
    notifyListeners();
  }

  void getBluetoothProfile() {
    bluetoothProfile = settingsService.getBluetoothProfile();
    bluetoothProfileIndex = UiConstants.bluetoothProfiles.keys.firstWhere(
        (element) =>
            UiConstants.bluetoothProfiles[element] == bluetoothProfile);
    notifyListeners();
  }

  Future<bool> isBluetoothHeadsetConected() {
    return bluetoothChannel.invokeMethod("isBluetoothHeadsetConnected")
        as Future<bool>;
  }

  logoutFromAscenscia() async {
    settingsService.resetAscensciaCredentials();
    logoutFromELN();
    disposeAndRouteTo(Routes.ELEMENTALOGIN);
  }

  logoutFromELN() async {
    settingsService.resetELNCredentials();
    try {
      notebookAPI.dispose();
    } catch (e) {
      print('ERROR IN DISPOSAL: $e');
    }
  }

  disposeAndRouteTo(String route) async {
    finalExperimentCollection = ExperimentCollection.fromExperimentList([]);
    Navigator.restorablePushNamedAndRemoveUntil(
        context, route, (route) => false);
  }
}
