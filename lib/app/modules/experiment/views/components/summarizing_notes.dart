import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class NotesLoadingOverlay extends StatelessWidget {
  final String text;

  NotesLoadingOverlay({required this.text});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        padding: const EdgeInsets.all(20.0),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(text,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.displayLarge),
          SizedBox(
            height: 10,
          ),
          //Text('${controller.untranscribedNotesCount}', textAlign: TextAlign.center,
          //style: Theme.of(context).textTheme.displayLarge),
          Container(
            height: 250,
            width: 250,
            child: Lottie.asset('assets/lottie/transcribing_notes.json'),
          )
        ]),
      ),
    );
  }
}
