import 'dart:async';
import 'dart:io';
import 'package:ascenscia/app/services/timeline_service.dart';
import 'package:get_it/get_it.dart';
import 'package:ascenscia/app/app_config.dart';
import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/app_theme.dart';
import 'package:ascenscia/app/data/api/notebook_api.dart';
import 'package:ascenscia/app/modules/agreement/controllers/agreement_controller.dart';
import 'package:ascenscia/app/modules/agreement/views/agreement_view.dart';
import 'package:ascenscia/app/modules/elementalogin/controllers/elementa_login_controller.dart';
import 'package:ascenscia/app/modules/elementalogin/views/elementa_login_view.dart';
import 'package:ascenscia/app/modules/eln/controllers/eln_controller.dart';
import 'package:ascenscia/app/modules/eln/views/eln_view.dart';
import 'package:ascenscia/app/modules/elnlogin/controllers/eln_login_controller.dart';
import 'package:ascenscia/app/modules/elnlogin/views/eln_login_view.dart';
import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/modules/experiment/views/experiment_view.dart';
import 'package:ascenscia/app/modules/help/controllers/help_controller.dart';
import 'package:ascenscia/app/modules/help/views/help_view.dart';
import 'package:ascenscia/app/modules/home/controllers/home_controller.dart';
import 'package:ascenscia/app/modules/home/views/home_view.dart';
import 'package:ascenscia/app/modules/note/controllers/note_controller.dart';
import 'package:ascenscia/app/modules/note/views/note_view.dart';
import 'package:ascenscia/app/modules/splash/controllers/splash_controller.dart';
import 'package:ascenscia/app/modules/splash/views/splash_view.dart';
import 'package:ascenscia/app/modules/table/controllers/table_controller.dart';
import 'package:ascenscia/app/modules/table/views/table_view.dart';
import 'package:ascenscia/app/services/activity_service.dart';
import 'package:ascenscia/app/services/elementa_service.dart';
import 'package:ascenscia/app/services/flutter_ui_api_service.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notes_service.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/platform_service.dart';
import 'package:ascenscia/app/services/protocol_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/services/table_service.dart';
import 'package:ascenscia/app/services/user_stats_service.dart';
import 'package:ascenscia/provider/theme_provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:provider/provider.dart';

import 'app/routes/app_pages.dart';
import 'app/services/bluetooth_service.dart';
import 'firebase_options.dart';

final getIt = GetIt.instance;
void main() async {
  // Use runZoned to ensure that Flutter runs in the same zone
  runZonedGuarded(() async {
    // Set BindingBase.debugZoneErrorsAreFatal to true as the first statement
    BindingBase.debugZoneErrorsAreFatal = true;

    // Use await for Flutter binding initialization
    WidgetsFlutterBinding.ensureInitialized();

    // Use await for dotenv loading
    await dotenv.load(fileName: ".env");
    initializeEnvironmentVariables();

    await initializeFlutterFire();
    // Enable web contents debugging on Android
    if (Platform.isAndroid) {
      await AndroidInAppWebViewController.setWebContentsDebuggingEnabled(true);
    }

    // Check for DeviceType
    DeviceType deviceType = DeviceType.getDeviceType();

    // set DeviceOrientation based on DeviceType
    if (deviceType == DeviceType.phone) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
    } else if (deviceType == DeviceType.tablet) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    }

    // Initialize GetStorage
    await GetStorage.init();

    // Set up Flutter error handling with Firebase Crashlytics
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterError;

    // Set System UI mode
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: []);

    addAllDependencies();
    setupServiceLocator();
    /* Services are listed in ORDER-OF-DEPENDENCY least imported to most*/

    // Run the main Flutter application
    runApp(
      RootRestorationScope(
        restorationId: 'root',
        child: MaterialApp(
          restorationScopeId: 'main',
          debugShowCheckedModeBanner: false,
          title: "Application",
          color: appDarkTheme.colorScheme.background,
          themeMode: ThemeMode.light,
          home: HomeView(),
          routes: {
            Routes.SPLASH: (context) => SplashView(),
            Routes.AGREEMENT: (context) => AgreementView(),
            Routes.ELEMENTALOGIN: (context) => ElementaLoginView(),
            Routes.ELN: (context) => ElnView(),
            Routes.ELNLOGIN: (context) => ElnLoginView(),
            Routes.HOME: (context) => HomeView(),
            Routes.EXPERIMENT: (context) => ExperimentView(),
            Routes.NOTE: (context) => NoteView(),
            Routes.TABLE: (context) => TableView(),
            Routes.HELP: (context) => HelpView(),
          },
          darkTheme: ThemeData.dark(),
          theme: appMainTheme,
        ),
      ),
    );
    return ChangeNotifierProvider(create: (context) => ThemeProvider());
  },
      (error, stackTrace) => FirebaseCrashlytics.instance
          .recordError(error, stackTrace, fatal: true));
}

void initializeEnvironmentVariables() {
  try {
    EnvironmentVariables.azureOpenAIKey =
        dotenv.env['AZURE_OPEN_AI_TOKEN']!.toString();
    EnvironmentVariables.openAIToken = dotenv.env['OPEN_AI_TOKEN']!.toString();
    EnvironmentVariables.deepLToken = dotenv.env['DEEPL_TOKEN']!.toString();
    EnvironmentVariables.labOperatorClientID =
        dotenv.env['LABOPERATOR_CLIENT_ID']!.toString();
    EnvironmentVariables.labOperatorClientSecret =
        dotenv.env['LABOPERATOR_CLIENT_SECRET']!.toString();
  } catch (e) {
    print(
        "Failed to load environment varibles. Check the .env file. Aborting..");
    exit(0);
  }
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

void setupServiceLocator() {
  // Lazy singletons
  getIt.registerLazySingleton<UserStatsService>(() => UserStatsService());
  getIt.registerLazySingleton<NetworkService>(() => NetworkService());
  getIt.registerLazySingleton<BluetoothService>(() => BluetoothService());
  getIt.registerLazySingleton<NotebookAPI>(() => NotebookAPI());
  getIt.registerLazySingleton<TimelineService>(() => TimelineService());
  getIt.registerLazySingleton<NotesService>(() => NotesService());

  // Permanent singletons

  getIt.registerSingleton<NotificationService>(NotificationService());
  getIt.registerSingleton<SettingsService>(SettingsService());
  getIt.registerSingleton<ElementaService>(ElementaService());
  getIt.registerSingleton<PlatformService>(PlatformService());
  getIt.registerSingleton<FlutterUIService>(FlutterUIService());
  getIt.registerSingleton<ActivityService>(ActivityService());

  // Singleton (non-permanent)
  getIt.registerSingleton<ProtocolAPIService>(ProtocolAPIService());
  getIt.registerSingleton<TableService>(TableService());
}

void addAllDependencies() {
  Get.lazyPut<ElnLoginController>(
    () => ElnLoginController(),
  );
  Get.lazyPut<HelpController>(
    () => HelpController(),
  );
  Get.lazyPut<HomeController>(() => HomeController(), fenix: true);
  Get.lazyPut<NoteController>(() => NoteController(), fenix: true);
  Get.lazyPut<NotesService>(
    () => NotesService(),
  );

  Get.lazyPut<ExperimentController>(
    () => ExperimentController(),
  );
  Get.lazyPut<TableController>(
    () => TableController(),
  );
}
