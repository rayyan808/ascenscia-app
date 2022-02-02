import 'package:elementa/app/app_theme.dart';
import 'package:elementa/app/data/api/notes_api.dart';
import 'package:elementa/app/services/google_service.dart';
import 'package:elementa/app/services/network_service.dart';
import 'package:elementa/app/services/notes_service.dart';
import 'package:elementa/app/services/notification_service.dart';
import 'package:elementa/app/services/platform_service.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:elementa/app/services/user_stats_service.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'app/routes/app_pages.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:firebase_core/firebase_core.dart';

import 'app/services/bluetooth_service.dart';

//@todo: Make all services go to elenta server then forward the to the correct intergation
void main() async {
  await GetStorage.init();
  final Future<FirebaseApp> _initialization = Firebase.initializeApp();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: []);
  await SentryFlutter.init((options) {
    options.dsn =
        'https://add58a781ed54197af5982f173011590@o992887.ingest.sentry.io/5950662';
        options.diagnosticLevel = SentryLevel.fatal;
  }, 
      appRunner: () => runApp(
            GetMaterialApp(
              debugShowCheckedModeBanner: false,
              title: "Application",
              initialRoute: AppPages.INITIAL,
              getPages: AppPages.routes,
              color: UiConstants.primaryColor,
              themeMode: ThemeMode.light,
              theme: appMainTheme,
            ),
          ));
  /* Won't be loaded into memory until called upon */
  Get.lazyPut(() => NetworkService());
  Get.lazyPut(() => UserStatsService());
  Get.put<NotificationService>(NotificationService(), permanent: true);
  //Instantiate an instance of SettingsService and permanently assign to state management
  Get.put<SettingsService>(SettingsService(), permanent: true);
  //Initialize the Notification Service and permanently assign to state management
  Get.lazyPut(() => BluetoothService());
  //Instantiate the Platform service and permanently assign to state management
  Get.put<PlatformService>(PlatformService(), permanent: true);
}

void initializeFlutterFire() async {
  try {
    // Wait for Firebase to initialize and set `_initialized` state to true
    await Firebase.initializeApp();
  } catch (e) {
    print("Error during firebase_core setup: " + e.toString());
    // Set `_error` state to true if Firebase initialization fails
  }
}
