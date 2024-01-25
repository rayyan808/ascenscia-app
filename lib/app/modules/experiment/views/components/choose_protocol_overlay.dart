import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/modules/home/views/components/dropdown_button.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dropdown_search/dropdown_search.dart';

class ChooseProtocolOverlay extends StatefulWidget {
  @override
  State<ChooseProtocolOverlay> createState() =>
      _ChooseProtocolOverlayState();
}

class _ChooseProtocolOverlayState extends State<ChooseProtocolOverlay> {
  ExperimentController controller = Get.find<ExperimentController>();

  @override
  Widget build(BuildContext context) {
    List<String> protocolList = controller.protocolNamesList;
    String selected = protocolList[0];
    print(protocolList);

    return Scaffold(
      backgroundColor: Colors.black.withOpacity(0.7),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: Theme.of(context!).colorScheme.tertiary),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Switch Protocol",
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(color: Colors.white, fontSize: 24),
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Text(
                    "Available protocols",
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(color: Colors.white, fontSize: 18),
                  ),
                   SizedBox(
                    height: 10,
                  ),
                 DropdownSearch<String>(
                  items: protocolList,
                  selectedItem: protocolList[0],
                  onChanged: (String? selectedValue) {
                    selected = selectedValue!;
                  },
                ),
                  SizedBox(
                    height: 20,
                  ),
                  SizedBox(
                    height: 30,
                  ),
                  Row(
                    children: [
                      Expanded(
                          child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          primary: Theme.of(context).colorScheme.secondary,
                           shadowColor: Colors.transparent
                        ),
                        onPressed: () {
                          Get.back();
                        },
                        child: Text(
                          "Back".toUpperCase(),
                          style: Theme.of(context).textTheme.button,
                        ),
                      )),
                      SizedBox(
                        width: 5,
                      ),
                      Expanded(
                          child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          primary: Theme.of(context).colorScheme.primary,
                           shadowColor: Colors.transparent
                        ),
                        onPressed: () {
                          controller.switchProtocols(protocolList.indexOf(selected));
                          Get.back();
                        },
                        child: Text(
                          "Choose".toUpperCase(),
                          style: Theme.of(context).textTheme.button,
                        ),
                      )),
                    ],
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}