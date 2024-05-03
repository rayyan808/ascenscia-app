import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ConfirmDialog extends StatelessWidget {
  final String title;
  final String content;
  final String? proceedAction;
  final String? cancelAction;


  ConfirmDialog({required this.title, required this.content, this.proceedAction, this.cancelAction});


  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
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
                    color: Theme.of(context).colorScheme.tertiary),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context)
                          .textTheme
                          .displayLarge!
                          .copyWith(color: Colors.white, fontSize: 24),
                    ),
                    SizedBox(
                      height: 20,
                    ),
                    Text(
                      content,
                      style: TextStyle(color: Colors.white),
                    ),
                    SizedBox(
                      height: 30,
                    ),
                    Row(
                      children: [
                        Expanded(
                            child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Theme.of(context).colorScheme.shadow,
                            shadowColor: Colors.transparent
                          ),
                          onPressed: () {
                            Get.back(result: false);
                          },
                          child: Text(
                            (cancelAction ?? "Cancel").toUpperCase(),
                            style: Theme.of(context).textTheme.labelLarge!.copyWith(color: Colors.grey.shade600),
                          ),
                        )),
                        SizedBox(
                          width: 20,
                        ),
                        Expanded(
                            child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: UiConstants.redAccent,
                          ),
                          onPressed: () {
                            Get.back(result: true);
                          },
                          child: Text(
                           (proceedAction ?? "Ok").toUpperCase(),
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
      ),
    );
  }
}
