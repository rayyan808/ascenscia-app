import 'package:ascenscia/app/data/models/user_stats_model.dart';
import 'package:ascenscia/app/modules/home/controllers/home_controller.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/services/user_stats_service.dart';
import 'package:flutter/material.dart';

class ProfileTab extends StatefulWidget {
  final UserStatsService userStatsService;
  final SettingsService settingsService;
  final NotificationService notificationService;
  final HomeController homeController;

  const ProfileTab(
      {required this.userStatsService,
      required this.settingsService,
      required this.notificationService,
      required this.homeController});

  @override
  State<StatefulWidget> createState() {
    return _ProfileTabWithState();
  }
}

class _ProfileTabWithState extends State<ProfileTab> {
  late UserStatsService userStatsService;
  late SettingsService settingsService;
  late NotificationService notificationService;
  late HomeController homeController;

  @override
  void initState() {
    this.userStatsService = widget.userStatsService;
    this.settingsService = widget.settingsService;
    this.notificationService = widget.notificationService;
    this.homeController = widget.homeController;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    UserStatsModel currentStats = userStatsService.loadStats();

    return Container(
      padding: EdgeInsets.all(20),
      child: Column(
        children: [
          Expanded(
              child: Container(
            child: Column(
              children: [
                SizedBox(
                  height: 50,
                ),
                ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.asset(
                      "assets/images/robot.png",
                      width: 150,
                      height: 165,
                      fit: BoxFit.cover,
                    )),
                SizedBox(
                  height: 30,
                ),
                Text(
                  "Your statistics",
                  style: Theme.of(context).textTheme.displayLarge,
                ),
                SizedBox(
                  height: 30,
                ),
                Container(
                    child: Column(
                  children: [
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                                boxShadow: [
                                  BoxShadow(
                                      color: Theme.of(context).disabledColor,
                                      blurRadius: 0.5,
                                      spreadRadius: 0.5,
                                      offset: Offset(1, 1))
                                ],
                                color: Theme.of(context).colorScheme.surface,
                                borderRadius: BorderRadius.circular(20)),
                            child: ListTile(
                              leading: Icon(
                                Icons.description,
                                color: Theme.of(context).colorScheme.secondary,
                                size: 35,
                              ),
                              title: Text(
                                currentStats.notesTaken
                                    .toString(), // TODO GET CONTROLLER TO ADD A NOTE WHEN YOU TAKE ONE
                                //textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                  color:
                                      Theme.of(context).colorScheme.secondary,
                                ),
                              ),
                              subtitle: Text(
                                'Notes taken',
                                textAlign: TextAlign.start,
                                style: TextStyle(
                                  fontSize: 12,
                                  color:
                                      Theme.of(context).colorScheme.secondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 10,
                        ),
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                                boxShadow: [
                                  BoxShadow(
                                      color: Theme.of(context).disabledColor,
                                      blurRadius: 0.5,
                                      spreadRadius: 0.5,
                                      offset: Offset(1, 1))
                                ],
                                color: Theme.of(context).colorScheme.surface,
                                borderRadius: BorderRadius.circular(20)),
                            child: ListTile(
                              leading: Icon(
                                Icons.timer,
                                color: Theme.of(context).colorScheme.secondary,
                                size: 35,
                              ),
                              title: Text(
                                currentStats.timeSaved.toStringAsFixed(2),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                  color:
                                      Theme.of(context).colorScheme.secondary,
                                ),
                              ),
                              subtitle: Text(
                                "Mins. saved",
                                style: TextStyle(
                                  fontSize: 12,
                                  color:
                                      Theme.of(context).colorScheme.secondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                                boxShadow: [
                                  BoxShadow(
                                      color: Theme.of(context).disabledColor,
                                      blurRadius: 0.5,
                                      spreadRadius: 0.5,
                                      offset: Offset(1, 1))
                                ],
                                color: Theme.of(context).colorScheme.surface,
                                borderRadius: BorderRadius.circular(20)),
                            child: ListTile(
                              leading: Icon(
                                Icons.done,
                                color: Theme.of(context).colorScheme.secondary,
                                size: 35,
                              ),
                              title: Text(
                                currentStats.protocolStepsTaken.toString(),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                  color:
                                      Theme.of(context).colorScheme.secondary,
                                ),
                              ),
                              subtitle: Text(
                                'Steps taken',
                                style: TextStyle(
                                  fontSize: 12,
                                  color:
                                      Theme.of(context).colorScheme.secondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 10,
                        ),
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                                boxShadow: [
                                  BoxShadow(
                                      color: Theme.of(context).disabledColor,
                                      blurRadius: 0.5,
                                      spreadRadius: 0.5,
                                      offset: Offset(1, 1))
                                ],
                                color: Theme.of(context).colorScheme.surface,
                                borderRadius: BorderRadius.circular(20)),
                            child: ListTile(
                              leading: Icon(
                                Icons.eco,
                                color: Theme.of(context).colorScheme.secondary,
                                size: 35,
                              ),
                              title: Text(
                                currentStats.paperSaved.toStringAsFixed(2),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                  color:
                                      Theme.of(context).colorScheme.secondary,
                                ),
                              ),
                              subtitle: Text(
                                'Paper saved',
                                style: TextStyle(
                                  fontSize: 12,
                                  color:
                                      Theme.of(context).colorScheme.secondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                )),
              ],
            ),
          )),
          SizedBox(
            height: 20,
          )
        ],
      ),
    );
  }
}
