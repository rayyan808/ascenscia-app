import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ascenscia/app/services/cycle_tracker_service.dart';
import 'package:ascenscia/main.dart';

class CycleTrackerOverlay extends StatefulWidget {
  const CycleTrackerOverlay({
    Key? key,
  }) : super(key: key);

  @override
  State<CycleTrackerOverlay> createState() => _CycleTrackerOverlayState();
}

class _CycleTrackerOverlayState extends State<CycleTrackerOverlay> {
  final CycleTrackerService _cycleService = getIt<CycleTrackerService>();

  @override
  void initState() {
    super.initState();
    _cycleService.openOverlay();
  }

  @override
  void dispose() {
    _cycleService.closeOverlay();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black.withOpacity(0.7),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              children: [
                Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: Theme.of(context).colorScheme.tertiary,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(height: 15),
                      Text(
                        "Cycle tracker",
                        style: Theme.of(context)
                            .textTheme
                            .displayLarge!
                            .copyWith(color: Colors.white, fontSize: 24),
                      ),
                      SizedBox(height: 30),
                      // Counter display with plus/minus buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Minus button
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primary,
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: IconButton(
                              onPressed: () {
                                _cycleService.decrement();
                              },
                              icon: Icon(
                                Icons.remove,
                                color: Colors.white,
                                size: 30,
                              ),
                            ),
                          ),
                          SizedBox(width: 20),
                          // Counter display
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 20, vertical: 15),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.surface,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: ValueListenableBuilder<int>(
                              valueListenable: _cycleService.cycleCount,
                              builder: (_, value, __) => Text(
                                "$value",
                                style: GoogleFonts.openSans(
                                  fontSize: 48,
                                  fontWeight: FontWeight.bold,
                                  color:
                                      Theme.of(context).colorScheme.onSurface,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 20),
                          // Plus button
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primary,
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: IconButton(
                              onPressed: () {
                                _cycleService.increment();
                              },
                              icon: Icon(
                                Icons.add,
                                color: Colors.white,
                                size: 30,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 40),
                      // Bottom buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          SizedBox(
                            width: 120,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                shadowColor: Colors.transparent,
                                backgroundColor:
                                    Theme.of(context).colorScheme.error,
                              ),
                              onPressed: () {
                                _cycleService.reset();
                              },
                              child: Text(
                                "Reset",
                                style: Theme.of(context).textTheme.labelLarge,
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 120,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                shadowColor: Colors.transparent,
                                backgroundColor:
                                    Theme.of(context).colorScheme.primary,
                              ),
                              onPressed: () {
                                _cycleService.reset();
                                Navigator.pop(context);
                              },
                              child: Text(
                                "Return",
                                style: Theme.of(context).textTheme.labelLarge,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Positioned(
                  right: 0,
                  top: 0,
                  child: IconButton(
                    icon: Icon(Icons.close, color: Colors.white),
                    onPressed: () {
                      _cycleService.reset();
                      Navigator.of(context).pop();
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
