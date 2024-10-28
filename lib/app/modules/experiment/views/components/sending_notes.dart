import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

class SendingNotesOverlay extends StatefulWidget {
  const SendingNotesOverlay();

  @override
  _SendingNotesOverlayState createState() => _SendingNotesOverlayState();
}

class _SendingNotesOverlayState extends State<SendingNotesOverlay> {
  // List of lab facts
  final List<Map<String, String>> labFacts = [
    {
      "header": "Did you know?",
      "content": "Marie Curie’s notebooks are still slightly radioactive today!"
    },
    {
      "header": "Did you know?",
      "content":
          "Charles Darwin, the man who revolutionized our understanding of evolution, was plagued by severe seasickness."
    },
    {
      "header": "Did you know?",
      "content":
          "The largest known bacterium is Thiomargarita magnifica with an average length of 10 mm!"
    },
    {
      "header": "Did you know?",
      "content": "A human brain has about 100 billion neurons."
    },
    {"header": "Did you know?", "content": "Glass is a supercooled liquid!"},
    {
      "header": "While you are waiting..",
      "content": "Your body is making 3.8 million cells every second!"
    },
    {
      "header": "While you are waiting..",
      "content": "Our galaxy moves round 600 km every second!"
    },
    {
      "header": "While you are waiting..",
      "content":
          "More than 100,000 chemical reactions take place in a single cell every second!"
    }
  ];

  String currentFact = '';
  String currentFactHeader = '';
  Timer? factTimer;

  @override
  void initState() {
    super.initState();
    // Set the initial random fact
    getRandomFact();

    // Periodically update the fact every 5 seconds
    factTimer = Timer.periodic(Duration(seconds: 5), (Timer t) {
      setState(() {
        getRandomFact();
      });
    });
  }

  @override
  void dispose() {
    // Cancel the timer when the widget is disposed
    factTimer?.cancel();
    super.dispose();
  }

  void getRandomFact() {
    final random = Random();
    int number = random.nextInt(labFacts.length);
    currentFact = labFacts[number]['content']!;
    currentFactHeader = labFacts[number]['header']!;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Sending notes ..',
              textAlign: TextAlign.center,
              style: Theme.of(Get.context!).textTheme.displayLarge,
            ),
            Container(
              height: 200,
              width: 200,
              child: Lottie.asset('assets/lottie/sending_eln.json'),
            ),
            Text(
              currentFactHeader,
              textAlign: TextAlign.center,
              style: Theme.of(Get.context!)
                  .textTheme
                  .displaySmall!
                  .copyWith(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            SizedBox(
              height: 5,
            ),
            Text(
              currentFact,
              textAlign: TextAlign.center,
              style: Theme.of(Get.context!)
                  .textTheme
                  .displaySmall!
                  .copyWith(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
