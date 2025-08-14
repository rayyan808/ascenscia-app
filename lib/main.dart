import 'dart:async';
import 'dart:io';

import 'package:ascenscia/app/modules/experiment/controllers/timer_controller.dart';
import 'package:ascenscia/app/modules/experiment/state/timer_state.dart';
import 'package:ascenscia/app/routes/app_routes.dart';
import 'package:ascenscia/app/services/audio_service.dart';
import 'package:ascenscia/app/services/timeline_service.dart';
import 'package:get_it/get_it.dart';
import 'package:ascenscia/app/app_config.dart';
import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/app_theme.dart';
import 'package:ascenscia/app/data/api/notebook_api.dart';
import 'package:ascenscia/app/modules/agreement/views/agreement_view.dart';
import 'package:ascenscia/app/modules/elementalogin/views/elementa_login_view.dart';
import 'package:ascenscia/app/modules/eln/views/eln_view.dart';
import 'package:ascenscia/app/modules/elnlogin/views/eln_login_view.dart';
import 'package:ascenscia/app/modules/experiment/views/experiment_view.dart';
import 'package:ascenscia/app/modules/help/views/help_view.dart';
import 'package:ascenscia/app/modules/home/views/home_view.dart';
import 'package:ascenscia/app/modules/splash/views/splash_view.dart';
import 'package:ascenscia/app/modules/table/views/table_view.dart';
import 'package:ascenscia/app/routes/app_routes.dart';
import 'package:ascenscia/app/services/activity_service.dart';
import 'package:ascenscia/app/services/elementa_service.dart';
import 'package:ascenscia/app/services/flutter_ui_api_service.dart';
import 'package:ascenscia/app/services/navigation_service.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notes_service.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/platform_service.dart';
import 'package:ascenscia/app/services/cycle_tracker_service.dart';
import 'package:ascenscia/app/services/protocol_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/services/table_service.dart';
import 'package:ascenscia/app/services/timeline_service.dart';
import 'package:ascenscia/app/services/user_stats_service.dart';
import 'package:ascenscia/provider/theme_provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:get_it/get_it.dart';
import 'package:get_storage/get_storage.dart';
import 'package:provider/provider.dart';

import 'app/services/bluetooth_service.dart';
import 'firebase_options.dart';

final getIt = GetIt.instance;
// Run the main Flutter application
void main() async {
  runZonedGuarded(() async {
    // Ensure proper initialization
    BindingBase.debugZoneErrorsAreFatal = true;
    WidgetsFlutterBinding.ensureInitialized();

    // Load environment variables
    await dotenv.load(fileName: ".env");
    initializeEnvironmentVariables();

    // Initialize Firebase
    await initializeFlutterFire();

    // Enable debugging for web contents on Android
    if (Platform.isAndroid) {
      await AndroidInAppWebViewController.setWebContentsDebuggingEnabled(true);
    }

    // Set device-specific orientations
    DeviceType deviceType = DeviceType.getDeviceType();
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
    await GetStorage.init('AudioSession');
    // Set up Firebase Crashlytics
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterError;

    // Hide system UI overlays
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: []);

    // Set up services
    setupServiceLocator();

    // Wrap the application in ChangeNotifierProvider for ThemeProvider
    runApp(
      ChangeNotifierProvider(
        create: (context) => ThemeProvider(),
        child: const MyApp(),
      ),
    );
  }, (error, stackTrace) {
    FirebaseCrashlytics.instance.recordError(error, stackTrace, fatal: true);
  });
}

// Main app widget
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return RootRestorationScope(
      restorationId: 'root',
      child: MaterialApp(
        navigatorKey: NavigationService.navigatorKey,
        restorationScopeId: 'main',
        debugShowCheckedModeBanner: false,
        title: "Application",
        color: appDarkTheme.colorScheme.background,
        themeMode: themeProvider.themeMode, // Use ThemeProvider for theme mode
        theme: appMainTheme, // Light theme
        darkTheme: appDarkTheme, // Dark theme
        initialRoute: Routes.SPLASH,
        routes: {
          Routes.SPLASH: (context) => SplashView(),
          Routes.AGREEMENT: (context) => AgreementView(),
          Routes.ELEMENTALOGIN: (context) => ElementaLoginView(),
          Routes.ELN: (context) => ElnView(),
          Routes.ELNLOGIN: (context) => ElnLoginView(),
          Routes.HOME: (context) => HomeView(),
          Routes.EXPERIMENT: (context) => ExperimentView(),
          Routes.HELP: (context) => HelpView(),
        },
      ),
    );
  }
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
    EnvironmentVariables.azureOcrKey = dotenv.env['AZURE_OCR_KEY']!.toString();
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
  getIt.registerLazySingleton<ActivityService>(() => ActivityService());
  getIt.registerLazySingleton<AudioService>(() => AudioService());

  // Permanent singletons

  getIt.registerSingleton<NotificationService>(NotificationService());
  getIt.registerSingleton<SettingsService>(SettingsService());
  getIt.registerSingleton<ElementaService>(ElementaService());
  getIt.registerSingleton<PlatformService>(PlatformService());
  getIt.registerSingleton<FlutterUIService>(FlutterUIService());
  getIt.registerSingleton<NotesService>(NotesService());
  getIt.registerSingleton<CycleTrackerService>(CycleTrackerService());

  // Singleton (non-permanent)
  getIt.registerSingleton<ProtocolAPIService>(ProtocolAPIService());
  getIt.registerSingleton<TableService>(TableService());
}
