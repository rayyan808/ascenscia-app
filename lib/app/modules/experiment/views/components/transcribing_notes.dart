import 'package:elementa/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

class TranscribingNotesOverlay extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        padding: const EdgeInsets.all(20.0),
        child:
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                 Text('Transcribing your notes..', textAlign: TextAlign.center,
                    style: Theme.of(Get.context!).textTheme.headline1),
                Container(
                  height: 250,
                  width: 250,
                  child: Lottie.asset('assets/lottie/transcribing_notes.json'),
                )
              ]
            ),
        ),
    );
  }
}
