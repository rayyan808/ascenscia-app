import 'dart:async';
import 'dart:io';

import 'package:ascenscia/app/app_constants.dart';
import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/app_errors.dart';
import 'package:ascenscia/app/app_theme.dart';
import 'package:ascenscia/app/data/api/notebook_api.dart';
import 'package:ascenscia/app/data/models/experiment_collection.dart';
import 'package:ascenscia/app/data/models/experiment_model.dart';
import 'package:ascenscia/app/data/models/protocol_model.dart';
import 'package:ascenscia/app/interfaces/managed_state.dart';
import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/modules/home/states/controller_state.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/services/elementa_service.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/platform_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

import '/app/app_config.dart';

class HomeController extends GetxController implements ManagedState {
  static const bluetoothChannel =
      const MethodChannel('ascenscia.api/bluetooth');
  NotebookAPI notebookAPI = Get.find<NotebookAPI>();
  NotificationService notificationService = Get.find<NotificationService>();
  HomeControllerState state = HomeControllerState();
  String version = "";
  String buildNumber = "";
  String currentAPI = "";

  bool deviceSupported = true;
  bool isAdapterReady = false;
  bool isHeadsetReady = false;
  bool bluetoothAvailable = false;
  String appbarTitle = "My experiments";
  String imgUrl = "";

  SettingsService settingsService = Get.find();
  PlatformService platformService = Get.find();
  ElementaService elementaService = Get.find();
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
  bool loadingExperimentsForNewPage = false;
  bool bluetoothToggleStatus = false;
  bool lockStudy = true;
  late StreamSubscription<InternetStatus> listener;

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

  // FILTERING (ELAB AND SCINOTE ONLY)
  String dropDownLayerOne = "";
  String dropDownLayerTwo = "";
  String dropDownLayerThree = "";

/*This function handles the Callback between Native Code and Dart  */
  Future<dynamic> bluetoothMethodCallHandler(MethodCall methodCall) async {
    switch (methodCall.method) {
      case "status":
        handleStatusChange(methodCall.arguments);
        break;
      case "setToggleValue":
        bluetoothToggleStatus = methodCall.arguments;
        setBluetoothToggle(bluetoothToggleStatus);
        update();
        break;
      case "bluetoothEnabled":
        print("BT Hardware set to ${methodCall.arguments}!");
        bluetoothAvailable = methodCall.arguments;
        break;
      default:
        print("Recieved undefined Method Call at Bluetooth Service.");
        break;
    }
    update();
  }

  @override
  void onClose() async {
    super.onClose();
    await listener.cancel();
  }

  @override
  void onInit() async {
    currentAPI = settingsService.getAPI();
    /*================== Internet Listener Stream =============================*/
    listener =
        InternetConnection().onStatusChange.listen((InternetStatus status) {
      switch (status) {
        case InternetStatus.connected:
          if (loadingState == LoadingState.noInternet)
            notificationService.notifyClientSuccess("Internet connected!");
          loadingState = LoadingState.done;
          break;
        case InternetStatus.disconnected:
          loadingState = LoadingState.noInternet;
          notificationService.notifyClientError("Internet failed.");
          break;
      }
    });
    /*===============================================*/

    platformService.latchHomeController(this);
    await platformService.lifecycle();
    super.onInit();
  }

  void handleStatusChange(String value) {
    switch (value) {
      case "CONNECTED":
        notificationService.notifyClientSuccess("BT connected!");
        setBluetoothToggle(true);
        bluetoothAvailable = true;
        break;
      case "DISCONNECTED":
        notificationService.notifyClientNegative("Bluetooth was switched off.");
        setBluetoothToggle(false);
        break;
      case "CONNECTING":
        notificationService.notifyClient("BT Connecting..");
        bluetoothAvailable = false; //Don't let user interact during connection
        break;
      case "ERROR":
        notificationService.notifyClientError("BT ERROR");
        setBluetoothToggle(false);
        bluetoothAvailable = false;
        break;
      case "UNSUPPORTED":
        notificationService
            .notifyClientError("Your OS does not support BT Recording");
        bluetoothAvailable = false;
        setBluetoothToggle(false);
        break;
      case "UNDISCOVERED":
        notificationService
            .notifyClientNegative("No suitable BT Device found. Re-connect.");
        break;
    }
    update();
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

  @override
  void onReady() async {
    setupEnvironment();
    super.onReady();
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
    getExperiments(null);
  }

  void getSettings() async {
    language = settingsService.getVoiceInputLanguage();
    languageIndex = UiConstants.languageEncodings.keys.firstWhere(
        (element) => UiConstants.languageEncodings[element] == language);
    ttsLanguage = settingsService.getTTSLanguage();
    ttsLanguageIndex = UiConstants.languageEncodings.keys.firstWhere(
        (element) => UiConstants.languageEncodings[element] == ttsLanguage);
    ttsProtocolLanguage = settingsService.getSSMLLanguage();
    ttsProtocolLanguageIndex = UiConstants.languageEncodings.keys.firstWhere(
        (element) =>
            UiConstants.languageEncodings[element] == ttsProtocolLanguage);
    translationLanguage = settingsService.getTranslationLanguage();
    translationIndex = UiConstants.languageEncodingsTranslation.keys.firstWhere(
        (element) =>
            UiConstants.languageEncodingsTranslation[element] ==
            translationLanguage);
    wakeword = settingsService.getWakeword();
    wakewordIndex = UiConstants.wakewordEncodings.keys.firstWhere(
        (element) => UiConstants.wakewordEncodings[element] == wakeword);

    voiceSpeed = settingsService.getVoiceSpeed();
    voiceSpeedIndex = UiConstants.voiceSpeedEncodings.keys.firstWhere(
        (element) => UiConstants.voiceSpeedEncodings[element] == voiceSpeed);

    voiceSensitivity = settingsService.getVoiceSensitivity();
    voiceSensitivityIndex =
        UiConstants.voiceSensitivityEncodings.keys.firstWhere((element) {
      return UiConstants.voiceSensitivityEncodings[element] == voiceSensitivity;
    });

    voiceCutOffTime = settingsService.getVoiceCutOffTime();
    voiceReactivation = settingsService.getVoiceReactivation();

    bluetoothProfile = settingsService.getBluetoothProfile();
    bluetoothProfileIndex = UiConstants.bluetoothProfiles.keys.firstWhere(
        (element) =>
            UiConstants.bluetoothProfiles[element] == bluetoothProfile);
  }

  void setVADSensitivity(int index) {
    switch (index) {
      case 2:
        notificationService.notifyClient("VAD set to very strict");
        settingsService.setVoiceSensitivity("veryAggressive");
        platformService.setVADAggressiveness("veryAggressive");
        break;
      case 3:
        notificationService.notifyClient("VAD set to strict");
        settingsService.setVoiceSensitivity("aggressive");
        platformService.setVADAggressiveness("aggressive");
        break;
      case 4:
        notificationService.notifyClient("VAD set to sensitive");
        settingsService.setVoiceSensitivity("lowBitRate");
        platformService.setVADAggressiveness("lowBitRate");
        break;
      case 5:
        notificationService.notifyClient("VAD set to very sensitive");
        settingsService.setVoiceSensitivity("quality");
        platformService.setVADAggressiveness("quality");
        break;
    }
  }

  void setVADCutOff(int index) {
    switch (index) {
      case 2:
        notificationService.notifyClient("VAD cut off set to very slow");
        settingsService.setVoiceCutOffTime(index);
        platformService.setNoteCutoff(11);
        break;
      case 3:
        notificationService.notifyClient("VAD cut off is set to slow");
        settingsService.setVoiceCutOffTime(index);
        platformService.setNoteCutoff(9);
        break;
      case 4:
        notificationService.notifyClient("VAD cut off is set to medium");
        settingsService.setVoiceCutOffTime(index);
        platformService.setNoteCutoff(7);
        break;
      case 5:
        notificationService.notifyClient("VAD cut off is set to fast");
        settingsService.setVoiceCutOffTime(index);
        platformService.setNoteCutoff(5);
        break;
      case 6:
        notificationService.notifyClient("VAD cut off is set to very fast");
        settingsService.setVoiceCutOffTime(index);
        platformService.setNoteCutoff(3);
        break;
    }
  }

  void setVADReactivation(int index) {
    switch (index) {
      case 2:
        notificationService.notifyClient("VAD reactivation set to very slow");
        settingsService.setVoiceReactivation(index);
        platformService.setGapLimit(7);
        break;
      case 3:
        notificationService.notifyClient("VAD reactivation is set to slow");
        settingsService.setVoiceReactivation(index);
        platformService.setGapLimit(5);
        break;
      case 4:
        notificationService.notifyClient("VAD reactivation is set to medium");
        settingsService.setVoiceReactivation(index);
        platformService.setGapLimit(3);
        break;
      case 5:
        notificationService.notifyClient("VAD reactivation is set to fast");
        settingsService.setVoiceReactivation(index);
        platformService.setGapLimit(2);
        break;
      case 6:
        notificationService
            .notifyClient("VAD reactivation is set to very fast");
        settingsService.setVoiceReactivation(index);
        platformService.setGapLimit(1);
        break;
    }
  }

  void setVoiceSpeed(int index) {
    switch (index) {
      case 2:
        notificationService.notifyClient("Voice speed set to very slow");
        settingsService.setVoiceSpeed("-30");
        break;
      case 3:
        notificationService.notifyClient("Voice speed is set to slow");
        settingsService.setVoiceSpeed("-15");
        break;
      case 4:
        notificationService.notifyClient("Voice speed is set to medium");
        settingsService.setVoiceSpeed("+0");
        break;
      case 5:
        notificationService.notifyClient("Voice speed is set to fast");
        settingsService.setVoiceSpeed("+15");
        break;
      case 6:
        notificationService.notifyClient("Voice speed is set to very fast");
        settingsService.setVoiceSpeed("+30");
        break;
    }
  }

  void setVoiceInputLanguage(String encoding) {
    settingsService.setVoiceInputLanguage(encoding);
    var luisAppID = LuisAppIDs().languageAppIDs[encoding]!;
    settingsService.setLuisAppID(luisAppID);
    settingsService.saveSettings();
  }

  void setTTSLanguage(String encoding) {
    settingsService.setTTSLanguage(encoding);
    settingsService.saveSettings();
  }

  void setSSMLSpeaker(String encoding) {
    settingsService.setSSMLSpeaker(AppConstants.speakers[encoding]!);
    settingsService.saveSettings();
  }

  void setSSMLLanguage(String encoding) {
    settingsService.setSSMLLanguage(encoding);
    settingsService.saveSettings();
  }

  void setTTSSpeaker(String encoding) {
    settingsService.setTTSSpeaker(AppConstants.speakers[encoding]!);
    settingsService.saveSettings();
  }

  void setWakeword(String encoding) {
    settingsService.setWakeword(encoding);
    settingsService.saveSettings();
  }

  void setTranslationLanguage(String encoding) {
    settingsService.setTranslationLanguage(encoding);
    settingsService.saveSettings();
    notificationService.notifyClient("Translation language set to ${encoding}");
  }

  void setSelectedIndex(int index) {
    print("[HOME CONTROLLER] Selected index: $index");
    setAppBarTitle(index);
    this.selectedIndex = index;
    update();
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
    await notebookAPI.setQueryParameters(params);
  }

  void setDarkMode(bool darkMode) {
    Get.changeTheme(!darkMode ? appMainTheme : appDarkTheme);
    settingsService.setDarkMode(darkMode);
  }

  void getExperiments(String? query) async {
    loadingExperimentsForNewPage = true;
    loadingState = LoadingState.waiting;
    try {
      if (await InternetConnection().hasInternetAccess == false)
        throw NoInternetException();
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
      notificationService.notifyClientError(e.message);
    } on ELNSessionExpired catch (e) {
      notificationService.notifyClientError(e.message);
      logoutFromELN();
    } on ELNRequestSyntax catch (e) {
      loadingState = LoadingState.error;
      ErrorConfig.errorMessage = " ${e.message} : ${e.urlRequest}";
      disposeAndRouteTo(Routes.ELNSELECTION);
    } on Exception catch (e) {
      print("Error during Experiment Collection retrieval. $e");
      loadingState = LoadingState.error;
      ErrorConfig.errorMessage = e.toString();
    } finally {
      loadingExperimentsForNewPage = false;
      print("[Home Controller] UPDATING..");
      update();
    }
  }

  void resetPageData() {
    currentExperimentCollectionLength = 0;
    hasMoreExperiments = true;
    notebookAPI.resetPageData();
    update();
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
      if (!experimentModel.name.toLowerCase().contains(filter)) {
        experimentModel.visible = false;
      } else {
        experimentModel.visible = true;
      }
    });
    update();
    //}
  }

  onExperimentTap(ExperimentModel experimentModel) async {
    loadingState = LoadingState.waiting;
    state.experimentModel = experimentModel;
    update();
    resetPageData();
    experimentModel.removeProtocols();
    try {
      List<ProtocolModel> protocols =
          await notebookAPI.getProtocols(experimentModel);
      experimentModel.addProtocols(protocols);
      loadingState = LoadingState.done;
      update();

      await Get.delete<ExperimentController>();
      Get.lazyPut<ExperimentController>(() => ExperimentController(),
          fenix: true);
      var experimentController = Get.find<ExperimentController>();
      experimentController.initialize(this.state.experimentModel!, false);
      Get.offAndToNamed(Routes.EXPERIMENT);
      return;
    } catch (e) {
      if (e is ELNProtocolException) {
        ErrorConfig.errorMessage = e.message;
      } else {
        ErrorConfig.errorMessage = e.toString();
      }
      loadingState = LoadingState.error;
      update();
      return;
    }
  }

  setBluetoothToggle(bool val) async {
    bluetoothToggleStatus = val;
    update();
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
    ;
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
      await Get.delete<NetworkService>();

      await Get.delete<ExperimentController>();
      notebookAPI.dispose();
    } catch (e) {
      print('ERROR IN DISPOSAL: $e');
    }
  }

  disposeAndRouteTo(String route) async {
    finalExperimentCollection = ExperimentCollection.fromExperimentList([]);
    await Get.delete<HomeController>();
    await Get.offAndToNamed(route);
  }

  @override
  Future<HomeControllerState?> loadState() async {
    print("[Home Controller] Loading State..");
    final box = GetStorage();
    Map<String, dynamic> stateJSON =
        box.read(AppConstants.homeControllerState) ?? {"experimentModel": null};
    if (stateJSON['experimentModel'] == null) {
      return null;
    }
    this.state = HomeControllerState.fromJson(stateJSON);

    print('[Home Controller] Protocols loaded from storage: ${stateJSON}..');
    // loadingState = LoadingState.waiting;
    //  update();
    List<ProtocolModel> protocols =
        await notebookAPI.getProtocols(state.experimentModel!);
    state.experimentModel!.addProtocols(protocols);
    //loadingState = LoadingState.done;
    //update();
    print(this.state.experimentModel!.toJson());
    return this.state;
  }

  @override
  void saveState() {
    final box = GetStorage();
    box.write(AppConstants.homeControllerState, this.state.toJson());
  }
}
