import 'package:ascenscia/app/modules/home/views/components/profile_tab.dart';
import 'package:ascenscia/app/modules/home/views/components/settings_tab.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/app/widgets/app_state_handler.dart';
import 'package:ascenscia/app/widgets/main_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ascenscia/app/modules/home/controllers/home_controller.dart';
import 'package:google_fonts/google_fonts.dart';
import 'components/experiment_tab.dart';

class HomeView extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _HomeViewWithState();
  }
}

class _HomeViewWithState extends State<HomeView> {
  HomeController homeController = Get.find<HomeController>();
  int currentIndex = 1;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: Scaffold(
          resizeToAvoidBottomInset: false,
          appBar: MainAppBAar(
            title: homeController.settingsService.getAPI() == "LabOperator"
                ? Text(
                    "Active workflow runs",
                    style: Theme.of(context).textTheme.displayLarge,
                  )
                : Text(
                    homeController.appbarTitle,
                    style: Theme.of(context).textTheme.displayLarge,
                  ),
            leading: Text(""),
            actions: [],
          ),
          bottomNavigationBar: SizedBox(
              child: BottomNavigationBar(
            unselectedItemColor:
                UiConstants.informationTextColor.withOpacity(0.5),
            currentIndex: currentIndex,
            onTap: (index) => {
              (setState(() => {
                    currentIndex = index,
                    homeController.setSelectedIndex(index)
                  }))
            },
            iconSize: 24,
            selectedItemColor: UiConstants.primaryColor,
            selectedLabelStyle: GoogleFonts.karla(
                color: UiConstants.secondaryColor,
                fontSize: 12,
                fontWeight: FontWeight.w600),
            unselectedLabelStyle: GoogleFonts.karla(
                color: UiConstants.secondaryColor,
                fontSize: 12,
                fontWeight: FontWeight.w600),
            //unselectedItemColor: UiConstants.primaryColorFaded,
            elevation: 8.0,
            backgroundColor: Colors.white,
            items: [
              BottomNavigationBarItem(
                icon: Icon(Icons.settings),
                label: "Settings",
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.science),
                label: "Experiments",
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.account_circle),
                label: "Profile",
              ),
            ],
          )),
          body: Container(
            padding: EdgeInsets.all(0),
            width: double.infinity,
            height: double.infinity,
            decoration:
                BoxDecoration(gradient: UiConstants.mainBackgroundGradient),
            child: Column(
              children: [
                // DefaultTabController(
                //     length: 3,
                //     child: TabBar(
                //       onTap: (index) {
                //         homeController.setSelectedIndex(index);
                //       },
                //       indicatorColor: UiConstants.primaryColor,
                //       labelColor: UiConstants.secondaryColor,
                //       labelStyle: Theme.of(context)
                //           .textTheme
                //           .displayLarge!
                //           .copyWith(fontSize: 13),
                //       indicatorWeight: 5,
                //       tabs: [
                //         Tab(
                //           text: "EXPERIMENTS",
                //         ),
                //         Tab(
                //           text: "SETTINGS",
                //         ),
                //         Tab(
                //           text: "PROFILE",
                //         )
                //       ],
                //     )),
                GetBuilder<HomeController>(
                  builder: (_) => Expanded(
                    child: AnimatedSwitcher(
                      duration: Duration(milliseconds: 500),
                      child: _getChild(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ));
  }

  _getChild() {
    //@TODO: Add lottie waiting symbol
    if (homeController.selectedIndex == 1) {
      debugPrint("[HOME VIEW] displaying Experiments Tab");
      return ExperimentTab(
        getExperiments: homeController.getExperiments,
        onTap: homeController.onExperimentTap,
        state: homeController.loadingState,
      );
    } else if (homeController.selectedIndex == 0) {
      debugPrint("[HOME VIEW] displaying Settings Tab");
      return SettingsTab();
    } else if (homeController.selectedIndex == 2) {
      debugPrint("[HOME VIEW] displaying Profile Tab");
      return ProfileTab();
    }
  }
}
