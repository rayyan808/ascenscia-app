import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/services/elementa_service.dart';
import 'package:ascenscia/app/services/notes_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/main.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class CalculationOverlay extends StatefulWidget {
  final ExperimentController experimentController;
  final String calculationText;

  CalculationOverlay({required this.experimentController, required this.calculationText});
 @override
  _CalculationOverlayState createState() => _CalculationOverlayState();
}



class _CalculationOverlayState extends State<CalculationOverlay> {

   @override
  void initState() {
    super.initState();
    // Close the overlay after 5 seconds
    Future.delayed(Duration(seconds: 5), () {
      if (mounted) {
        Navigator.of(context).pop();
      }
    });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black.withOpacity(0.7),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child:
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Stack(children: [
                  Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: Theme.of(context).colorScheme.tertiary),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          height: 15,
                        ),
                        Text(
                          "Your calculation",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(color: Colors.white, fontSize: 24),
                        ),
                        SizedBox(
                          height: 10,
                        ),
                        Text(
                          "${widget.calculationText}",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(color: Colors.white, fontSize: 15),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(
                          height: 20,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                                width: 120,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    shadowColor: Colors.transparent,
                                    backgroundColor:
                                        Theme.of(context).colorScheme.primary,
                                  ),
                                  onPressed: () async {
                                    Navigator.pop(context);
                                  },
                                  child: Text(
                                    "Awesome".toUpperCase(),
                                    style:
                                        Theme.of(context).textTheme.labelLarge,
                                  ),
                                )),
                          ],
                        )
                      ],
                    ),
                  ),
                  Positioned(
                    right: 0,
                    top: 0,
                    child: IconButton(
                      icon: Icon(Icons.close, color: Colors.white),
                      onPressed: () {
                        // Close the overlay
                        Navigator.of(context).pop();
                      },
                    ),
                  ),
                ]),
              ],
            ),
        ),
    );
  }
}
