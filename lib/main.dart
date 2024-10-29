import 'dart:io';

import 'package:ascenscia/app/app_config.dart';
import 'package:ascenscia/app/app_theme.dart';
import 'package:ascenscia/app/modules/elementalogin/controllers/elementa_login_controller.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/services/activity_service.dart';
import 'package:ascenscia/app/services/bluetooth_service.dart';
import 'package:ascenscia/app/services/elementa_service.dart';
import 'package:ascenscia/app/services/flutter_ui_api_service.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/platform_service.dart';
import 'package:ascenscia/app/services/protocol_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/services/table_service.dart';
import 'package:ascenscia/app/services/user_stats_service.dart';
import 'package:ascenscia/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:provider/provider.dart';
import 'provider/theme_provider.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

     // Use await for dotenv loading
    await dotenv.load(fileName: ".env");
    initializeEnvironmentVariables();

    await initializeFlutterFire();
    // Enable web contents debugging on Android
    if (Platform.isAndroid) {
      await AndroidInAppWebViewController.setWebContentsDebuggingEnabled(true);
    }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        Provider(create: (_) => SettingsService()),
        Provider(create: (_) => NotificationService()),
        Provider(create: (_) => ElementaService(settingsService: SettingsService())),
        Provider(create: (_) => NetworkService(settingsService: SettingsService())),
        Provider(create: (_) => PlatformService()),
        Provider(create: (_) => FlutterUIService()),
        Provider(create: (_) => ActivityService()),
        Provider(create: (_) => ProtocolAPIService()),
        Provider(create: (_) => TableService()),
        Provider(create: (_) => BluetoothService()),
        Provider(create: (_) => UserStatsService()),
        ChangeNotifierProvider(create: (_) => ElementaLoginController(
          platformService: PlatformService(),
          settingsService: SettingsService(),
          elementaService: ElementaService(settingsService: SettingsService()),
          networkService: NetworkService(settingsService: SettingsService()),
          notificationService: NotificationService(),
        )),
      ],
      child: MyApp(),
    ),
  );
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

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return RootRestorationScope(
      restorationId: 'root',  // Set a unique ID for root restoration scope
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Application',
        //initialRoute: Routes.SPLASH,
        onGenerateRoute: generateRoute,
        restorationScopeId: 'app',  // Enable state restoration for Navigator
        themeMode: ThemeMode.light,
        darkTheme: ThemeData.dark(),
        theme: appMainTheme
      ),
    );
  }
}
