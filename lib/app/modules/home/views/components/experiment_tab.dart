import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/data/api/notebook_api.dart';
import 'package:elementa/app/data/models/experiment_collection.dart';
import 'package:elementa/app/data/models/experiment_model.dart';
import 'package:elementa/app/modules/home/controllers/home_controller.dart';
import 'package:elementa/app/modules/home/views/components/experiment_card.dart';
import 'package:elementa/app/modules/home/views/components/filter_experiments_overlay.dart';
import 'package:elementa/app/services/notification_service.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:elementa/app/utilities/hex_color.dart';
import 'package:elementa/app/widgets/advanced_transition.dart';
import 'package:elementa/app/widgets/app_state_handler.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:get/get.dart';

class ExperimentTab extends StatelessWidget {
  final Function(ExperimentModel) onTap;
  final Function() getExperiments;
  final LoadingState state;
  const ExperimentTab(
      {required this.onTap, required this.state, required this.getExperiments});

  @override
  Widget build(BuildContext context) {
    final ScrollController _scrollController = ScrollController();
    HomeController controller = Get.find<HomeController>();
    SettingsService settingsService = Get.find<SettingsService>();
    NotificationService notificationService = Get.find<NotificationService>();
    NotebookAPI notebookAPI = Get.find<NotebookAPI>();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent) {
        notebookAPI.incrementCurrentPage();
        if (settingsService.getAPI() == "ElabJournal" ||
            settingsService.getAPI() == "RSpace") {
          print('Reached end of the list. LOADING MORE EXPERIMENTS');
          getExperiments();
        }
      }
    });

    Future<void> _pullRefresh() async {
      // await Future.delayed(Duration(seconds: 1));
      notebookAPI.resetPageData();
      getExperiments();
    }

    ;
    return Container(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 12),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width:
                    MediaQuery.of(context).orientation == Orientation.landscape
                        ? MediaQuery.of(context).size.width * 0.87
                        : MediaQuery.of(context).size.width * 0.72,
                child: TextFormField(
                  initialValue: "",
                  onChanged: (value) {
                    if (value.length > 2) {
                      controller.filter = value;
                      controller.filterExperiments();
                    }
                  },
                  decoration: InputDecoration(
                      focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(5.0)),
                          borderSide:
                              BorderSide(color: UiConstants.primaryColor)),
                      hintText: "Search name",
                      prefixIcon: Container(
                        padding: EdgeInsets.only(left: 10),
                        height: 30,
                        width: 70,
                        child: Row(
                          children: [
                            Icon(
                              Icons.search,
                              color: HexColor("#454F63"),
                            ),
                            SizedBox(
                              width: 10,
                            ),
                            Container(
                              height: 20,
                              width: 2,
                              color: HexColor("#F4F4F6"),
                            ),
                          ],
                        ),
                      )),
                ),
              ),
              // SizedBox(
              //   width: 10,
              // ),
              Container(
                width: 50,
                height: 60,
                decoration: BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                          color: HexColor("#EFEFEf"),
                          blurRadius: 1,
                          spreadRadius: 1,
                          offset: Offset(1, 1))
                    ],
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10)),
                child: IconButton(
                    onPressed: () {
                      settingsService.getAPI() == "ElabJournal"
                          ? Get.dialog(FilterExperimentsOverlay(
                              notebookAPI: notebookAPI,
                            ))
                          : print('No filters available for this connection');
                    },
                    icon: Icon(
                      Icons.filter_list,
                      color: UiConstants.secondaryColor,
                    )),
              ),
            ],
          ),
          SizedBox(
            height: 10,
          ),
          Expanded(
              child: AppStateHandler(
                  state: state,
                  onRetry: () {
                    controller.resetPageData();
                  },
                  child: RefreshIndicator(
                    onRefresh: _pullRefresh,
                    child: ListView.builder(
                        physics: ClampingScrollPhysics(),
                        controller: _scrollController,
                        itemCount: notebookAPI.getCollection().data.length,
                        itemBuilder: (context, index) {
                          // int reverseIndex =
                          //     notebookAPI.getCollection().data.length -
                          //         1 -
                          //         index;
                          return AdvancedTransition(
                              child: (notebookAPI
                                      .getCollection()
                                      .data[index]
                                      .visible)
                                  ? ExperimentCard(
                                      onTap: onTap,
                                      experiment: notebookAPI
                                          .getCollection()
                                          .data[index])
                                  : SizedBox(height: 0));
                        }),
                  )))
        ],
      ),
    );
  }
}
