import 'package:ascenscia/app/modules/home/controllers/home_controller.dart';
import 'package:ascenscia/app/modules/home/views/components/profile_tab.dart';
import 'package:ascenscia/app/modules/home/views/components/settings_tab.dart';
import 'package:ascenscia/app/routes/app_routes.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/services/user_stats_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/app/widgets/confirm_dialog.dart';
import 'package:ascenscia/app/widgets/main_app_bar.dart';
import 'package:ascenscia/main.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'components/experiment_tab.dart';

class HomeView extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _HomeViewWithState();
  }
}

class _HomeViewWithState extends State<HomeView> with RestorationMixin {
  SettingsService settingsService = getIt<SettingsService>();
  NotificationService notificationService = getIt<NotificationService>();
  UserStatsService userStatsService = getIt<UserStatsService>();
  RestorableInt currentIndex = RestorableInt(1);
  List drawerIcons = [Icons.science, Icons.settings, Icons.account_circle];
  List drawerTitles = ["Experiments", "Settings", "Profile"];

  @override
  String? get restorationId => 'home_view';

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    registerForRestoration(currentIndex, 'currentIndex');
  }

  @override
  Widget build(BuildContext context) {
    HomeController homeController = HomeController(context);
    return ListenableBuilder(
        listenable: homeController,
        builder: (BuildContext context, Widget? child) {
          return PopScope(
            canPop: false,
            child: GestureDetector(
                onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
                child: Scaffold(
                  resizeToAvoidBottomInset: false,
                  appBar: MainAppBAar(
                    title: homeController.settingsService.getAPI() ==
                            "LabOperator"
                        ? Text(
                            "Active workflow runs",
                            style: Theme.of(context).textTheme.displayLarge,
                          )
                        : homeController.settingsService.getAPI() == "SciNote"
                            ? Text(
                                "My tasks",
                                style: Theme.of(context).textTheme.displayLarge,
                              )
                            : Text(
                                homeController.appbarTitle,
                                style: Theme.of(context).textTheme.displayLarge,
                              ),
                    leading: Builder(
                        builder: (context) => Center(
                            child: IconButton(
                                icon: new Icon(Icons.menu),
                                color: Theme.of(context).colorScheme.secondary,
                                onPressed: () =>
                                    Scaffold.of(context).openDrawer()))),
                    actions: [],
                  ),
                  drawer: Drawer(
                      backgroundColor: Theme.of(context).colorScheme.surface,
                      width: 230,
                      child: SafeArea(
                        child: Column(
                          children: [
                            Container(
                              height: 120,
                              child: DrawerHeader(
                                  child: Column(children: [
                                Container(
                                    //padding: EdgeInsets.all(20),
                                    decoration: BoxDecoration(
                                        border: Border.all(
                                            width: 1.0,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .background),
                                        borderRadius:
                                            BorderRadius.circular(10)),
                                    height: 80,
                                    width: 80,
                                    child: Image.asset(
                                      "assets/images/ascenscia_icon.png",
                                      fit: BoxFit.cover,
                                      height: double.infinity,
                                      width: double.infinity,
                                    )),
                              ])),
                              // decoration: BoxDecoration(
                              //   color: Colors.transparent()
                              // ),
                            ),
                            Expanded(
                              flex: 5,
                              child: ListView.builder(
                                itemCount: drawerIcons.length,
                                itemBuilder: (context, index) {
                                  var titleText = "";
                                  if (settingsService.getAPI() == "SciNote") {
                                    titleText = "Tasks";
                                  } else {
                                    titleText = drawerTitles[0];
                                  }
                                  return ListTile(
                                    leading: Icon(drawerIcons[index],
                                        color: homeController.selectedIndex ==
                                                index
                                            ? UiConstants.primaryColor
                                            : Theme.of(context)
                                                .colorScheme
                                                .secondary),
                                    title: Text(
                                        index == 0
                                            ? titleText
                                            : drawerTitles[index],
                                        style: Theme.of(context)
                                            .textTheme
                                            .displaySmall!
                                            .copyWith(
                                                color: homeController
                                                            .selectedIndex ==
                                                        index
                                                    ? UiConstants.primaryColor
                                                    : Theme.of(context)
                                                        .colorScheme
                                                        .secondary)),
                                    onTap: () {
                                      // Handle tap on item
                                      print("CURRENT INDEX");
                                      currentIndex = currentIndex;
                                      homeController.setSelectedIndex(index);
                                      Navigator.pop(
                                          context); // Close the drawer
                                    },
                                  );
                                },
                              ),
                            ),
                            Divider(),
                            ListTile(
                              leading: Icon(
                                Icons.logout,
                                color: Theme.of(context).colorScheme.secondary,
                              ),
                              title: Text("Logout from ELN",
                                  style: Theme.of(context)
                                      .textTheme
                                      .displaySmall!
                                      .copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .secondary)),
                                    onTap: () async {
                                      var confirmLogout = await showDialog<bool>(
                                        context: context,
                                        builder: (BuildContext context) {
                                          return ConfirmDialog(
                                            title: DialogTitle.areYouSure,
                                            content: DialogMessage.logoutEln,
                                            cancelAction: DialogActions.cancel,
                                            proceedAction: DialogActions.logout,
                                          );
                                        },
                                      );
                                      
                                      if (confirmLogout == true) { // Check if the user confirmed
                                        homeController.logoutFromELN();
                                        homeController.disposeAndRouteTo(Routes.ELN);
                                      }
                                    },
                            ),
                            ListTile(
                              leading: Icon(
                                Icons.logout,
                                color: Colors.redAccent,
                              ),
                              title: Text("Logout",
                                  style: Theme.of(context)
                                      .textTheme
                                      .displaySmall!
                                      .copyWith(color: Colors.redAccent)),
                                        onTap: () async {
                                          var confirmLogout = await showDialog<bool>(
                                            context: context,
                                            builder: (BuildContext context) {
                                              return ConfirmDialog(
                                                title: DialogTitle.areYouSure,
                                                content: DialogMessage.logoutEln,
                                                cancelAction: DialogActions.cancel,
                                                proceedAction: DialogActions.logout,
                                              );
                                            },
                                          );
                                          
                                          if (confirmLogout == true) { // Check if the user confirmed
                                            homeController.logoutFromELN();
                                            homeController.disposeAndRouteTo(Routes.ELN);
                                          }
                                        },
                            ),
                            Divider(),
                            //SizedBox(height: 10)
                          ],
                        ),
                      )),
                  body: Container(
                    padding: EdgeInsets.fromLTRB(0, 0, 0, 10),
                    width: double.infinity,
                    height: double.infinity,
                    decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.background),
                    child: Column(
                      children: [
                        Builder(
                          builder: (context) => Expanded(
                            child: AnimatedSwitcher(
                              duration: Duration(milliseconds: 500),
                              child: _getChild(homeController),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )),
          );
        });
  }

  _getChild(HomeController homeController) {
    //@TODO: Add lottie waiting symbol
    if (homeController.selectedIndex == 0) {
      debugPrint("[HOME VIEW] displaying Experiments Tab");
      return ExperimentTab(
        getExperiments: homeController.getExperiments,
        onTap: homeController.onExperimentTap,
        state: homeController.loadingState,
        homeController: homeController,
        settingsService: settingsService,
        notificationService: notificationService,
      );
    } else if (homeController.selectedIndex == 1) {
      debugPrint("[HOME VIEW] displaying Settings Tab");
      return SettingsTab(
        homeController: homeController,
        settingsService: settingsService,
      );
    } else if (homeController.selectedIndex == 2) {
      debugPrint("[HOME VIEW] displaying Profile Tab");
      return ProfileTab(
        homeController: homeController,
        settingsService: settingsService,
        notificationService: notificationService,
        userStatsService: userStatsService,
      );
    }
  }
}
