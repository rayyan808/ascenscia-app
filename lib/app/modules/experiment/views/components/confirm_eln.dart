import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/modules/experiment/controllers/timer_controller.dart';
import 'package:ascenscia/app/services/elementa_service.dart';
import 'package:ascenscia/app/services/notes_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/main.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

class ConfirmEln extends StatelessWidget {
  final ExperimentController experimentController;
  final TimerController timerController;
  final ElementaService elementaService = getIt<ElementaService>();
  final NotesService notesService = getIt<NotesService>();

  ConfirmEln(
      {required this.experimentController, required this.timerController});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black.withOpacity(0.7),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Stack(
          children: [
            Positioned(
                top:
                    -50, // Adjust this value to move the Lottie animation up or down
                left: 0,
                right: 0,
                child: Lottie.asset(
                  'assets/lottie/confetti.json',
                  height: 500,
                )),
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
                          "Your notes are sent!",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(color: Colors.white, fontSize: 24),
                        ),
                        SizedBox(
                          height: 10,
                        ),
                        Text(
                          "No more transferring from paper to digital, your notes are at their destination already!",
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
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            Container(
                              width: 130,
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  color: UiConstants.successColorFaded),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.timer,
                                    color: Colors.white,
                                    size: 40,
                                  ),
                                  SizedBox(
                                    height: 5,
                                  ), // Time saved icon
                                  Text.rich(
                                    textAlign: TextAlign
                                        .center, // Center-align the text
                                    TextSpan(
                                      children: [
                                        TextSpan(
                                          text: "${notesService.timeSaved} ",
                                          style: Theme.of(context)
                                              .textTheme
                                              .displayLarge!
                                              .copyWith(
                                                  fontSize: 16,
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold),
                                        ),
                                        TextSpan(
                                            text: "minutes saved",
                                            style: Theme.of(context)
                                                .textTheme
                                                .displayLarge!
                                                .copyWith(
                                                  fontSize: 14,
                                                  color: Colors.white,
                                                )),
                                      ],
                                    ),
                                  ),
                                  Text("documenting",
                                      textAlign: TextAlign
                                          .center, // Center-align the text
                                      style: Theme.of(context)
                                          .textTheme
                                          .displayLarge!
                                          .copyWith(
                                            fontSize: 14,
                                            color: Colors.white,
                                          )),
                                ],
                              ),
                            ),
                            Container(
                              width: 130,
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  color: UiConstants.successColorFaded),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.file_copy_rounded,
                                    color: Colors.white,
                                    size: 40,
                                  ),
                                  SizedBox(
                                    height: 5,
                                  ), // Time saved icon
                                  Text.rich(
                                    textAlign: TextAlign
                                        .center, // Center-align the text
                                    TextSpan(
                                      children: [
                                        TextSpan(
                                          text: "${notesService.paperSaved} ",
                                          style: Theme.of(context)
                                              .textTheme
                                              .displayLarge!
                                              .copyWith(
                                                  fontSize: 16,
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold),
                                        ),
                                        TextSpan(
                                            text: "pages",
                                            style: Theme.of(context)
                                                .textTheme
                                                .displayLarge!
                                                .copyWith(
                                                  fontSize: 14,
                                                  color: Colors.white,
                                                )),
                                      ],
                                    ),
                                  ),
                                  Text("saved in your notebook",
                                      textAlign: TextAlign
                                          .center, // Center-align the text
                                      style: Theme.of(context)
                                          .textTheme
                                          .displayLarge!
                                          .copyWith(
                                            fontSize: 14,
                                            color: Colors.white,
                                          )),
                                ],
                              ),
                            ),
                          ],
                        ),
                        // TextFormField(
                        //   autofocus: false,
                        //   minLines: 3,
                        //   maxLines: 3,
                        //   decoration: new InputDecoration(
                        //       hintText:
                        //           "If you have comments please share them here"),
                        //   onChanged: (value) {
                        //     newText = value;
                        //   },
                        // ),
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
                                    if (await experimentController
                                        .willExitExperiment()) {
                                      timerController.cancelAllTimers();
                                      Navigator.pop(context);
                                    }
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
          ],
        ),
      ),
    );
  }
}
