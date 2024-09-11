import 'dart:io';

import 'package:ascenscia/app/app_constants.dart';
import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/modules/home/controllers/home_controller.dart';
import 'package:ascenscia/app/modules/home/states/controller_state.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:googleapis/analytics/v3.dart';
import 'dart:io' as io;

import 'package:shared_preferences/shared_preferences.dart';

class PlatformService extends GetxService {
  static const platformChannel = const MethodChannel('ascenscia.api/platform');
  HomeController? homeController;
  ExperimentController? experimentController;
  void onReady() {
    super.onReady();
  }

  @override
  void onInit() {
    print("[Platform Service] Assigning Method Call Handler..");
    platformChannel.setMethodCallHandler(platformMethodCallHandler);
    super.onInit();
  }

  void latchHomeController(HomeController controller) {
    this.homeController = controller;
  }

  void latchExperimentController(ExperimentController controller) {
    this.experimentController = controller;
  }

  Future<dynamic> platformMethodCallHandler(MethodCall methodCall) async {
    switch (methodCall.method) {
      case "OS_RESTORE_STATE":
        print("[Platform Service] OS Process triggered RESTORE STATE");
        await lifecycle();
        return;
      case "OS_SAVE_STATE":
        print("[Platform Service] OS Process triggered SAVE STATE");
        await saveManagedStates();
        break;
    }
  }

  Future<void> lifecycle() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var previousState = prefs.getBool(AppConstants.previousState);
    print("Got previous state: $previousState");
    previousState ??= false;
    print(
        "[Platform Service] App Process Created [Previous State: $previousState]");
    if (previousState) {
      HomeControllerState? homeState = await homeController!.loadState();
      if (homeState == null) return;

      await Get.delete<ExperimentController>();
      Get.lazyPut<ExperimentController>(() => ExperimentController(),
          fenix: true);
      experimentController = Get.find<ExperimentController>();
      latchExperimentController(experimentController!);
      await experimentController!.initialize(homeState.experimentModel!, true);

      print('[Platform Service] Manually Entering Experiment...');
      Get.offAndToNamed(Routes.EXPERIMENT);
    }
  }

  Future<void> removePreviousState() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.previousState, false);
    print("[Platform Service] App Process State set to: False");
  }

  Future<void> saveManagedStates() async {
    print("[Platform Service] Storing States for Improper Exit..");
    SharedPreferences prefs = await SharedPreferences.getInstance();

    homeController?.saveState();
    experimentController?.saveState();
    await prefs.setBool(AppConstants.previousState, true);
    print("[Platform Service] Written to Disk..");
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

  Future<void> startProtocolMode(String luisAppID) async {
    //If android, the service should be started first
    if (io.Platform.isAndroid) await startService();
    var result = await platformChannel
        .invokeMethod("startProtocolMode", {"luisAppID": luisAppID});
    print("START PROTOCOL MODE RETURNED $result");
  }

  Future<void> startTableMode(String luisAppID) async {
    //If android, the service should be started first
    if (io.Platform.isAndroid) await startService();

    debugPrint("[Platform Service] Calling Start Table Mode..");
    await platformChannel
        .invokeMethod("startTableMode", {"luisAppID": luisAppID});
  }

  Future<bool> stopTableMode() async {
    var stopped = await platformChannel.invokeMethod("stopTableMode");
    return stopped;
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
