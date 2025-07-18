import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/models/experiment_collection.dart';
import 'package:ascenscia/app/modules/home/controllers/home_controller.dart';
import 'package:ascenscia/app/modules/home/views/nested_filter_dropdown.dart';
import 'package:ascenscia/app/routes/app_routes.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:flutter/material.dart';

class NestedFilterOverlay extends StatefulWidget {
  final HomeController homeController;
  final NotificationService notificationService;
  final SettingsService settingsService;
  final List<FilterType>? filters;

  const NestedFilterOverlay({
    required this.homeController,
    required this.notificationService,
    required this.settingsService,
    this.filters,
  });

  @override
  State<NestedFilterOverlay> createState() => _NestedFilterOverlayState();
}

class _NestedFilterOverlayState extends State<NestedFilterOverlay> {
  late HomeController homeController;
  late NotificationService notificationService;
  late SettingsService settingsService;
  late ExperimentCollection experimentCollection;
  late List<FilterType> filters;
  late FilterType? currentFilter;

  late List<String> groupList;
  late List<String> projectList;
  late List<String> studyList;
  late List<String> experimentList;
  late List<String> teamList;
  late List<String> clickUpSpaceList;
  late List<String> clickUpFolderList;
  late List<String> clickUpListList;

  String projectFilter = "";
  String teamFilter = "";
  String groupFilter = "";
  String studyFilter = "";
  String experimentFilter = "";
  String spaceFilter = "";
  String folderFilter = "";
  String listFilter = "";

  @override
  void initState() {
    homeController = widget.homeController;
    notificationService = widget.notificationService;
    experimentCollection = homeController.finalExperimentCollection;
    settingsService = widget.settingsService;
    filters = widget.filters ?? [];
    currentFilter = widget.filters?[0];

    if (currentFilter == FilterType.team) {
      teamList = experimentCollection.teams.values.toList();
      teamFilter = teamList.first;
    } else if (currentFilter == FilterType.project) {
      projectList = homeController.currentAPI == "SciNote"
          ? [...experimentCollection.projects.values]
          : ['Any', ...experimentCollection.projects.values];
      projectFilter = projectList.first;
    } else if (currentFilter == FilterType.study) {
      studyList = ['Any', ...experimentCollection.studies.values];
      studyFilter = studyList.first;
    } else if (currentFilter == FilterType.experiment) {
      experimentList = experimentCollection.sciNoteExperiments.values.toList();
      experimentFilter = experimentList.first;
    } else if (currentFilter == FilterType.group) {
      groupList = experimentCollection.groups.values.toList();
      groupFilter = groupList.first;
    } else if (currentFilter == FilterType.space) {
        clickUpSpaceList = experimentCollection.spaces.values.toList();
        spaceFilter = clickUpSpaceList.first;
    } else if (currentFilter == FilterType.folder) {
        clickUpFolderList = experimentCollection.folders.values.toList();
        folderFilter = clickUpFolderList.first;
    } else if (currentFilter == FilterType.list) {
        clickUpListList = experimentCollection.lists.values.toList();
        listFilter = clickUpListList.first;
    }

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black.withOpacity(0.7),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: Theme.of(context).colorScheme.tertiary),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Filters",
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(color: Colors.white, fontSize: 24),
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Text(
                    widget.filters!.first.name.toUpperCase(),
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(color: Colors.white, fontSize: 18),
                  ),
                  if (FilterType.group == filters.first)
                    NestedFilterDropdown(
                      dropDownitems: groupList,
                      identifier: widget.filters!.first.name,
                      homeController: homeController,
                      onChanged: (String? filterValue) {
                        groupFilter = filterValue!;
                      },
                    ),
                  if (FilterType.project == filters.first)
                    NestedFilterDropdown(
                      dropDownitems: projectList,
                      identifier: widget.filters!.first.name,
                      homeController: homeController,
                      onChanged: (String? filterValue) {
                        projectFilter = filterValue!;
                      },
                    ),
                  if (FilterType.study == filters.first)
                    NestedFilterDropdown(
                      dropDownitems: studyList,
                      identifier: widget.filters!.first.name,
                      homeController: homeController,
                      onChanged: (String? filterValue) {
                        studyFilter = filterValue!;
                      },
                    ),
                  if (FilterType.team == filters.first)
                    NestedFilterDropdown(
                      dropDownitems: teamList,
                      identifier: widget.filters!.first.name,
                      homeController: homeController,
                      onChanged: (String? filterValue) {
                        teamFilter = filterValue!;
                      },
                    ),
                  if (FilterType.experiment == filters.first)
                    NestedFilterDropdown(
                        dropDownitems: experimentList,
                        identifier: widget.filters!.first.name,
                        homeController: homeController,
                        onChanged: (String? filterValue) {
                          experimentFilter = filterValue!;
                        }),
                  if (FilterType.space == filters.first)
                    NestedFilterDropdown(
                      dropDownitems: clickUpSpaceList,
                      identifier: "Space",
                      homeController: homeController,
                      onChanged: (String? filterValue) {
                        spaceFilter = filterValue!;
                      },
                    ),
                  if (FilterType.folder == filters.first)
                    NestedFilterDropdown(
                      dropDownitems: clickUpFolderList,
                      identifier: "Folder",
                      homeController: homeController,
                      onChanged: (String? filterValue) {
                        folderFilter = filterValue!;
                      },
                    ),
                  if (FilterType.list == filters.first)
                    NestedFilterDropdown(
                      dropDownitems: clickUpListList,
                      identifier: "List",
                      homeController: homeController,
                      onChanged: (String? filterValue) {
                        listFilter = filterValue!;
                      },
                    ),
                  SizedBox(
                    height: 20,
                  ),
                  SizedBox(
                    height: 30,
                  ),
                  Row(
                    children: [
                      Expanded(
                          child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor:
                                Theme.of(context).colorScheme.shadow,
                            shadowColor: Colors.transparent),
                        onPressed: () {
                          // filters.add;
                          filters.insert(0, currentFilter!);
                          Navigator.pop(context);
                        },
                        child: Text(
                          "Back".toUpperCase(),
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                      )),
                      SizedBox(
                        width: 5,
                      ),
                      Expanded(
                          child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor:
                                Theme.of(context).colorScheme.primary,
                            shadowColor: Colors.transparent),
                        onPressed: () async {
                          switch (currentFilter) {
                            case FilterType.group:
                              await homeController.setQueryParameters({
                                'group': groupFilter,
                              });
                              break;
                            case FilterType.team:
                              await homeController
                                  .setQueryParameters({'team': teamFilter});
                              break;
                            case FilterType.project:
                              await homeController.setQueryParameters(
                                  {'project': projectFilter});
                              break;
                            case FilterType.study:
                              await homeController
                                  .setQueryParameters({'study': studyFilter});
                              break;
                            case FilterType.experiment:
                              await homeController.setQueryParameters(
                                  {'experiment': experimentFilter});
                              break;
                            case FilterType.space:
                              await homeController.setQueryParameters({'space': spaceFilter});
                              break;
                            case FilterType.folder:
                              await homeController.setQueryParameters({'folder': folderFilter});
                              break;
                            case FilterType.list:
                              await homeController.setQueryParameters({'list': listFilter});
                              break;
                            default:
                          }

                          filters.removeAt(0);

                          if (filters.isNotEmpty) {
                            showDialog(
                              context: context,
                              builder: (BuildContext context) {
                                return NestedFilterOverlay(
                                  homeController: homeController,
                                  notificationService: notificationService,
                                  settingsService: settingsService,
                                  filters: filters,
                                );
                              },
                            );
                          } else {
                            homeController.resetPageData();
                            homeController.getExperiments(null);

                            Navigator.of(context)
                                .popUntil(ModalRoute.withName(Routes.HOME));
                          }
                        },
                        child: filters.length > 1
                            ? Text(
                                "Next".toUpperCase(),
                                style: Theme.of(context).textTheme.labelLarge,
                              )
                            : Text(
                                "Apply".toUpperCase(),
                                style: Theme.of(context).textTheme.labelLarge,
                              ),
                      )),
                    ],
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
