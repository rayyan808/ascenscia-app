import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ConfirmGoBack extends StatelessWidget {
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
                  color: Theme.of(context).colorScheme.tertiary),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Are you sure?",
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(color: Colors.white, fontSize: 24),
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Text(
                    "You are about to end this experiment. Do you want to save your progress and continue later?",
                    style: TextStyle(color: Colors.white),
                  ),
                  SizedBox(
                    height: 30,
                  ),
                  SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor:
                                Theme.of(context).colorScheme.primary,
                            shadowColor: Colors.transparent),
                        onPressed: () {
                          Navigator.pop(context, true);
                        },
                        child: Text(
                          "Save".toUpperCase(),
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                      )),
                  SizedBox(
                    height: 10,
                  ),
                  SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor: UiConstants.redAccent,
                            shadowColor: Colors.transparent),
                        onPressed: () {
                         Navigator.pop(context, false);
                        },
                        child: Text(
                          "Don't Save".toUpperCase(),
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                      )),
                  SizedBox(
                    height: 10,
                  ),
                  SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor:
                                Theme.of(context).colorScheme.shadow,
                            shadowColor: Colors.transparent),
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: Text(
                          "Cancel".toUpperCase(),
                          style: Theme.of(context)
                              .textTheme
                              .labelLarge!
                              .copyWith(color: Colors.grey.shade600),
                        ),
                      ))
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
