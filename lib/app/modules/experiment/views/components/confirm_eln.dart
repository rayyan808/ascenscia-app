import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/services/elementa_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

class ConfirmEln extends StatelessWidget {
  ExperimentController experimentController = Get.find<ExperimentController>();
  ElementaService elementaService = Get.find<ElementaService>();
  String newText = "";
  String feedbackRating = "";

  @override
  Widget build(BuildContext context) {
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
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Your notes are sent!",
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(color: Colors.white, fontSize: 24),
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Text(
                    "We hope you had a productive session with Ascenscia. How was your experience today?",
                    style:  Theme.of(context)
                        .textTheme
                    .bodyText1!
                        .copyWith(color: Colors.white, fontSize: 15),
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  RatingBar.builder(
                    initialRating: 3,
                    minRating: 1,
                    direction: Axis.horizontal,
                    allowHalfRating: true,
                    itemCount: 5,
                    itemPadding: EdgeInsets.symmetric(horizontal: 4.0),
                    itemBuilder: (context, _) => Icon(
                      Icons.star,
                      color: Colors.amber,
                    ),
                    onRatingUpdate: (rating) {
                      feedbackRating = rating.toString();
                      print(rating);
                    },
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  TextFormField(
                    autofocus: false,
                    minLines: 3,
                    maxLines: 3,
                    decoration: new InputDecoration(
                        hintText: "If you have comments please share them here"),
                    onChanged: (value) {
                      newText = value;
                    },
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Row(
                    children: [
                      Expanded(
                          child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                           shadowColor: Colors.transparent,
                          primary: Theme.of(context).colorScheme.shadow,
                        ),
                        onPressed: () {
                          Get.back();
                        },
                        child: Text(
                          "Skip".toUpperCase(),
                          style: Theme.of(context).textTheme.button,
                        ),
                      )),
                      SizedBox(
                        width: 5,
                      ),
                      Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                               shadowColor: Colors.transparent,
                              primary: Theme.of(context).colorScheme.primary,
                            ),
                            onPressed: () {
                              // SEND TO ELEMENTA
                              String feedback = newText + feedbackRating;
                              elementaService.uploadString(feedback, "Feedback");
                              Get.back();
                              experimentController.willExitExperiment();
                            },
                            child: Text(
                              "Send & Exit".toUpperCase(),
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
