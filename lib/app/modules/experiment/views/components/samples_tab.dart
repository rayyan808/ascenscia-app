import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/data/models/protocol_model.dart';
import 'package:elementa/app/modules/experiment/views/components/mic_button.dart';
import 'package:elementa/app/modules/experiment/views/components/protocol_card.dart';
import 'package:elementa/app/utilities/hex_color.dart';
import 'package:elementa/app/widgets/advanced_transition.dart';
import 'package:elementa/app/widgets/app_state_handler.dart';
import 'package:flutter/material.dart';

class SamplesTab extends StatelessWidget {
  //final List<SampleModel> samples;
  final LoadingState loadingstate;
  SamplesTab(
      {//required this.samples,
        required this.loadingstate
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
                    child: AppStateHandler(
                      state: loadingstate,
                      onRetry: () => {
                        print('yeah')
                      },
                      child: Container(
                        padding: EdgeInsets.all(20),
                        decoration: BoxDecoration(
                            boxShadow: [
                              BoxShadow(
                                  color: HexColor("#efefef"),
                                  spreadRadius: 1,
                                  blurRadius: 1)
                            ],
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10)),
                        // child: ListView.builder(
                        //     itemCount: samples.length,
                        //     itemBuilder: (context, index) {
                        //       return AdvancedTransition(
                        //           child: SamplesCard(
                        //               protocol: samples[index]));
                        //     }),
                      ),
                    )),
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
