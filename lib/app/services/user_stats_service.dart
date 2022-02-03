import 'package:elementa/app/data/models/user_stats_model.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class UserStatsService extends GetxService {
  final box = GetStorage();

  late UserStatsModel currentStats = new UserStatsModel(
      notesTaken: 0, timeSaved: 0.0, badgesEarned: 0, protocolStepsTaken: 0);

  UserStatsModel loadStats() {
    this.currentStats.notesTaken =
    box.read('notesTaken') != null ? box.read('notesTaken') : 0;
    this.currentStats.timeSaved =
    box.read('timeSaved') != null ? box.read('timeSaved') : 0.0;
    this.currentStats.badgesEarned =
    box.read('badgesEarned') != null ? box.read('badgesEarned') : 0;
    this.currentStats.protocolStepsTaken =
    box.read('protocolStepsTaken') != null ? box.read('protocolStepsTaken') : 0;

    print("Loaded: " +
        this.currentStats.timeSaved.toString() +
        "| " +
        this.currentStats.notesTaken.toString() +
        "| " +
        this.currentStats.badgesEarned.toString() +
        " | " +
        this.currentStats.protocolStepsTaken.toString());
    return this.currentStats;
  }

  void addProtocolStepCount(){
    this.currentStats.protocolStepsTaken++;
    box.write('protocolStepsTaken', this.currentStats.protocolStepsTaken).then((_) => {print("New step added to user stats: ${this.currentStats.protocolStepsTaken}")});
  }

  void addNotesTakenCount(){
    this.currentStats.notesTaken++;
    this.currentStats.timeSaved = this.currentStats.timeSaved + 0.05;
    box.write('notesTaken', this.currentStats.notesTaken).then((_) => {print("New note added to user stats: ${this.currentStats.notesTaken}")});
    box.write('timeSaved', this.currentStats.timeSaved).then((_) => {print("More time saved added to user stats: ${this.currentStats.timeSaved}")});

  }


  Future<void> saveStats() async {
    print("Saving: " +
        this.currentStats.timeSaved.toString() +
        "| " +
        this.currentStats.notesTaken.toString() +
        "| " +
        this.currentStats.badgesEarned.toString() +
        " | " +
        this.currentStats.protocolStepsTaken.toString());
    print("Writing Stats file..");
    box.write('notesTaken', this.currentStats.notesTaken);
    box.write('timeSaved', this.currentStats.timeSaved);
    box.write('badgesEarned', this.currentStats.badgesEarned);
    box.write('protocolStepsTaken', this.currentStats.protocolStepsTaken);
  }
}
