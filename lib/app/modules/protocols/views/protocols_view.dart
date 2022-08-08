import 'package:elementa/app/data/models/protocol_model.dart';
import 'package:elementa/app/modules/home/views/components/experiment_card.dart';
import 'package:elementa/app/modules/protocols/controllers/protocols_controller.dart';
import 'package:elementa/app/modules/protocols/views/components/nested_protocol_card.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:elementa/app/widgets/advanced_transition.dart';
import 'package:elementa/app/widgets/app_state_handler.dart';
import 'package:elementa/app/widgets/main_app_bar.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';

class ProtocolsView extends GetView<ProtocolsController> {
  final ScrollController _scrollController = ScrollController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MainAppBAar(
        title: Text(
          'Choose protocol',
          style: Theme.of(context).textTheme.headline1,
        ),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: Colors.black,
          ),
          onPressed: () async {
            Get.back();
          },
        ), actions: [],
      ),
      body: GetBuilder<ProtocolsController>(
        builder: (controller) => Container(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 0),
          width: double.infinity,
          height: double.infinity,
          decoration:
              BoxDecoration(gradient: UiConstants.mainBackgroundGradient),
          child: Column(
            children: [
              SizedBox(
                height: 10,
              ),
              Expanded(
                child: ListView.builder(
                    controller: _scrollController,
                    itemCount: controller.nestedProtocols.length,
                    itemBuilder: (context, index) {
                      return AdvancedTransition(
                          child: NestedProtocolCard(
                              expJournalID: controller.nestedProtocols[index].expJournalID,
                              nestedProtocol: controller.nestedProtocols[index])
                      );
                    }
                ),
              )
            ],
          ))
      ),
    );
  }
}
