import 'package:flutter/material.dart';

enum LoadingState {
  done,
  waiting,
  error,
  empty,
  protocolError,
  noInternet,
  paused,
  syncing
}

enum NoteState { normal, edit, loading }

enum PlaybackState { playing, paused, stopped, loaded, finished, error, ready }

enum qrState { open, closed }

enum NoteModelTranscriptState { failed, done, waiting, loading }

enum NoteModelServerState { sent, unsent, failed, editedNotSent, editedSent }

enum TableModelServerState { sent, unsent, failed, editedNotSent, editedSent }

enum SelectingState { multi, single }

enum FeedbackState { normal, edit }

enum ChosenConnection { elab, rspace, drive }

enum HelpType { experiment, table }

enum MicInput { bt, wired, usbwired, normal }

enum TableDirection {
  leftToRight,
  rightToLeft,
  topToBottom,
  bottomToTop;
}

enum TableMode { readMode, fillingMode }

enum CellType { fillingCell, guidanceCells }

enum Eln {
  ElabJournal("ElabJournal"),
  RSpace("RSpace"),
  LabFolder("LabFolder"),
  LabGuru("LabGuru"),
  LabOperator("LabOperator"),
  Biovia("Biovia"),
  ElabFTW("ElabFTW"),
  SciNote("SciNote"),
  ClickUp("ClickUp");

  const Eln(this.name);

  final String name;

  static Eln getTypeByTitle(String name) => Eln.values.byName(name);
}

enum DeviceType {
  phone,
  tablet;

  static DeviceType getDeviceType() {
    final view = WidgetsBinding.instance.platformDispatcher.views.first;
    Size size = view.physicalSize;
    final pixelRatio = view.devicePixelRatio;
    final shortestSide = size.shortestSide / pixelRatio;

    return shortestSide < 550 ? DeviceType.phone : DeviceType.tablet;
  }
}

enum FilterType { group, team, project, study, experiment, space, folder, list }

enum HighlightCategory {
  timer,
  temperature,
  liquidAmount,
  mass,
  length,
  changable,
  other
}
