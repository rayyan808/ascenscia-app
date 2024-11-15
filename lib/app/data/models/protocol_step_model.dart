import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/models/table_model.dart';

class ProtocolStepModel {
  String textContent = "";
  TableModel tableData = TableModel(
      name: '',
      isReadOnly: false,
      matrix: [],
      numberOfColumns: 0,
      numberOfRows: 0,
      serverState: TableModelServerState.unsent);
  ProtocolStepTimer? protocolStepTimer;
  TableModel? protocolStepTable;
  String action = "";

  ProtocolStepModel({
    required this.textContent,
    this.protocolStepTimer,
    this.protocolStepTable,
  });

  Map<String, dynamic> toJson() {
    // Assuming you don't need to include `table` and `action` in JSON
    return {
      'textContent': textContent,
    };
  }
}

// Temporary use to get hours from LabGuru
class ProtocolStepTimer {
  int? hours;
  int? minutes;
  int? seconds;

  ProtocolStepTimer({this.hours, this.minutes, this.seconds});

  int totalTime() {
    return (hours ?? 0) + (minutes ?? 0) + (seconds ?? 0);
  }

  String formatTime() {
    return '${hours.toString().padLeft(2, '0')}'
        ':${minutes.toString().padLeft(2, '0')}'
        ':${seconds.toString().padLeft(2, '0')}';
  }
}
