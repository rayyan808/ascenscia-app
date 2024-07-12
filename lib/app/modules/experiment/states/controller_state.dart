import 'package:ascenscia/app/app_enum.dart';

class ExperimentControllerState {
  int selectedIndex = 0;
  int selectedStep = -1;
  bool isMultiView = true;

  /*================= LOADING STATES =============*/
  LoadingState loadingState = LoadingState.waiting;
  LoadingState sendToElnState = LoadingState.done;
  LoadingState transcriptionState = LoadingState.waiting;
  LoadingState summarizingState = LoadingState.done;
  SelectingState selectingState = SelectingState.single;
  /*==============================================*/
}
