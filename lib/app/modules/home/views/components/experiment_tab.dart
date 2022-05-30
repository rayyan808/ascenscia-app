
import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/data/api/experiment_api.dart';
import 'package:elementa/app/data/api/notebooks/notebook_interface.dart';
import 'package:elementa/app/data/models/experiment_collection.dart';
import 'package:elementa/app/data/models/experiment_model.dart';
import 'package:elementa/app/modules/experiment/views/components/confirm_eln.dart';
import 'package:elementa/app/modules/home/controllers/home_controller.dart';
import 'package:elementa/app/modules/home/views/components/dropdown_button.dart';
import 'package:elementa/app/modules/home/views/components/experiment_card.dart';
import 'package:elementa/app/modules/home/views/components/filter_experiments_overlay.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:elementa/app/utilities/hex_color.dart';
import 'package:elementa/app/widgets/advanced_transition.dart';
import 'package:elementa/app/widgets/app_state_handler.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ExperimentTab extends StatelessWidget {
  final ExperimentCollection experimentCollection;
  final Function(ExperimentModel) onTap;
  final Function() getExperiments;
  final Function(Map<dynamic, String>) setQueryParameters;
  final Function() incrementCurrentPage;
  final Function() resetPageData;
  final LoadingState state;
  const ExperimentTab({required this.setQueryParameters, required this.resetPageData, required this.incrementCurrentPage, required this.experimentCollection, required this.onTap, required this.state, required this.getExperiments});
  
  @override
  Widget build(BuildContext context) {
    final ScrollController _scrollController = ScrollController();
    HomeController controller = Get.find<HomeController>();
    SettingsService settingsService = Get.find<SettingsService>();
    _scrollController.addListener(() {
      if(_scrollController.position.pixels >= _scrollController.position.maxScrollExtent){
        print('Reached end of the list. LOADING MORE EXPERIMENTS');
        incrementCurrentPage();
        getExperiments();
      }
    });
    
    return Container(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 12),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 260,
                child:
                TextFormField(
                  initialValue: "",
                  onChanged: (value) {
                    controller.filter = value;
                    controller.filterExperiments();
                  },
                  decoration: InputDecoration(
                      focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(5.0)),
                          borderSide: BorderSide(color: UiConstants.primaryColor)),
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
              SizedBox(
                width: 10,
              ),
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
                    borderRadius: BorderRadius.circular(10)
                ),
                child: IconButton(
                    onPressed: () {
                      settingsService.currentSettings.currentAPI == "ElabJournal" ? Get.dialog(FilterExperimentsOverlay(resetPageData: this.resetPageData, experimentCollection: this.experimentCollection, setQueryParameters: this.setQueryParameters,))
                          : print('nothing happenend');},
                    icon: Icon(Icons.filter_list,
                      color: UiConstants.secondaryColor,)),
              ),
            ],
          ),
          SizedBox(
            height: 10,
          ),
          Expanded(
              child: AppStateHandler(
                  state: state,
                  onRetry: () {  },
                  child: RefreshIndicator(
                    onRefresh: _pullRefresh,
                    child: ListView.builder(
                      controller: _scrollController,
                      itemCount: experimentCollection.data.length,
                      itemBuilder: (context, index) {
                        return AdvancedTransition(
                            child: (experimentCollection.data[index].visible) ? ExperimentCard(
                                onTap: onTap,
                                experiment: experimentCollection.data[index]) : SizedBox( height: 0)
                        );
                        }
                        ),
              )))
        ],
      ),
    );
  }

  Future<void> _pullRefresh() async {
    await Future.delayed(Duration(seconds: 1));
    getExperiments();
  }
}
