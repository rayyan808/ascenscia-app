import 'package:elementa/app/app_theme.dart';
import 'package:elementa/app/services/network_service.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'app/routes/app_pages.dart';
import 'app/services/voice_assistant_service.dart';

//@todo: Make all services go to ELEMENTA server then forward the to the correct intergation
void main() async {
  await GetStorage.init();
  runApp(
    GetMaterialApp(
      title: "Application",
      initialRoute: AppPages.INITIAL,
      getPages: AppPages.routes,
      color: UiConstants.primaryColor,
      themeMode: ThemeMode.light,
      theme: appMainTheme,
    ),
  );

  Get.lazyPut(() => NetworkService());
  Get.lazyPut(() => SettingsService());
  Get.lazyPut(() => VoiceAssistantService());
}
