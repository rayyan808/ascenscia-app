import 'dart:io';

import 'package:ascenscia/app/app_constants.dart';
import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/modules/home/controllers/home_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'dart:io' as io;

import 'package:get_storage/get_storage.dart';
import 'package:googleapis/analytics/v3.dart';

class PlatformService extends GetxService {
  static const platformChannel = const MethodChannel('ascenscia.api/platform');
  final box = GetStorage();
  HomeController? homeController;
  ExperimentController? experimentController;
  void onReady() {
    super.onReady();
  }

  @override
  void onInit() {
    super.onInit();
    platformChannel.setMethodCallHandler(platformMethodCallHandler);
  }

  void latchHomeController(HomeController controller) {
    this.homeController = controller;
  }

  void latchExperimentController(ExperimentController controller) {
    this.experimentController = controller;
  }

  Future<dynamic> platformMethodCallHandler(MethodCall methodCall) async {
    switch (methodCall.method) {
      case "OS_LIFECYCLE_STOP":
        print("[Platform Service] OS Process STOPPED");
        saveManagedStates();
        break;
      case "OS_LIFECYCLE_START":
        print("[Platform Service] OS Process STARTED");
        break;
      case "OS_LIFECYCLE_DESTROYED":
        print("[Platform Service] OS Process Destroyed");
        saveManagedStates();
        break;
      case "OS_LIFECYCLE_CREATED":
        lifecycle(); //Realistically, this endpoint is never called because the Service is created much later
    }
  }

  void lifecycle() {
    print("[Platform Service] App Process Created");
    var improperExitState = getExitState();
    print(
        "[Platform Service] App Process Created...Checking previous Exit State: $improperExitState");
    if (improperExitState) {
      print("[Platform Service] App Exited with Improper Exit State...");
      Get.put(ExperimentController()).loadState();
      homeController?.loadState();
    }
  }

  void saveManagedStates() {
    box.write(AppConstants.improperExitState, true);
    homeController?.saveState();
    experimentController?.saveState();
  }

  bool getExitState() {
    return box.read(AppConstants.improperExitState) ?? false;
  }

  Future<bool> startService() async {
    debugPrint("Starting Android Service..");
    return await platformChannel.invokeMethod("startService");
  }

  Future<bool> cancelWakeword() async {
    return await platformChannel.invokeMethod("cancelWakeword");
  }

  Future<bool> stopProtocolMode() async {
    var stopped = await platformChannel.invokeMethod("stopProtocolMode");
    return stopped;
  }

  void startProtocolMode(String currentLanguage, String luisAppID) async {
    //If android, the service should be started first
    if (io.Platform.isAndroid) await startService();
    platformChannel.invokeMethod("startProtocolMode",
        {"currentLanguage": currentLanguage, "luisAppID": luisAppID});
  }

  void startTableMode(String currentLanguage, String luisAppID) async {
    //If android, the service should be started first
    if (io.Platform.isAndroid) await startService();
    print("[Platform Service] Calling Start Table Mode..");
    platformChannel.invokeMethod("startTableMode",
        {"currentLanguage": currentLanguage, "luisAppID": luisAppID});
  }

  void stopTableMode() {
    platformChannel.invokeMethod("stopTableMode");
  }

  Future<bool> checkAllPermissions() async {
    return await platformChannel.invokeMethod("checkAllPermissions");
  }

  void setIsInternetAvailable(bool val) {
    platformChannel.invokeMethod("isInternetAvailable", val);
  }

  void setBTProfile(String val) {
    platformChannel.invokeMethod("setBTProfile", val);
  }

  void setSilenceWindow(double val) {
    platformChannel.invokeMethod("setSilenceWindow", val / 10);
  }

  void setVADAggressiveness(String val) {
    platformChannel.invokeMethod("setVADAggressiveness", val);
  }

  void setNoteCutoff(int val) {
    if (Platform.isAndroid) {
      platformChannel.invokeMethod("setNoteCutoff", val * 6);
    } else {
      platformChannel.invokeMethod("setNoteCutoff", val);
    }
  }

  void setGapLimit(int val) {
    platformChannel.invokeMethod("setGapLimit", val);
  }

  void setLowPass(double val) {
    platformChannel.invokeMethod("setLowPass", val * 0.01);
  }

  /* Only invoked for Android */
  Future<bool> startBluetoothManager() async {
    return await platformChannel.invokeMethod("startBluetoothManager");
  }

  void redirectToBluetoothSettings() async {
    platformChannel.invokeMethod("redirectToBluetoothSettings");
  }

  Future<double> getAverageVoiceVolume() {
    return platformChannel.invokeMethod("getAverageVoiceVolume")
        as Future<double>;
  }
}
