import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/models/experiment_collection.dart';
import 'package:ascenscia/app/data/models/experiment_model.dart';
import 'package:ascenscia/app/modules/home/controllers/home_controller.dart';
import 'package:ascenscia/app/modules/home/views/components/experiment_card.dart';
import 'package:ascenscia/app/modules/home/views/nested_filter_overlay.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/widgets/advanced_transition.dart';
import 'package:ascenscia/app/widgets/app_state_handler.dart';
import 'package:flutter/material.dart';

class ExperimentTab extends StatefulWidget {
  final HomeController homeController;
  final SettingsService settingsService;
  final NotificationService notificationService;
  final Function(ExperimentModel) onTap;
  final Function(String? query) getExperiments;
  final LoadingState state;

  const ExperimentTab({
    required this.homeController,
    required this.settingsService,
    required this.notificationService,
    required this.onTap,
    required this.state,
    required this.getExperiments,
  });

  @override
  State<ExperimentTab> createState() => _ExperimentTabState();
}

class _ExperimentTabState extends State<ExperimentTab> {
  var _textEditingController = TextEditingController();
  late HomeController homeController;
  late SettingsService settingsService;
  late NotificationService notificationService;

  @override
  void initState() {
    homeController = widget.homeController;
    settingsService = widget.settingsService;
    notificationService = widget.notificationService;
    _textEditingController.text = homeController.filter;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final ScrollController _scrollController = ScrollController();
    ExperimentCollection experimentCollection =
        homeController.finalExperimentCollection;
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent) {
        if (homeController.hasMoreExperiments) {
          if (homeController.loadingExperimentsForNewPage != true) {
            homeController.incrementCurrentPage();
            if (homeController.currentAPI == "ElabJournal" ||
                homeController.currentAPI == "RSpace" ||
                homeController.currentAPI == "Biovia" ||
                homeController.currentAPI == "ElabFTW" ||
                homeController.currentAPI == "SciNote" ||
                homeController.currentAPI == "LabFolder" ||
                homeController.currentAPI == "LabGuru") {
              debugPrint('Reached end of the list. LOADING MORE EXPERIMENTS');
              widget.getExperiments(null);
            }
          }
        }
      }
    });

    Future<void> _pullRefresh() async {
      homeController.refreshPageData();
      homeController.resetPageData();
      homeController.getExperiments(null);
    }

    return Container(
      padding: EdgeInsets.fromLTRB(18, 10, 18, 12),
      child: Column(
        children: [
          Container(
              padding: EdgeInsets.only(left: 5, right: 5, bottom: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Container(
                      color: Theme.of(context).colorScheme.background,
                      child: TextFormField(
                        controller: _textEditingController,
                        onChanged: (value) {
                          homeController.filter = value;
                          if (value.length > 3) {
                            if (homeController.currentAPI == 'RSpace' ||
                                homeController.currentAPI == 'ElabJournal' ||
                                homeController.currentAPI == 'LabFolder' ||
                                homeController.currentAPI == 'ElabFTW' ||
                                homeController.currentAPI == 'LabGuru') {
                              homeController.getExperiments(value);
                            } else {
                              homeController.filterExperiments();
                            }
                          }
                          if (value.length == 0) {
                            homeController.resetPageData();
                            homeController.getExperiments(null);
                          }
                        },
                        decoration: InputDecoration(
                            fillColor: Theme.of(context).colorScheme.surface,
                            enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(
                                    color: Theme.of(context).colorScheme.shadow,
                                    width: 0.1)),
                            labelStyle: Theme.of(context)
                                .textTheme
                                .labelLarge!
                                .copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .secondary),
                            hintText: "Search name",
                            suffixIcon: Padding(
                                padding: EdgeInsetsDirectional.only(end: 12.0),
                                child: Visibility(
                                    visible: homeController.filter.length > 0
                                        ? true
                                        : false,
                                    child: IconButton(
                                        icon: Icon(Icons.close),
                                        onPressed: () => {
                                              homeController.filter.length > 0
                                                  ? {
                                                      _textEditingController
                                                          .clear(),
                                                      homeController.filter =
                                                          "",
                                                      homeController
                                                          .resetPageData(),
                                                      homeController
                                                          .getExperiments(null)
                                                    }
                                                  : ()
                                            }))),
                            prefixIcon: Container(
                              padding: EdgeInsets.only(left: 10),
                              height: 30,
                              width: 70,
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.search,
                                    color:
                                        Theme.of(context).colorScheme.secondary,
                                  ),
                                  SizedBox(
                                    width: 10,
                                  ),
                                  Container(
                                    height: 20,
                                    width: 2,
                                    color:
                                        Theme.of(context).colorScheme.secondary,
                                  ),
                                ],
                              ),
                            )),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 10,
                  ),
                  Visibility(
                    visible: homeController.currentAPI == "ElabJournal" ||
                            homeController.currentAPI == "SciNote" ||
                            homeController.currentAPI == "LabGuru" ||
                            homeController.currentAPI == "ClickUp"
                        ? true
                        : false,
                    child: Container(
                      width: 50,
                      height: 60,
                      decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(10)),
                      child: IconButton(
                        onPressed: () {
                          print(homeController.loadingState);
                          print("PRESSED OVERLAY");
                          if (homeController.loadingState ==
                                  LoadingState.done ||
                              homeController.loadingState ==
                                  LoadingState.empty) {
                            if (homeController.currentAPI == "ElabJournal") {
                              showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return NestedFilterOverlay(
                                    homeController: homeController,
                                    notificationService: notificationService,
                                    settingsService: settingsService,
                                    filters: [
                                      FilterType.group,
                                      FilterType.project,
                                      FilterType.study
                                    ],
                                  );
                                },
                              );
                            } else if (homeController.currentAPI == "SciNote") {
                              showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return NestedFilterOverlay(
                                    homeController: homeController,
                                    notificationService: notificationService,
                                    settingsService: settingsService,
                                    filters: [
                                      FilterType.team,
                                      FilterType.project,
                                      FilterType.experiment
                                    ],
                                  );
                                },
                              );
                            } else if (homeController.currentAPI == "ClickUp") {
                              showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return NestedFilterOverlay(
                                    homeController: homeController,
                                    notificationService: notificationService,
                                    settingsService: settingsService,
                                    filters: [
                                      FilterType.team,
                                      FilterType.space,
                                      FilterType.folder,
                                      FilterType.list
                                    ],
                                  );
                                },
                              );
                            } else if (homeController.currentAPI == "LabGuru") {
                              showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return NestedFilterOverlay(
                                    homeController: homeController,
                                    notificationService: notificationService,
                                    settingsService: settingsService,
                                    filters: [
                                      FilterType.project,
                                    ],
                                  );
                                },
                              );
                            } else {
                              print('No filters available for this connection');
                            }
                          }
                        },
                        icon: Icon(
                          Icons.filter_list,
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                      ),
                    ),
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
                    homeController.resetPageData();
                    homeController.getExperiments(null);
                  },
                  child: RefreshIndicator(
                    onRefresh: _pullRefresh,
                    child: ListView.builder(
                        physics: AlwaysScrollableScrollPhysics(),
                        controller: _scrollController,
                        itemCount: experimentCollection.data.length + 1,
                        itemBuilder: (context, index) {
                          if (index < experimentCollection.data.length) {
                            return AdvancedTransition(
                                child: (experimentCollection
                                        .data[index].visible)
                                    ? ExperimentCard(
                                        onTap: widget.onTap,
                                        experiment:
                                            experimentCollection.data[index],
                                        settingsService: settingsService,
                                        homeController: homeController,
                                      )
                                    : SizedBox(height: 0));
                          } else {
                            return Padding(
                              padding: EdgeInsets.symmetric(vertical: 32),
                              child: Center(
                                  child: homeController.hasMoreExperiments
                                      ? CircularProgressIndicator()
                                      : Text(
                                          "No more experiments",
                                          style: TextStyle(
                                              color: Theme.of(context)
                                                  .indicatorColor,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13),
                                        )),
                            );
                          }
                        }),
                  )))
        ],
      ),
    );
  }
}

