class UserStatsModel {
  int notesTaken = 0;
  int badgesEarned = 0;
  int protocolStepsTaken = 0;
  double timeSaved = 0.0; // TODO SAVE LENGHT OF NOTES IN METADATA, ADD AND DO CALCULATION
  UserStatsModel(
      {required this.notesTaken,
        required this.badgesEarned,
        required this.protocolStepsTaken,
        required this.timeSaved
      });

  UserStatsModel.fromJson(Map<String, dynamic> json) {
    notesTaken = json['notesTaken'];
    badgesEarned = json['badgesEarned'];
    protocolStepsTaken = json['protocolStepsTaken'];
    timeSaved = json['timeSaved'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['notesTaken'] = this.notesTaken;
    data['badgesEarned'] = this.badgesEarned;
    data['protocolStepsTaken'] = this.protocolStepsTaken;
    data['timeSaved'] = this.timeSaved;
    return data;
  }
}