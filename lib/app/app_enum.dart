enum LoadingState { done, waiting, error, empty, noInternet, paused }

enum NoteState { normal, edit, playing, paused, loading }

enum qrState { open, closed }

enum NoteModelTranscriptState { failed, done, waiting, loading }

enum NoteModelServerState { sent, unsent, failed, editedNotSent, editedSent }

enum SelectingState { multi, single }

enum FeedbackState { normal, edit }

enum ChosenConnection { elab, rspace, drive }

enum ElnType {
  elabJournal("ElabJournal"),
  rSpace("RSpace"),
  labFolder("LabFolder"),
  labOperator("LabOperator"),
  biovia("Biovia"),
  elabFTW("ElabFTW");

  const ElnType(this.name);

  final String name;

  static ElnType getTypeByTitle(String name) =>
      ElnType.values.firstWhere((element) => element.name == name);
}
