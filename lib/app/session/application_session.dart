import 'package:ascenscia/app/modules/experiment/state/experiment_state.dart';
import 'package:flutter/widgets.dart';

class ApplicationSession extends ChangeNotifier {
  String? _language;
  ExperimentControllerState? _experimentControllerState;
  String? get language => _language;

  set language(String? value) {
    if (value != _language) {
      _language = value;
      notifyListeners();
    }
  }

  set experimentControllerState(ExperimentControllerState value) {
    _experimentControllerState = value;
    notifyListeners();
  }

  Map<String, dynamic> toJson() => {
        "experiment_controller_state": _experimentControllerState!.toJson(),
      };

  void loadFromJson(Map<String, dynamic> json) {
    _language = json["language"] as String?;
    _experimentControllerState = json["experiment_controller_state"];
  }
}

class RestorableApplicationSession
    extends RestorableListenable<ApplicationSession> {
  // ========== APPLICATION STARTED INITIALLY ==================================
  @override
  ApplicationSession createDefaultValue() {
    print("NEW Application session!");
    return ApplicationSession();
  }

  //========================= APPLICATION RESUMED =========================================
  @override
  ApplicationSession fromPrimitives(Object? data) {
    print("RESUMED Application session!");
    final Map<String, dynamic> savedData =
        Map<String, dynamic>.from(data as Map<Object?, Object?>);

    final ApplicationSession session = ApplicationSession();

    session.loadFromJson(savedData);

    //@TODO: Restore state for each dependency of the ExperimentController
    return session;
  }

  // ==================================================================
  //Invoked after New value, createDefaultValue or fromPrimitives
  // ==================================================================
  @override
  void initWithValue(ApplicationSession value) {
    super.initWithValue(value);
  }

  // ==================================================================
  // Called when we need to save the status to allow potential
  // restoration.  Also called after initialization is done.
  // ==================================================================
  @override
  Object? toPrimitives() {
    print("Saving Application State");
    return value.toJson();
  }

  @override
  void dispose() {
    super.dispose();
  }
}
