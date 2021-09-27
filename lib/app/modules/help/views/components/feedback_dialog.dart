import 'package:elementa/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

class FeedbackDialog extends StatelessWidget {

  @override
  Widget build(BuildContext context) {
              return GestureDetector(
                onTap: () => {FocusManager.instance.primaryFocus?.unfocus(),
                },
                child: Scaffold(
                  resizeToAvoidBottomInset: false,
                backgroundColor: Colors.transparent,
                body: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: EdgeInsets.all(20),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            color: UiConstants.modalBackground),
                        child: SingleChildScrollView(
                          child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Thanks for helping us :)",
                              style: Theme.of(context)
                                  .textTheme
                                  .headline1!
                                  .copyWith(color: Colors.white, fontSize: 24),
                            ),
                            SizedBox(
                              height: 30,
                            ),
                            TextFormField(
                              autofocus: false,
                              minLines: 4,
                              maxLines: 10,
                              decoration: new InputDecoration(
                                    hintText: "The best comments ever"),
                              onChanged: (value) {
                                //print(value);
                              },
                            ),
                            SizedBox(
                              height: 20,
                            ),
                            Text(
                              "Feedback and error reporting help us fix things that we did not even think about! If we ever run in to you, we owe you a beer ;)",
                              style: TextStyle(color: Colors.white, height: 1.5),
                            ),
                            SizedBox(
                              height: 30,
                            ),
                            Text(
                              "When you click SEND a report plus your awesome suggestions will be send to us.",
                              style: TextStyle(color: Colors.white, height: 1.5),
                            ),
                            SizedBox(
                              height: 30,
                            ),
                            Row(
                              children: [
                                Expanded(
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        primary: UiConstants.secondaryColor,
                                      ),
                                      onPressed: () {
                                        Get.back();
                                      },
                                      child: Text(
                                        "Cancel".toUpperCase(),
                                        style: Theme.of(context).textTheme.button,
                                      ),
                                    )),
                                SizedBox(
                                  width: 20,
                                ),
                                Expanded(
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        primary: UiConstants.primaryColor,
                                      ),
                                      onPressed: () {
                                        Get.back();
                                      },
                                      child: Text(
                                        "Send".toUpperCase(),
                                        style: Theme.of(context).textTheme.button,
                                      ),
                                    )),
                              ],
                            )
                          ],
                        ),
                      ),
                      )
                    ],
                  ),
                ),
                ),
    );
  }
}
