
import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/data/models/experiment_collection.dart';
import 'package:elementa/app/data/models/experiment_model.dart';
import 'package:elementa/app/modules/home/views/components/experiment_card.dart';
import 'package:elementa/app/utilities/hex_color.dart';
import 'package:elementa/app/widgets/advanced_transition.dart';
import 'package:elementa/app/widgets/app_state_handler.dart';
import 'package:flutter/material.dart';

class ExperimentTab extends StatelessWidget {
  final ExperimentCollection experimentCollection;
  final Function(ExperimentModel) onTap;
  final LoadingState state;
  const ExperimentTab({required this.experimentCollection, required this.onTap, required this.state});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20),
      child: Column(
        children: [
          TextFormField(
            decoration: InputDecoration(
                hintText: "Search",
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
                      )
                    ],
                  ),
                )),
          ),
          SizedBox(
            height: 20,
          ),
          Expanded(
              child: AppStateHandler(
                  state: state,
                  onRetry: () {  },
                  child: ListView.builder(
                      itemCount: experimentCollection.data.length,
                      itemBuilder: (context, index) {
                        return AdvancedTransition(
                            child: ExperimentCard(
                                onTap: onTap,
                                experiment: experimentCollection.data[index]));
                        }
                        ),
              ))
        ],
      ),
    );
  }
}
