import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/data/models/protocol_model.dart';
import 'package:elementa/app/data/models/sample_model.dart';
import 'package:elementa/app/data/models/state_model.dart';
import 'package:elementa/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:elementa/app/modules/experiment/views/components/mic_button.dart';
import 'package:elementa/app/modules/experiment/views/components/protocol_card.dart';
import 'package:elementa/app/modules/experiment/views/components/samples_card.dart';
import 'package:elementa/app/utilities/hex_color.dart';
import 'package:elementa/app/widgets/advanced_transition.dart';
import 'package:elementa/app/widgets/app_state_handler.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SamplesTab extends StatelessWidget {
  final List<SampleModel> samples;
  final StateModel stateModel;
  SamplesTab(
      {required this.samples,
        required this.stateModel,
      });
  @override
  Widget build(BuildContext context) {

    return Column(
      children: [
        Expanded(
          child: Container(
            padding: EdgeInsets.all(20),
            child: Column(
              children: [
                Expanded(
                      child: Container(
                        padding: EdgeInsets.all(20),
                        child: ListView.builder(
                            itemCount: samples.length,
                            itemBuilder: (context, index) {
                              return AdvancedTransition(
                                  child: SampleCard(
                                      index: index,
                                      sample: samples[index]));
                            }),
                      ),
                    ),
                SizedBox(
                  height: 10,
                ),
              ],
            ),
          ),

        ),
      ],
    );
  }
}
