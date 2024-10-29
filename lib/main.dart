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
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'provider/theme_provider.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        Provider(create: (_) => SettingsService()),
        Provider(create: (_) => NotificationService()),
        Provider(create: (_) => ElementaService()),
        Provider(create: (_) => NetworkService()),
        Provider(create: (_) => PlatformService()),
        Provider(create: (_) => FlutterUIService()),
        Provider(create: (_) => ActivityService()),
        Provider(create: (_) => ProtocolAPIService()),
        Provider(create: (_) => TableService()),
        Provider(create: (_) => BluetoothService()),
        Provider(create: (_) => UserStatsService()),
      ],
      child: MyApp(),
    ),
  );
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
        theme: ThemeData.light(),
      ),
    );
  }
}
