import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/models/table_model.dart';

class ProtocolStepModel {
  String textContent = "";
  List<String>? protocolStepNotes;
  TableModel tableData = TableModel(
      name: '',
      isReadOnly: false,
      matrix: [],
      numberOfColumns: 0,
      numberOfRows: 0,
      serverState: TableModelServerState.unsent);
  ProtocolStepTimer? protocolStepTimer;
  String action = "";

  ProtocolStepModel({
    required this.textContent,
    this.protocolStepTimer,
    this.protocolStepNotes
  });

  Map<String, dynamic> toJson() {
    // Assuming you don't need to include `table` and `action` in JSON
    return {
      'textContent': textContent,
    };
  }
}

// TODO: remove as this is temporary use to get hours from LabGuru before syncing & updating the TimerModel from Rayyan
class ProtocolStepTimer {
  int timeLeft;

  ProtocolStepTimer({this.timeLeft = 0});

  int convertToTimeleft(int hours, int minutes, int seconds) {
    return (hours * 3600) + (minutes * 60) + (seconds);
  }

  List<int> getTimeComponents() {
    final duration = Duration(seconds: timeLeft);
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 3600 % 60;
    final seconds = duration.inSeconds % 60;

    return [hours, minutes, seconds];
  }

  String formatTime() {
    final timeComponents = getTimeComponents();

    return '${timeComponents[0].toString().padLeft(2, '0')}'
        ':${timeComponents[1].toString().padLeft(2, '0')}'
        ':${timeComponents[2].toString().padLeft(2, '0')}';
  }
}


