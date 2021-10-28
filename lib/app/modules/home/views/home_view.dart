import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/modules/home/views/components/settings_tab.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:elementa/app/widgets/main_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:elementa/app/modules/home/controllers/home_controller.dart';
import 'components/experiment_tab.dart';

class HomeView extends GetView<HomeController> {
  final homeController = Get.find<HomeController>();
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: Scaffold(
          appBar: MainAppBAar(
            title: Text(
              'Home',
              style: Theme.of(context).textTheme.headline1,
            ),
            leading: Text("leading"),
            actions: [],
          ),
          body: Container(
            padding: EdgeInsets.all(0),
            width: double.infinity,
            height: double.infinity,
            decoration:
                BoxDecoration(gradient: UiConstants.mainBackgroundGradient),
            child: Column(
              children: [
                Divider(),
                DefaultTabController(
                    length: 2,
                    child: TabBar(
                      onTap: (index) {
                        homeController.setSelectedIndex(index);
                      },
                      indicatorColor: UiConstants.primaryColor,
                      labelColor: UiConstants.secondaryColor,
                      labelStyle: Theme.of(context)
                          .textTheme
                          .headline1!
                          .copyWith(fontSize: 13),
                      indicatorWeight: 5,
                      tabs: [
                        Tab(
                          text: "EXPERIMENTS",
                        ),
                        Tab(
                          text: "SETTINGS",
                        )
                      ],
                    )),
                GetBuilder<HomeController>(
                  builder: (_) => Expanded(
                    child: AnimatedSwitcher(
                      duration: Duration(milliseconds: 300),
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
    if (homeController.selectedIndex == 0 &&
        controller.loadingState == LoadingState.done)
      return ExperimentTab(
        experimentCollection: controller.experimentCollection,
        onTap: controller.onExperimentTap,
        state: controller.loadingState,
      );
    if (controller.loadingState == LoadingState.done)
      return SettingsTab(
          user: controller.currrentUser(),
          currentSettings: controller.settingsService.currentSettings);
  }
}
