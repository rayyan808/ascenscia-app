import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:ascenscia/provider/theme_provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:ascenscia/app/app_theme.dart';
import 'package:ascenscia/app/data/api/notebook_api.dart';
import 'package:ascenscia/app/services/activity_service.dart';
import 'package:ascenscia/app/services/elementa_service.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/platform_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/services/user_stats_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:provider/provider.dart';
import 'app/routes/app_pages.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'app/services/bluetooth_service.dart';

//@todo: Make all services go to elenta server then forward the to the correct intergation
void main() async {

  // Use runZoned to ensure that Flutter runs in the same zone
  runZonedGuarded(() async {
    // Set BindingBase.debugZoneErrorsAreFatal to true as the first statement
    BindingBase.debugZoneErrorsAreFatal = true;

    // Use await for Flutter binding initialization
    WidgetsFlutterBinding.ensureInitialized();

    // Use await for dotenv loading
    await dotenv.load(fileName: ".public.env");
    await initializeFlutterFire();
    // Enable web contents debugging on Android
    if (Platform.isAndroid) {
      await AndroidInAppWebViewController.setWebContentsDebuggingEnabled(true);
    }

    // Initialize GetStorage
    await GetStorage.init();

    // Set up Flutter error handling with Firebase Crashlytics
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterError;

    // Set System UI mode
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: []);

    // Initialize and permanently assign NotificationService to state management
    Get.put<NotificationService>(NotificationService(), permanent: true);
    // Initialize and permanently assign ElementaService to state management
    Get.put<SettingsService>(SettingsService(), permanent: true);
    Get.put<ElementaService>(ElementaService(), permanent: true);
    // Lazy initialization of NetworkService
    Get.lazyPut(() => NetworkService());
    // Lazy initialization of UserStatsService
    Get.lazyPut(() => UserStatsService());
    // Initialize and permanently assign SettingsService to state management
    // Initialize and permanently assign PlatformService to state management
    Get.put<PlatformService>(PlatformService(), permanent: true);
    // Initialize and permanently assign ActivityService to state management
    Get.put<ActivityService>(ActivityService(), permanent: true);
    // Lazy initialization of BluetoothService
    Get.lazyPut(() => BluetoothService());
    // Lazy initialization of NotebookAPI
    Get.lazyPut<NotebookAPI>(() => NotebookAPI());
    
    

    // Run the main Flutter application
    runApp(
      GetMaterialApp(
        debugShowCheckedModeBanner: false,
        title: "Application",
        initialRoute: AppPages.INITIAL,
        getPages: AppPages.routes,
        color: appDarkTheme.colorScheme.background,
        themeMode: ThemeMode.light,
        darkTheme: ThemeData.dark(),
        theme: appMainTheme,
      ),
    );
    /* Services are listed in ORDER-OF-DEPENDENCY least imported to most*/
    Get.lazyPut(() => UserStatsService());
    Get.put<NotificationService>(NotificationService(), permanent: true);
    Get.put<SettingsService>(SettingsService(), permanent: true);
    Get.put<ElementaService>(ElementaService(), permanent: true);
    Get.lazyPut(() => NetworkService());
    Get.put<PlatformService>(PlatformService(), permanent: true);
    Get.put<ActivityService>(ActivityService(), permanent: true);
    Get.lazyPut(() => BluetoothService());
    Get.lazyPut<NotebookAPI>(() => NotebookAPI());


    return ChangeNotifierProvider(create: (context) => ThemeProvider());
  },
      (error, stackTrace) => {
            FirebaseCrashlytics.instance
                .recordError(error, stackTrace, fatal: true)
          });
          
}

Future<void> initializeFlutterFire() async {
  try {
    if (Firebase.apps.length == 0) {
      if (Platform.isAndroid) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      } else if (Platform.isIOS) {
        await Firebase.initializeApp();
      }
    }
  } catch (e) {
    debugPrint("Error during firebase_core setup: " + e.toString());
    // Set `_error` state to true if Firebase initialization fails
  }
}
