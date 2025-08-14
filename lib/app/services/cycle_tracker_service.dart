import 'package:flutter/foundation.dart';

class CycleTrackerService {
  final ValueNotifier<int> cycleCount = ValueNotifier<int>(0);
  final ValueNotifier<bool> isOverlayOpen = ValueNotifier<bool>(false);

  int get value => cycleCount.value;
  bool get overlayOpen => isOverlayOpen.value;

  void increment() {
    if (cycleCount.value < 99) {
      cycleCount.value = cycleCount.value + 1;
    }
  }

  void decrement() {
    if (cycleCount.value > 0) {
      cycleCount.value = cycleCount.value - 1;
    }
  }

  void reset() {
    cycleCount.value = 0;
  }

  void openOverlay() {
    isOverlayOpen.value = true;
  }

  void closeOverlay() {
    isOverlayOpen.value = false;
  }
}
