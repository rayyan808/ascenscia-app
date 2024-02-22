import 'package:ascenscia/app/modules/protocols/controllers/protocols_controller.dart';
import 'package:ascenscia/app/modules/protocols/views/components/nested_protocol_card.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/app/widgets/advanced_transition.dart';
import 'package:ascenscia/app/widgets/main_app_bar.dart';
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
          style: Theme.of(context).textTheme.displayLarge,
        ),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: Theme.of(context).unselectedWidgetColor,
          ),
          onPressed: () async {
            Get.offAndToNamed(Routes.HOME);
          },
        ), actions: [],
      ),
      body: GetBuilder<ProtocolsController>(
        builder: (controller) => Container(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 0),
          width: double.infinity,
          height: double.infinity,
          decoration:
              BoxDecoration(color: Theme.of(context).colorScheme.background),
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
                              index : index,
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
