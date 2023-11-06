import 'dart:async';
import 'dart:io';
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
import 'app/routes/app_pages.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'app/services/bluetooth_service.dart';

//@todo: Make all services go to elenta server then forward the to the correct intergation
void main() async {
  await dotenv.load(fileName: ".public.env");
  await runZonedGuarded(() async {
    try {
      WidgetsFlutterBinding.ensureInitialized();
      await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform);
    } catch (e) {
      debugPrint("Error during firebase_core setup: " + e.toString());
      // Set `_error` state to true if Firebase initialization fails
    }

    // FOR WEBVIEWER
    if (Platform.isAndroid) {
      await AndroidInAppWebViewController.setWebContentsDebuggingEnabled(true);
    }

    await GetStorage.init();
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterError;
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: []);
    runApp(
      GetMaterialApp(
        debugShowCheckedModeBanner: false,
        title: "Application",
        initialRoute: AppPages.INITIAL,
        getPages: AppPages.routes,
        color: UiConstants.backgroundColor,
        themeMode: ThemeMode.light,
        theme: appMainTheme,
      ),
    );
    //Initialize the Elementa service and permnanently assign to state management
    Get.put<ElementaService>(ElementaService(), permanent: true);
    /* Won't be loaded into memory until called upon */
    Get.lazyPut(() => NetworkService());
    Get.lazyPut(() => UserStatsService());
    Get.put<NotificationService>(NotificationService(), permanent: true);
    //Instantiate an instance of SettingsService and permanently assign to state management
    Get.put<SettingsService>(SettingsService(), permanent: true);
    //Instantiate the Platform service and permanently assign to state management
    Get.put<PlatformService>(PlatformService(), permanent: true);
    //Initialize the Native Communication Service and permanentaly assign to state management
    Get.put<ActivityService>(ActivityService(), permanent: true);
    //Initialize the Notification Service and permanently assign to state management
    Get.lazyPut(() => BluetoothService());
    //Instantiate the ELN Switcher Permanently as it is responsible for all further functionality
    Get.lazyPut<NotebookAPI>(() => NotebookAPI());
  },
      (error, stackTrace) => {
            FirebaseCrashlytics.instance
                .recordError(error, stackTrace, fatal: true)
          });
}

Future<void> initializeFlutterFire() async {
  try {
    // Wait for Firebase to initialize and set `_initialized` state to true
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint("Error during firebase_core setup: " + e.toString());
    // Set `_error` state to true if Firebase initialization fails
  }
}
