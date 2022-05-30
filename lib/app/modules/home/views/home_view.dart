import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/modules/home/views/components/profile_tab.dart';
import 'package:elementa/app/modules/home/views/components/settings_tab.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:elementa/app/widgets/app_state_handler.dart';
import 'package:elementa/app/widgets/main_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:elementa/app/modules/home/controllers/home_controller.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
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
          appBar: MainAppBAar(
            title: Text(
              homeController.appbarTitle,
              style: Theme.of(context).textTheme.headline1,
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
                //           .headline1!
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
      print("[HOME VIEW] displaying Experiments Tab");
      return AppStateHandler(
          child: ExperimentTab(
            resetPageData: homeController.resetPageData,
            incrementCurrentPage: homeController.incrementCurrentPage,
            setQueryParameters: homeController.setQueryParameters,
            getExperiments: homeController.getExperiments,
            experimentCollection: homeController.finalExperimentCollection,
            onTap: homeController.onExperimentTap,
            state: homeController.loadingState,
          ),
          state: homeController.loadingState,
          onRetry: () => homeController.getExperiments());
    } else if (homeController.selectedIndex == 0) {
      print("[HOME VIEW] displaying Settings Tab");
      return SettingsTab();
    } else if (homeController.selectedIndex == 2) {
      print("[HOME VIEW] displaying Profile Tab");
      return ProfileTab();
    }
  }
}
