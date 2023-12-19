import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/api/notebook_api.dart';
import 'package:ascenscia/app/data/models/experiment_collection.dart';
import 'package:ascenscia/app/data/models/experiment_model.dart';
import 'package:ascenscia/app/modules/home/controllers/home_controller.dart';
import 'package:ascenscia/app/modules/home/views/components/experiment_card.dart';
import 'package:ascenscia/app/modules/home/views/components/filter_experiments_overlay.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/app/utilities/hex_color.dart';
import 'package:ascenscia/app/widgets/advanced_transition.dart';
import 'package:ascenscia/app/widgets/app_state_handler.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class ExperimentTab extends StatefulWidget {
  final Function(ExperimentModel) onTap;
  final Function() getExperiments;
  final LoadingState state;

  const ExperimentTab({
    required this.onTap,
    required this.state,
    required this.getExperiments,
  });

  @override
  State<ExperimentTab> createState() => _ExperimentTabState();
}

class _ExperimentTabState extends State<ExperimentTab> {
  @override
  Widget build(BuildContext context) {
    final ScrollController _scrollController = ScrollController();
    HomeController controller = Get.find<HomeController>();
    SettingsService settingsService = Get.find<SettingsService>();
    NotificationService notificationService = Get.find<NotificationService>();
    NotebookAPI notebookAPI = Get.find<NotebookAPI>();
    _scrollController.addListener(() {
        // print("Current Pixels: ${_scrollController.position.pixels}");
        // print("Max Scroll Extent: ${_scrollController.position.maxScrollExtent}");
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent) {
        if(controller.hasMoreExperiments){
          if(controller.loadingExperimentsForNewPage != true){
          controller.incrementCurrentPage();
          if (settingsService.getAPI() == "ElabJournal" ||
          settingsService.getAPI() == "RSpace") {
          debugPrint('Reached end of the list. LOADING MORE EXPERIMENTS');
          widget.getExperiments();
          }
        }
        }
      }
    });

    Future<void> _pullRefresh() async {
      // await Future.delayed(Duration(seconds: 1));
      controller.resetPageData();
      widget.getExperiments();
    }

    
    return Container(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 12),
      child: Column(
        children: [
          Container(padding: EdgeInsets.only(left: 5, right: 5, bottom: 10),
          child:
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                color: Theme.of(context).colorScheme.background,
                width:
                    MediaQuery.of(context).orientation == Orientation.landscape
                        ? MediaQuery.of(context).size.width * 0.87
                        : MediaQuery.of(context).size.width * 0.72,
                child: TextField(
                  onChanged: (value) {
                    if (value.length > 3) {
                      controller.filter = value;
                      if (settingsService.getAPI() == 'RSpace' ||
                          settingsService.getAPI() == 'ElabJournal') {
                        controller.searchExperiments(value);
                      } else {
                        controller.filterExperiments();
                      }
                    }
                    if (value.length == 0) {
                      controller.resetPageData();
                      controller.getExperiments();
                    }
                  },
                  decoration: InputDecoration(
                    fillColor: Theme.of(context).colorScheme.surface,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Theme.of(context).colorScheme.shadow, width: 0)
                    ),
                      labelStyle: Theme.of(context).textTheme.displaySmall,
                      hintText: "Search name",
                      prefixIcon: Container(
                        padding: EdgeInsets.only(left: 10),
                        height: 30,
                        width: 70,
                        child: Row(
                          children: [
                            Icon(
                              Icons.search,
                              color: Theme.of(context).colorScheme.secondary,
                            ),
                            SizedBox(
                              width: 10,
                            ),
                            Container(
                              height: 20,
                              width: 2,
                              color: Theme.of(context).colorScheme.secondary,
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
                    // boxShadow: [
                    //   BoxShadow(
                    //       color: Theme.of(context).colorScheme.shadow,
                    //       blurRadius: 1,
                    //       spreadRadius: 1,
                    //       offset: Offset(1, 1))
                    // ],
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(10)),
                child: IconButton(
                    onPressed: () {
                      settingsService.getAPI() == "ElabJournal"
                          ? Get.dialog(FilterExperimentsOverlay(
                              notebookAPI: notebookAPI,
                            ))
                          : debugPrint('No filters available for this connection');
                    },
                    icon: Icon(
                      Icons.filter_list,
                      color: Theme.of(context).colorScheme.secondary,
                    )),
              ),
            ],
          )),
          SizedBox(
            height: 10,
          ),
          Expanded(
              child: AppStateHandler(
                  state: widget.state,
                  onRetry: () {
                    controller.resetPageData();
                  },
                  child: RefreshIndicator(
                    onRefresh: _pullRefresh,
                    child: ListView.builder(
                        physics: ClampingScrollPhysics(),
                        controller: _scrollController,
                        itemCount: notebookAPI.getCollection().data.length +1,
                        itemBuilder: (context, index) {
                          if (index < notebookAPI.getCollection().data.length){
                            return AdvancedTransition(
                                child: (notebookAPI
                                        .getCollection()
                                        .data[index]
                                        .visible)
                                    ? ExperimentCard(
                                        onTap: widget.onTap,
                                        experiment: notebookAPI
                                            .getCollection()
                                            .data[index])
                                    : SizedBox(height: 0));
                          } else {
                            return Padding(padding: EdgeInsets.symmetric(vertical: 32),
                            child: Center(child: controller.hasMoreExperiments?
                            CircularProgressIndicator() : Text(
                        "No more experiments",
                        style: TextStyle(
                            color: Theme.of(context).indicatorColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 13),
                      )),);
                        }}),
                  )))
        ],
      ),
    );
  }
}
