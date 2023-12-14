import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/models/protocol_model.dart';
import 'package:ascenscia/app/data/models/sample_model.dart';
import 'package:ascenscia/app/data/models/state_model.dart';
import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/modules/experiment/views/components/mic_button.dart';
import 'package:ascenscia/app/modules/experiment/views/components/protocol_card.dart';
import 'package:ascenscia/app/modules/experiment/views/components/samples_card.dart';
import 'package:ascenscia/app/utilities/hex_color.dart';
import 'package:ascenscia/app/widgets/advanced_transition.dart';
import 'package:ascenscia/app/widgets/app_state_handler.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../ui_constants.dart';

class SamplesTab extends StatelessWidget {
  final List<SampleModel> samples;
  final StateModel stateModel;
  SamplesTab(
      {required this.samples,
        required this.stateModel,
      });
  @override
  Widget build(BuildContext context) {
    if (samples.length > 0) {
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
      else{
      return Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        // mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            height: 120,
          ),
          Container(
              padding: EdgeInsets.all(5),
              child: Icon(
                Icons.biotech,
                color: Theme.of(context).indicatorColor,
                size: 40,
              )),
          SizedBox(
            height: 20,
          ),
          Text(
            "No samples found.",
            style: TextStyle(color: Theme.of(context).indicatorColor),
          )
        ],
      );
    }

  }
}
