import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/models/experiment_collection.dart';
import 'package:ascenscia/app/modules/home/controllers/home_controller.dart';
import 'package:ascenscia/app/modules/home/views/nested_filter_dropdown.dart';
import 'package:ascenscia/app/modules/home/views/components/filter_loading_overlay.dart';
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

  List<String> groupList = [];
  List<String> projectList = [];
  List<String> studyList = [];
  List<String> experimentList = [];
  List<String> teamList = [];
  List<String> clickUpSpaceList = [];
  List<String> clickUpFolderList = [];
  List<String> clickUpListList = [];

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
    currentFilter =
        widget.filters?.isNotEmpty == true ? widget.filters![0] : null;

    if (currentFilter == FilterType.team) {
      teamList = experimentCollection.teams.values.toList();
      if (teamList.isNotEmpty) {
        teamFilter = teamList.first;
      }
    } else if (currentFilter == FilterType.project) {
      projectList = homeController.currentAPI == "SciNote"
          ? [...experimentCollection.projects.values]
          : ['Any', ...experimentCollection.projects.values];
      if (projectList.isNotEmpty) {
        projectFilter = projectList.first;
      }
    } else if (currentFilter == FilterType.study) {
      studyList = ['Any', ...experimentCollection.studies.values];
      if (studyList.isNotEmpty) {
        studyFilter = studyList.first;
      }
    } else if (currentFilter == FilterType.experiment) {
      experimentList = experimentCollection.sciNoteExperiments.values.toList();
      if (experimentList.isNotEmpty) {
        experimentFilter = experimentList.first;
      }
    } else if (currentFilter == FilterType.group) {
      groupList = experimentCollection.groups.values.toList();
      if (groupList.isNotEmpty) {
        groupFilter = groupList.first;
      }
    } else if (currentFilter == FilterType.space) {
      clickUpSpaceList = experimentCollection.spaces.values.toList();
      if (clickUpSpaceList.isNotEmpty) {
        spaceFilter = clickUpSpaceList.first;
      }
    } else if (currentFilter == FilterType.folder) {
      clickUpFolderList = experimentCollection.folders.values.toList();
      if (clickUpFolderList.isNotEmpty) {
        folderFilter = clickUpFolderList.first;
      }
    } else if (currentFilter == FilterType.list) {
      clickUpListList = experimentCollection.lists.values.toList();
      if (clickUpListList.isNotEmpty) {
        listFilter = clickUpListList.first;
      }
    }

    super.initState();
    _updateFilterData();
  }

  void _updateFilterData() {
    // Update the experiment collection reference
    experimentCollection = homeController.finalExperimentCollection;

    // Re-initialize the current filter data
    if (currentFilter == FilterType.team) {
      teamList = experimentCollection.teams.values.toList();
      if (teamList.isNotEmpty && teamFilter.isEmpty) {
        teamFilter = teamList.first;
      }
    } else if (currentFilter == FilterType.project) {
      projectList = homeController.currentAPI == "SciNote"
          ? [...experimentCollection.projects.values]
          : ['Any', ...experimentCollection.projects.values];
      if (projectList.isNotEmpty && projectFilter.isEmpty) {
        projectFilter = projectList.first;
      }
    } else if (currentFilter == FilterType.study) {
      studyList = ['Any', ...experimentCollection.studies.values];
      if (studyList.isNotEmpty && studyFilter.isEmpty) {
        studyFilter = studyList.first;
      }
    } else if (currentFilter == FilterType.experiment) {
      experimentList = experimentCollection.sciNoteExperiments.values.toList();
      if (experimentList.isNotEmpty && experimentFilter.isEmpty) {
        experimentFilter = experimentList.first;
      }
    } else if (currentFilter == FilterType.group) {
      groupList = experimentCollection.groups.values.toList();
      if (groupList.isNotEmpty && groupFilter.isEmpty) {
        groupFilter = groupList.first;
      }
    } else if (currentFilter == FilterType.space) {
      clickUpSpaceList = experimentCollection.spaces.values.toList();
      if (clickUpSpaceList.isNotEmpty && spaceFilter.isEmpty) {
        spaceFilter = clickUpSpaceList.first;
      }
    } else if (currentFilter == FilterType.folder) {
      clickUpFolderList = experimentCollection.folders.values.toList();
      if (clickUpFolderList.isNotEmpty && folderFilter.isEmpty) {
        folderFilter = clickUpFolderList.first;
      }
    } else if (currentFilter == FilterType.list) {
      clickUpListList = experimentCollection.lists.values.toList();
      if (clickUpListList.isNotEmpty && listFilter.isEmpty) {
        listFilter = clickUpListList.first;
      }
    }
  }

  void _initializeFilterForType(FilterType filterType) {
    currentFilter = filterType;
    experimentCollection = homeController.finalExperimentCollection;

    // Clear all filter values
    teamFilter = "";
    projectFilter = "";
    studyFilter = "";
    experimentFilter = "";
    groupFilter = "";
    spaceFilter = "";
    folderFilter = "";
    listFilter = "";

    // Initialize the specific filter type
    if (filterType == FilterType.team) {
      teamList = experimentCollection.teams.values.toList();
      if (teamList.isNotEmpty) {
        teamFilter = teamList.first;
      }
    } else if (filterType == FilterType.project) {
      projectList = homeController.currentAPI == "SciNote"
          ? [...experimentCollection.projects.values]
          : ['Any', ...experimentCollection.projects.values];
      if (projectList.isNotEmpty) {
        projectFilter = projectList.first;
      }
    } else if (filterType == FilterType.study) {
      studyList = ['Any', ...experimentCollection.studies.values];
      if (studyList.isNotEmpty) {
        studyFilter = studyList.first;
      }
    } else if (filterType == FilterType.experiment) {
      experimentList = experimentCollection.sciNoteExperiments.values.toList();
      if (experimentList.isNotEmpty) {
        experimentFilter = experimentList.first;
      }
    } else if (filterType == FilterType.group) {
      groupList = experimentCollection.groups.values.toList();
      if (groupList.isNotEmpty) {
        groupFilter = groupList.first;
      }
    } else if (filterType == FilterType.space) {
      clickUpSpaceList = experimentCollection.spaces.values.toList();
      if (clickUpSpaceList.isNotEmpty) {
        spaceFilter = clickUpSpaceList.first;
      }
    } else if (filterType == FilterType.folder) {
      clickUpFolderList = experimentCollection.folders.values.toList();
      if (clickUpFolderList.isNotEmpty) {
        folderFilter = clickUpFolderList.first;
      }
    } else if (filterType == FilterType.list) {
      clickUpListList = experimentCollection.lists.values.toList();
      if (clickUpListList.isNotEmpty) {
        listFilter = clickUpListList.first;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: homeController,
      builder: (context, child) {
        // Update filter data when loading completes
        if (homeController.filterLoadingState == LoadingState.done) {
          _updateFilterData();
        }

        // Show loading overlay if filter is loading
        if (homeController.filterLoadingState == LoadingState.waiting) {
          String filterType = currentFilter?.name.toUpperCase() ?? "FILTER";
          return FilterLoadingOverlay(filterType: filterType);
        }

        // Don't show the dialog if there are no filters or no current filter
        if (filters.isEmpty || currentFilter == null) {
          return Container(); // Return empty container if no filters
        }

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
                        (widget.filters?.isNotEmpty == true
                                ? widget.filters!.first.name
                                : "FILTER")
                            .toUpperCase(),
                        style: Theme.of(context)
                            .textTheme
                            .displayLarge!
                            .copyWith(color: Colors.white, fontSize: 18),
                      ),
                      if (filters.isNotEmpty &&
                          FilterType.group == filters.first &&
                          groupList.isNotEmpty)
                        NestedFilterDropdown(
                          dropDownitems: groupList,
                          identifier: widget.filters?.isNotEmpty == true
                              ? widget.filters!.first.name
                              : "Group",
                          homeController: homeController,
                          onChanged: (String? filterValue) {
                            groupFilter = filterValue!;
                          },
                        ),
                      if (filters.isNotEmpty &&
                          FilterType.project == filters.first &&
                          projectList.isNotEmpty)
                        NestedFilterDropdown(
                          dropDownitems: projectList,
                          identifier: widget.filters?.isNotEmpty == true
                              ? widget.filters!.first.name
                              : "Project",
                          homeController: homeController,
                          onChanged: (String? filterValue) {
                            projectFilter = filterValue!;
                          },
                        ),
                      if (filters.isNotEmpty &&
                          FilterType.study == filters.first &&
                          studyList.isNotEmpty)
                        NestedFilterDropdown(
                          dropDownitems: studyList,
                          identifier: widget.filters?.isNotEmpty == true
                              ? widget.filters!.first.name
                              : "Study",
                          homeController: homeController,
                          onChanged: (String? filterValue) {
                            studyFilter = filterValue!;
                          },
                        ),
                      if (filters.isNotEmpty &&
                          FilterType.team == filters.first &&
                          teamList.isNotEmpty)
                        NestedFilterDropdown(
                          dropDownitems: teamList,
                          identifier: widget.filters?.isNotEmpty == true
                              ? widget.filters!.first.name
                              : "Team",
                          homeController: homeController,
                          onChanged: (String? filterValue) {
                            teamFilter = filterValue!;
                          },
                        ),
                      if (filters.isNotEmpty &&
                          FilterType.experiment == filters.first &&
                          experimentList.isNotEmpty)
                        NestedFilterDropdown(
                            dropDownitems: experimentList,
                            identifier: widget.filters?.isNotEmpty == true
                                ? widget.filters!.first.name
                                : "Experiment",
                            homeController: homeController,
                            onChanged: (String? filterValue) {
                              experimentFilter = filterValue!;
                            }),
                      if (filters.isNotEmpty &&
                          FilterType.space == filters.first &&
                          clickUpSpaceList.isNotEmpty)
                        NestedFilterDropdown(
                          dropDownitems: clickUpSpaceList,
                          identifier: "Space",
                          homeController: homeController,
                          onChanged: (String? filterValue) {
                            spaceFilter = filterValue!;
                          },
                        ),
                      if (filters.isNotEmpty &&
                          FilterType.folder == filters.first &&
                          clickUpFolderList.isNotEmpty)
                        NestedFilterDropdown(
                          dropDownitems: clickUpFolderList,
                          identifier: "Folder",
                          homeController: homeController,
                          onChanged: (String? filterValue) {
                            folderFilter = filterValue!;
                          },
                        ),
                      if (filters.isNotEmpty &&
                          FilterType.list == filters.first &&
                          clickUpListList.isNotEmpty)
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
                            onPressed: homeController.filterLoadingState ==
                                    LoadingState.waiting
                                ? null
                                : () async {
                                    switch (currentFilter) {
                                      case FilterType.group:
                                        await homeController
                                            .setQueryParameters({
                                          'group': groupFilter,
                                        });
                                        break;
                                      case FilterType.team:
                                        await homeController.setQueryParameters(
                                            {'team': teamFilter});
                                        break;
                                      case FilterType.project:
                                        await homeController.setQueryParameters(
                                            {'project': projectFilter});
                                        break;
                                      case FilterType.study:
                                        await homeController.setQueryParameters(
                                            {'study': studyFilter});
                                        break;
                                      case FilterType.experiment:
                                        await homeController.setQueryParameters(
                                            {'experiment': experimentFilter});
                                        break;
                                      case FilterType.space:
                                        await homeController.setQueryParameters(
                                            {'space': spaceFilter});
                                        break;
                                      case FilterType.folder:
                                        await homeController.setQueryParameters(
                                            {'folder': folderFilter});
                                        break;
                                      case FilterType.list:
                                        await homeController.setQueryParameters(
                                            {'list': listFilter});
                                        break;
                                      default:
                                    }

                                    filters.removeAt(0);

                                    if (filters.isNotEmpty) {
                                      // Wait for the loading to complete before showing next dialog
                                      while (
                                          homeController.filterLoadingState ==
                                              LoadingState.waiting) {
                                        await Future.delayed(
                                            Duration(milliseconds: 50));
                                      }

                                      showDialog(
                                        context: context,
                                        builder: (BuildContext context) {
                                          return NestedFilterOverlay(
                                            homeController: homeController,
                                            notificationService:
                                                notificationService,
                                            settingsService: settingsService,
                                            filters: filters,
                                          );
                                        },
                                      );
                                    } else {
                                      homeController.resetPageData();
                                      homeController.getExperiments(null);

                                      Navigator.of(context).popUntil(
                                          ModalRoute.withName(Routes.HOME));
                                    }
                                  },
                            child: homeController.filterLoadingState ==
                                    LoadingState.waiting
                                ? Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                            Theme.of(context)
                                                .colorScheme
                                                .onPrimary,
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        "Loading...",
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelLarge
                                            ?.copyWith(
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .onPrimary,
                                            ),
                                      ),
                                    ],
                                  )
                                : filters.length > 1
                                    ? Text(
                                        "Next".toUpperCase(),
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelLarge,
                                      )
                                    : Text(
                                        "Apply".toUpperCase(),
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelLarge,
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
      },
    );
  }
}
