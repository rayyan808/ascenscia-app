import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/modules/help/views/components/experiment_help.dart';
import 'package:ascenscia/app/modules/help/views/components/table_help.dart';
import 'package:ascenscia/app/widgets/main_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/help_controller.dart';

class HelpView extends GetView<HelpController> {
  final HelpController helpController = Get.find<HelpController>();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MainAppBAar(
        title: Text(
          'Voice commands',
          style: Theme.of(context).textTheme.displayLarge,
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back,
              color: Theme.of(context).colorScheme.secondary),
          onPressed: () async {
            Get.back();
          },
        ),
        actions: [],
      ),
      body: controller.helpType == HelpType.experiment
          ? ExperimentHelp(helpController: helpController)
          : TableHelp(helpController: helpController),
    );
  }
}
