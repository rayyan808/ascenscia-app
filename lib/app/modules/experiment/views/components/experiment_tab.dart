import 'package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart';
import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/data/models/protocol_model.dart';
import 'package:elementa/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:elementa/app/modules/experiment/views/components/mic_button.dart';
import 'package:elementa/app/modules/experiment/views/components/protocol_card.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:elementa/app/utilities/hex_color.dart';
import 'package:elementa/app/widgets/advanced_transition.dart';
import 'package:elementa/app/widgets/app_state_handler.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ExperimentTab extends StatelessWidget {
  final List<ProtocolModel> protocols;
  final int selectedProtocol;
  final LoadingState loadingstate;
  final Function() getProtocols;
  final Function() overrideWakeword;
  ExperimentTab(
      {required this.protocols,
      required this.selectedProtocol,
      required this.loadingstate,
      required this.getProtocols,
      required this.overrideWakeword});
  @override
  Widget build(BuildContext context) {
    ExperimentController experimentController = Get.find<ExperimentController>();

    return GestureDetector(
        onHorizontalDragStart: (details) {
          // Note: Sensitivity is integer used when you don't want to mess up vertical drag
            experimentController.flipView();
        },
      child:
      experimentController.singleView == true?
      Column(
      children: [
        Expanded(
          child: Container(
            padding: EdgeInsets.all(20),
            child: Column(
              children: [
                Expanded(
                    child: AppStateHandler(
                  state: loadingstate,
                  onRetry: getProtocols,
                  child: Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                        boxShadow: [
                          BoxShadow(
                              color: Colors.grey.withOpacity(0.6),
                              spreadRadius: 1,
                              blurRadius: 5)
                        ],
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10)),
                    child: ListView.builder(
                        itemCount: protocols.length,
                        itemBuilder: (context, index) {
                          return AdvancedTransition(
                              child: ProtocolCard(
                                  isActive: index == selectedProtocol,
                                  protocol: protocols[index],
                                  index: index));
                        }
                        ),

                  ),
                )),
                SizedBox(
                  height: 20,
                ),
                //MicButton(),
                // FloatingActionButton(
                // onPressed: () async{
                //   if (_micWorking) return;
                //   //overrideWakeword,
                // },
                // tooltip: 'mic',
                // backgroundColor: UiConstants.primaryColor,
                // child: _micWorking ? CircularProgressIndicator(color: Colors.white) : Icon(Icons.mic),
                // ),
              ],
            ),
          ),

        ),
      ],
    ): Column(
        children: [
          Expanded(
            child: Container(
              padding: EdgeInsets.all(20),
              child: Column(
                children: [
                  Expanded(
                      child: AppStateHandler(
                        state: loadingstate,
                        onRetry: getProtocols,
                        child: Container(
                          padding: EdgeInsets.all(20),
                          decoration: BoxDecoration(
                              boxShadow: [
                                BoxShadow(
                                    color: Colors.grey.withOpacity(0.6),
                                    spreadRadius: 1,
                                    blurRadius: 5)
                              ],
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10)),
                          child: selectedProtocol >= 0 ? Center(
                            child: Text(
   '${protocols[selectedProtocol].description}',
    style: Theme.of(context)
                              .textTheme
                              .headline1!
                              .copyWith(fontSize: 18),
                        )) : Text ("this is akward"),
                          ),

                        ),
                      ),
                  SizedBox(
                    height: 20,
                  ),
                  //MicButton(),
                  // FloatingActionButton(
                  // onPressed: () async{
                  //   if (_micWorking) return;
                  //   //overrideWakeword,
                  // },
                  // tooltip: 'mic',
                  // backgroundColor: UiConstants.primaryColor,
                  // child: _micWorking ? CircularProgressIndicator(color: Colors.white) : Icon(Icons.mic),
                  // ),
                ],
              ),
            ),

          ),
        ],
      ),
    );
  }
}
