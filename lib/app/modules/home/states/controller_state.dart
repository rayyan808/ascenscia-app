import 'package:ascenscia/app/data/models/experiment_model.dart';

class HomeControllerState {
  ExperimentModel? experimentModel;
  static HomeControllerState fromJson(Map<String, dynamic> json) {
    return HomeControllerState()
      ..experimentModel = ExperimentModel.fromJson(json['experimentModel']);
  }

  Map<String, dynamic> toJson() {
    return {'experimentModel': experimentModel?.toJson()};
  }
}
