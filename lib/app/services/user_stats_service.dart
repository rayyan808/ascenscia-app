import 'package:ascenscia/app/data/models/user_stats_model.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:flutter/foundation.dart';

class UserStatsService extends GetxService {
  final box = GetStorage();

  late UserStatsModel currentStats = new UserStatsModel(
      notesTaken: 0, timeSaved: 0.0, paperSaved: 0.0, protocolStepsTaken: 0);

  UserStatsModel loadStats() {
    this.currentStats.notesTaken =
        box.read('notesTaken') != null ? box.read('notesTaken') : 0;
    this.currentStats.timeSaved =
        box.read('timeSaved') != null ? box.read('timeSaved') : 0.0;
    this.currentStats.paperSaved =
        box.read('paperSaved') != null ? box.read('paperSaved') : 0.0;
    this.currentStats.protocolStepsTaken =
        box.read('protocolStepsTaken') != null
            ? box.read('protocolStepsTaken')
            : 0;
    return this.currentStats;
  }

  void incrementProtocolStepsTaken() {
    this.currentStats.protocolStepsTaken++;
    box.write('protocolStepsTaken', this.currentStats.protocolStepsTaken);
  }

  void incrementNotesTaken() {
    this.currentStats.notesTaken++;
    box.write('notesTaken', this.currentStats.notesTaken);
  }

  void incrementTimeSaved(double time){
    this.currentStats.timeSaved = this.currentStats.timeSaved + time;
    box.write('timeSaved', this.currentStats.timeSaved);
  }

  void incrementPaperSaved(double paper){
    this.currentStats.paperSaved = this.currentStats.paperSaved + paper;
    box.write('paperSaved', this.currentStats.paperSaved);
  }

  Future<void> saveStats() async {
    debugPrint("Writing Stats file..");
    box.write('notesTaken', this.currentStats.notesTaken);
    box.write('timeSaved', this.currentStats.timeSaved);
    box.write('paperSaved', this.currentStats.paperSaved);
    box.write('protocolStepsTaken', this.currentStats.protocolStepsTaken);
  }
}
