import 'dart:async';
import 'dart:io';

import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/app_errors.dart';
import 'package:ascenscia/app/app_theme.dart';
import 'package:ascenscia/app/data/api/notebook_api.dart';
import 'package:ascenscia/app/data/models/experiment_collection.dart';
import 'package:ascenscia/app/data/models/experiment_model.dart';
import 'package:ascenscia/app/data/models/protocol_model.dart';
import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/services/bluetooth_service.dart';
import 'package:ascenscia/app/services/elementa_service.dart';
import 'package:ascenscia/app/services/google_service.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/platform_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_settings_screens/flutter_settings_screens.dart';
import 'package:get/get.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

import '/app/app_config.dart';

class HomeController extends GetxController {
  static const bluetoothChannel = const MethodChannel('elementa.api/bluetooth');
  NotificationService notificationService = Get.find();

  String version = "";
  String buildNumber = "";

  bool deviceSupported = true;
  bool isAdapterReady = false;
  bool isHeadsetReady = false;
  bool bluetoothAvailable = false;
  String appbarTitle = "My experiments";
  String imgUrl = "";

  SettingsService settingsService = Get.find();
  BluetoothService bluetoothService = Get.find();
  PlatformService platformService = Get.find();
  ElementaService elementaService = Get.find();
  NotebookAPI notebookAPI = Get.find<NotebookAPI>();
  ExperimentCollection finalExperimentCollection =
      ExperimentCollection.fromExperimentList([]);

  int selectedIndex = 1;
  int languageIndex = 2;
  int ttsLanguageIndex = 2;
  int ttsProtocolLanguageIndex = 2;
  int translationIndex = 3;
  int voiceSpeedIndex = 4;
  int wakewordIndex = 2;
  int currentExperimentCollectionLength = 0;
  bool hasMoreExperiments = true;

  LoadingState loadingState = LoadingState.waiting;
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
  bool bluetoothManagerBooted = false;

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
        debugPrint("BT Hardware set to ${methodCall.arguments}!");
        bluetoothAvailable = methodCall.arguments;
        break;
      default:
        debugPrint("Recieved undefined Method Call at Bluetooth Service.");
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
    super.onInit();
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
      update();
    });
    /*===============================================*/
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
    super.onReady();
    print(
        "Home Controller Ready with Experiment API notebook: ${notebookAPI.notebookInterface.toString()}");
    setupEnvironment();
  }

  void setupEnvironment() async {
    elementaService.createEvent("enter_home", {});
    Settings.setValue('key-bt-connect', false);
    bluetoothChannel.setMethodCallHandler(bluetoothMethodCallHandler);
    AppConfig.researchField = settingsService.getResearchField();
    getSettings();
    setImgUrl();
    getExperiments();
    if (Platform.isAndroid && !bluetoothManagerBooted) {
      bluetoothAvailable = await platformService.startBluetoothManager();
      bluetoothManagerBooted = true;
    }
  }

  void getSettings() async {
    language = settingsService.getLanguage();
    languageIndex = UiConstants.languageEncodings.keys.firstWhere(
        (element) => UiConstants.languageEncodings[element] == language);
    ttsLanguage = settingsService.getTTSLanguage();
    ttsLanguageIndex = UiConstants.languageEncodings.keys.firstWhere(
        (element) => UiConstants.languageEncodings[element] == ttsLanguage);
    ttsProtocolLanguage = settingsService.getProtocolTTSLanguage();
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
  }

  void setVADSensitivity(int index) {
    switch (index) {
      case 2:
        notificationService.notifyClient("VAD set to very strict");
        platformService.setVADAggressiveness("veryAggressive");
        break;
      case 3:
        notificationService.notifyClient("VAD set to strict");
        platformService.setVADAggressiveness("aggressive");
        break;
      case 4:
        notificationService.notifyClient("VAD set to sensitive");
        platformService.setVADAggressiveness("lowBitRate");
        break;
      case 5:
        notificationService.notifyClient("VAD set to very sensitive");
        platformService.setVADAggressiveness("quality");
        break;
    }
  }

  void setVADCutOff(int index) {
    switch (index) {
      case 2:
        notificationService.notifyClient("VAD cut off set to very slow");
        platformService.setNoteCutoff(11);
        break;
      case 3:
        notificationService.notifyClient("VAD cut off is set to slow");
        platformService.setNoteCutoff(9);
        break;
      case 4:
        notificationService.notifyClient("VAD cut off is set to medium");
        platformService.setNoteCutoff(7);
        break;
      case 5:
        notificationService.notifyClient("VAD cut off is set to fast");
        platformService.setNoteCutoff(5);
        break;
      case 6:
        notificationService.notifyClient("VAD cut off is set to very fast");
        platformService.setNoteCutoff(3);
        break;
    }
  }

  void setVADReactivation(int index) {
    switch (index) {
      case 2:
        notificationService.notifyClient("VAD reactivation set to very slow");
        platformService.setGapLimit(7);
        break;
      case 3:
        notificationService.notifyClient("VAD reactivation is set to slow");
        platformService.setGapLimit(5);
        break;
      case 4:
        notificationService.notifyClient("VAD reactivation is set to medium");
        platformService.setGapLimit(3);
        break;
      case 5:
        notificationService.notifyClient("VAD reactivation is set to fast");
        platformService.setGapLimit(2);
        break;
      case 6:
        notificationService
            .notifyClient("VAD reactivation is set to very fast");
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
        notificationService
            .notifyClient("Voice speed reactivation is set to very fast");
        settingsService.setVoiceSpeed("+30");
        break;
    }
  }

  void setLanguage(String encoding) {
    settingsService.setLanguage(encoding);
    settingsService.saveSettings();
  }

  void setTTSLanguage(String encoding) {
    settingsService.setTTSLanguage(encoding);
    settingsService.saveSettings();
  }

  void setProtocolTTSLanguage(String encoding) {
    settingsService.setProtocolTTSLanguage(encoding);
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
    debugPrint("[HOME CONTROLLER] Selected index: $index");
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
        appbarTitle = "Settings";
        break;
      case 1:
        appbarTitle = "My experiments";
        break;
      case 2:
        appbarTitle = "Profile";
        break;
    }
  }

  void setSilenceWindow(double val) {
    debugPrint("[Flutter] Silence Slider $val");
    platformService.setSilenceWindow(val);
  }

  void setLowPass(double val) {
    debugPrint("[Flutter] Low Pass $val");
    platformService.setLowPass(val * 0.01);
  }

  void setQueryParameters(Map<dynamic, String> params) {
    notebookAPI.setQueryParameters(params);
    update();
  }

  void setDarkMode(bool darkMode) {
    Get.changeTheme(!darkMode ? appMainTheme : appDarkTheme);
    settingsService.setDarkMode(darkMode);
  }

  void getExperiments() async {
    loadingExperimentsForNewPage = true;
    loadingState = LoadingState.waiting;
    //update();
    //Check for valid internet connection

    try {
      if (await InternetConnection().hasInternetAccess == false)
        throw NoInternetException();
      Future<ExperimentCollection> experimentCollection =
          notebookAPI.getAll(loadingState);
      finalExperimentCollection = await experimentCollection;
      experimentCollection.then((collection) => {
            //finalExperimentCollection = collection,
            if ((collection.data.length) > 0)
              {
                print(
                    "[HOME CONTROLLER] Experiment API has formulated experiments. Loading State: done"),
                if (collection.data.length <
                    currentExperimentCollectionLength + 20)
                  {
                    hasMoreExperiments = false,
                  },
                loadingState = LoadingState.done
              }
            else
              {
                print(
                    "[HOME CONTROLLER] Experiment API returned no data object. Loading State: empty"),
                loadingState = LoadingState.empty,
              }
          });
    } on NoInternetException catch (e) {
      loadingState = LoadingState.noInternet;
      notificationService.notifyClientError(e.message);
      print("NO INTERNET EXCEPTION CAUGHT");
    } on ELNSessionExpired catch (e) {
      notificationService.notifyClientError(e.message);
      logoutFromELN();
    } on ELNRequestSyntax catch (e) {
      loadingState = LoadingState.error;
      ErrorConfig.errorMessage = " ${e.message} : ${e.urlRequest}";
    } on Exception catch (e) {
      debugPrint("Error during Experiment Collection retrieval. $e");
      loadingState = LoadingState.error;
      ErrorConfig.errorMessage = e.toString();
    } finally {
      loadingExperimentsForNewPage = false;
      debugPrint("UPDATING..");
      update();
    }
  }

  void resetPageData() {
    currentExperimentCollectionLength = 0;
    hasMoreExperiments = true;
    notebookAPI.resetPageData();
    getExperiments();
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
      //print(value['name']);
      if (!experimentModel.name.toLowerCase().contains(filter)) {
        experimentModel.visible = false;
      } else {
        experimentModel.visible = true;
      }
    });
    update();
    //}
  }

  void searchExperiments(String query) async {
    finalExperimentCollection = ExperimentCollection.fromExperimentList([]);
    currentExperimentCollectionLength = 0;
    hasMoreExperiments = true;
    update();
    loadingState = LoadingState.waiting;
    if (await InternetConnection().hasInternetAccess == false)
      throw NoInternetException();
    try {
      Future<ExperimentCollection> experimentCollection =
          notebookAPI.searchAllExperiments(loadingState, query);
      finalExperimentCollection = await experimentCollection;
      experimentCollection.then((collection) => {
            finalExperimentCollection = collection,
            if ((collection.data.length) > 0)
              {
                print(
                    "[HOME CONTROLLER] Experiment API has formulated experiments. Loading State: done"),
                loadingState = LoadingState.done,
                hasMoreExperiments = false
              }
            else
              {
                print(
                    "[HOME CONTROLLER] Experiment API returned no data object. Loading State: empty"),
                loadingState = LoadingState.empty,
              }
          });
    } catch (e) {
      debugPrint("Error during Experiment Collection retrieval. $e");
      loadingState = LoadingState.error;
      ErrorConfig.errorMessage = e.toString();
    } finally {
      debugPrint("UPDATING..");
      update();
    }
  }

  onExperimentTap(ExperimentModel experimentModel) async {
    loadingState = LoadingState.waiting;
    update();
    bool safeContinue = false;
    resetPageData();
    experimentModel.protocols = [];
    try {
      List<ProtocolModel> protocols =
          await notebookAPI.notebookInterface!.getProtocols(experimentModel);
      var multiProtocol = experimentModel.protocols.length > 0;
      if (protocols[0].descriptions.length == 0) {
        //Empty/Bad Syntax
        // loadingState = LoadingState
        //     .error; //@TODO: LIRRY convert this away from error into no protocols logo like in samples page
        // ErrorConfig.errorMessage = "No Protocols found";
        // update();
        return;
      } else {
        debugPrint("MULTI PROTOCOL IS $multiProtocol");
        loadingState = LoadingState.done;
        update();
        protocols.forEach((protocol) {
          experimentModel.addProtocol(protocol);
        });
        Get.delete<ExperimentController>().whenComplete(() =>
            Get.offAndToNamed(Routes.PROTOCOLS, arguments: experimentModel));
        return;
      }
    } catch (e) {
      loadingState = LoadingState.error;
      debugPrint('THERE WAS AN ERROR!');
      ErrorConfig.errorMessage = e.toString();
      update();
      return;
    }
    //await protocolApi.getAll(experimentModel);
  }

  setBluetoothToggle(bool val) async {
    bluetoothToggleStatus = val;
    await Settings.setValue<bool>('key-bt-connect', val);
    update();
  }

  setBluetoothProfile(String val) async {
    platformService.setBTProfile(val);
  }

  Future<bool> isBluetoothHeadsetConected() {
    return bluetoothChannel.invokeMethod("isBluetoothHeadsetConnected")
        as Future<bool>;
  }

  tutorial() async {
    selectedIndex = 1;
    Get.offAndToNamed(Routes.TUTORIAL);
  }

  logoutFromELN() async {
    debugPrint("Logging out of ELN..");
    if (settingsService.getAPI() == "Google") {
      var googleService = Get.find<GoogleService>();
      await googleService.signOut();
      await Get.delete<GoogleService>();
    }
    await Get.delete<NetworkService>();
    Get.delete<ExperimentController>();
    settingsService.setCredentials("empty", "empty", "empty");
    settingsService.unmakeAdmin();
    try {
      notebookAPI.dispose();
    } catch (e) {
      debugPrint('ERROR IN DISPOSAL: $e');
    }
    await Get.delete<NotebookAPI>();
    Get.offAndToNamed(Routes.ELN);
    Get.delete<HomeController>();
  }

  logoutFromElementa() async {
    settingsService.setElementaToken("");
    settingsService.setElementaUsername("");
    settingsService.setElementaRefreshToken("");
    settingsService.setElementaOrganization("");
    await settingsService.saveCredentials();
    Get.offAndToNamed(Routes.ELEMENTALOGIN);
    Get.delete<HomeController>();
  }
}
