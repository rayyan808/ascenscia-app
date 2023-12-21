import 'package:ascenscia/app/data/models/experiment_model.dart';
import 'package:ascenscia/app/data/models/nested_protocols_model.dart';
import 'package:ascenscia/app/data/models/protocol_model.dart';
import 'package:ascenscia/app/data/models/settings_model.dart';
import 'package:ascenscia/app/modules/home/controllers/home_controller.dart';
import 'package:ascenscia/app/modules/protocols/controllers/protocols_controller.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/app/utilities/hex_color.dart';
import 'package:ascenscia/app/widgets/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NestedProtocolCard extends StatelessWidget {
  final SettingsService settingsService = Get.find<SettingsService>();
  final ProtocolModel nestedProtocol;
  final String expJournalID;
  final int index;
  final ProtocolsController controller = Get.find<ProtocolsController>();
  NestedProtocolCard({required this.nestedProtocol, required this.expJournalID, required this.index});
  @override
  Widget build(BuildContext context) {
    return InkWell(
        onTap: () => controller.onProtocolTap(index),
        child: Container(
          padding: EdgeInsets.only(bottom: 20),
          child: Stack(
              children: [
                Container(
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.fromLTRB(20, 20, 20, 20),
                    decoration: BoxDecoration(
                        // boxShadow: [
                        //   BoxShadow(
                        //       color: Theme.of(context).colorScheme.shadow,
                        //       blurRadius: 0.5,
                        //       spreadRadius: 0.5,
                        //       offset: Offset(1, 1))
                        // ],
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(20)
                    ),
                    child:
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              SizedBox(width: 250,
                                child: Text(
                                  "${nestedProtocol.name}",
                                  maxLines: 3,
                                  style: Theme.of(context)
                                      .textTheme
                                      .displayLarge!
                                      .copyWith(fontSize: 16),
                                ),
                              ),
                              SizedBox(height: 5,),
                              SizedBox(width: 250,
                                child: Text(
                                  "${nestedProtocol.expJournalID}",
                                  maxLines: 3,
                                  style: Theme.of(context)
                                      .textTheme
                                      .displayLarge!
                                      .copyWith(fontSize: 16),
                                ),
                              ),
                            ]
                        ),
                        // Image.asset(
                        //   "assets/images/elementa-icon.png",
                        //   fit: BoxFit.contain,
                        //   height: 40,
                        //   width: 40,
                        // ),
                      ],
                    ),
                  ),
                ),
              ]
          ),
        )
    );
  }
}
