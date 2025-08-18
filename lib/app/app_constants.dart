import 'package:flutter/services.dart';

enum TIMELINE_EVENT_TYPE { INTENT, UPLOAD, MEDIA_RECORD, EXPERIMENT_ACTION }

extension TimelineTypeExtension on TIMELINE_EVENT_TYPE {
  String get name {
    switch (this) {
      case TIMELINE_EVENT_TYPE.INTENT:
        return 'Intent';
      case TIMELINE_EVENT_TYPE.MEDIA_RECORD:
        return 'Media Recording';
      case TIMELINE_EVENT_TYPE.UPLOAD:
        return 'Upload';
      case TIMELINE_EVENT_TYPE.EXPERIMENT_ACTION:
        return 'Action';
    }
  }
}

class AppConstants {
  static const APP_VERSION_ANDROID = "0.8.5";
  static const APP_VERSION_IOS = "0.8.5";
  static const RETRY_LIMIT = 2;
  static List<String> sentences = [
    "yes",
    "under your command",
    "how can i help you",
    "Whats up",
    "Sir yes sir"
  ];

  static Map<String, String> stopNoteVariants = {
    ". Stop note.": ".",
    ". Stop notes.": ".",
    ". Stop now.": ".",
    ". Stop node.": ".",
    ". Stop nodes.": ".",
    ". Stop nose.": ".",
    ". Stop not.": ".",
    ". Stop no.": ".",
    ".Stop note.": ".",
    ".Stop notes.": ".",
    ".Stop now.": ".",
    ".Stop node.": ".",
    ".Stop nodes.": ".",
    ".Stop nose.": ".",
    ".Stop not.": ".",
    ".Stop no.": ".",
    ", stop note.": ".",
    ", stop notes.": ".",
    ", stop now.": ".",
    ", stop node.": ".",
    ", stop nodes.": ".",
    ", stop nose.": ".",
    ", stop not.": ".",
    ", stop no.": ".",
    ", Stop note.": ".",
    ", Stop notes.": ".",
    ", Stop now.": ".",
    ", Stop node.": ".",
    ", Stop nodes.": ".",
    ", Stop nose.": ".",
    ", Stop not.": ".",
    ", Stop no.": ".",
    ", Stop. Note.": ".",
    ", Stop. Notes.": ".",
    ", Stop. Now.": ".",
    ", Stop. Node.": ".",
    ", Stop. Nodes.": ".",
    ", Stop. Nose.": ".",
    ", Stop. Not.": ".",
    ", Stop. No.": ".",
    ". Stop. Note.": ".",
    ". Stop. Notes.": ".",
    ". Stop. Now.": ".",
    ". Stop. Node.": ".",
    ". Stop. Nodes.": ".",
    ". Stop. Nose.": ".",
    ". Stop. Not.": ".",
    ". Stop. No.": ".",
    "stop. Note.": ".",
    "stop. Notes.": ".",
    "stop. Now.": ".",
    "stop. Node.": ".",
    "stop. Nodes.": ".",
    "stop. Nose.": ".",
    "stop. Not.": ".",
    "stop. No.": ".",
    ", Stop, Note.": ".",
    ", Stop, Notes.": ".",
    ", Stop, Now.": ".",
    ", Stop, Node.": ".",
    ", Stop, Nodes.": ".",
    ", Stop, Nose.": ".",
    ", Stop, Not.": ".",
    ", Stop, No.": ".",
    "stop note.": ".",
    "stop notes.": ".",
    "stop now.": ".",
    "stop node.": ".",
    "stop nodes.": ".",
    "stop nose.": ".",
    "stop not.": ".",
    "stop no.": ".",
    "Stop note.": ".",
    "Stop notes.": ".",
    "Stop now.": ".",
    "Stop node.": ".",
    "Stop nodes.": ".",
    "Stop nose.": ".",
    "Stop not.": ".",
    "Stop no.": ".",
  };

  static List<String> didntUnderstnadsentences = [
    "I did not get that",
    "I am not sure what you mean",
    "come again",
    "try again",
    "are you sure you said the right command",
  ];

  static List<String> elnImages = [
    "assets/images/connection_logos/elabnext.png",
    "assets/images/connection_logos/rspace.png",
    "assets/images/connection_logos/labfolder.png",
    "assets/images/connection_logos/laboperator.png",
    "assets/images/connection_logos/biovia_logo.png",
    "assets/images/connection_logos/elabftw-logo.png",
    "assets/images/connection_logos/scinote-logo.png",
    "assets/images/connection_logos/clickup.png"
    // "assets/images/connection_logos/labguru.png",
  ];

  static List<String> elnTitles = [
    "eLabJournal",
    "RSpace",
    "LabFolder",
    "LabOperator",
    "Notebook",
    "ElabFTW",
    "SciNote",
    "ClickUp",
    // "LabGuru"
  ];
  static Map<String, String> speakers = {
    "en-US": "en-US-JennyNeural",
    "es-ES": "es-ES-ElviraNeural",
    "de-DE": "de-DE-ElkeNeural",
    "fr-FR": "fr-FR-DeniseNeural",
    "fi-FI": "fi-FI-SelmaNeural",
    "nl-NL": "nl-NL-FennaNeural"
  };
  static List<String> elnDescriptions = [
    "by Bio-ITech",
    "by Research Space",
    "by LabForward",
    "by LabForward",
    "by BIOVIA",
    "by ElabFTW",
    "by SciNote",
    "by ClickUp",
    "by LabGuru",
  ];

  static String expirementStorage = "expirementStorage";

  static final Map<String, String> what_is_your_note = {
    "en-US": "What is your note?",
    "es-ES": "¿Cuál es su nota?",
    "de-DE": "Wie lautet Ihre Notiz?",
    "fr-FR": "Quelle est votre note?"
  };

  static final Map<String, String> syncing_your_protocol = {
    "en-US": "All right, syncing your protocol",
    "es-ES": "Muy bien, sincronizando su protocolo",
    "de-DE": "Alles klar, synchronisiere Ihr Protokoll",
    "fr-FR": "D'accord, synchronisation de votre protocole",
  };

  static final Map<String, String> protocol_already_synced = {
    "en-US": "Protocol already in sync",
    "es-ES": "El protocolo ya está sincronizado",
    "de-DE": "Protokoll bereits synchronisiert",
    "fr-FR": "Le protocole est déjà synchronisé",
  };

  static final Map<String, String> what_is_the_new_value = {
    "en-US": "What is the new value?",
    "es-ES": "¿Cuál es el nuevo valor?",
    "de-DE": "Wie lautet der neue Wert?",
    "fr-FR": "Quelle est la nouvelle valeur?"
  };

  static final Map<String, String> what_is_your_step_note = {
    "en-US": "What is your step note?",
    "es-ES": "¿Cuál es su nota de paso?",
    "de-DE": "Wie lautet Ihre Schrittnotiz",
    "fr-FR": "Quelle est votre note d'étape ?"
  };
  static final Map<String, String> you_cant_make_a_step_note = {
    "en-US": "You can't make a step note until you start the protocol.",
    "es-ES": "No puedes hacer una nota de paso hasta que inicies el protocolo.",
    "de-DE":
        " Sie können erst dann eine Schrittnotiz machen, wenn Sie das Protokoll starten.",
    "fr-FR":
        "Vous ne pouvez pas prendre de note d'étape tant que vous n'avez pas démarré le protocole."
  };
  static final Map<String, String> you_did_not_start_the_protocol = {
    "en-US": "You did not start the protocol yet.",
    "es-ES": "Aún no ha iniciado el protocolo.",
    "de-DE": "Sie haben das Protokoll noch nicht gestartet.",
    "fr-FR": "Vous n'avez pas encore démarré le protocole."
  };
  static final Map<String, String> timer_update = {
    "en-US": "Timer %s : There are %s minutes & %s seconds left. ",
    "es-ES": "Timer %s : Quedan %s minutos & %s segundos. ",
    "de-DE": "Timer %s : Es sind noch %s Minuten & %s Sekunden übrig. ",
    "fr-FR": "Timer %s : Il reste %s minutes & %s secondes. "
  };

  static final Map<String, String> timer_update_hours = {
    "en-US": "Timer %s : There are  %s hours, %s minutes & %s seconds left. ",
    "es-ES": "Timer %s : Quedan %s horas, %s minutos & %s segundos. ",
    "de-DE":
        "Timer %s : Es sind noch %s Stunden, %s Minuten & %s Sekunden übrig. ",
    "fr-FR": "Timer %s : Il reste %s heurs, %s minutes & %s secondes. "
  };

  static final Map<String, String> invalid_timer_number = {
    "en-US": "Invalid timer number",
    "es-ES": "Número de temporizador no válido",
    "de-DE": "Ungültige timer nummer",
    "fr-FR": "Numéro de minuterie non valide"
  };

  static final Map<String, String> stop_timer = {
    "en-US": "Stopped your timer",
    "es-ES": "Apagar el temporizador",
    "de-DE": "Ich stoppe deinen Timer.",
    "fr-FR": "Arrêt du minuteur"
  };

  static final Map<String, String> invalid_step_number = {
    "en-US": "Invalid step number",
    "es-ES": "Número de paso no válido",
    "de-DE": " Ungültige Schrittnummer",
    "fr-FR": "Numéro d'étape non valide"
  };
  static final Map<String, String> there_are_no_steps_before = {
    "en-US": "There are no steps before this one.",
    "es-ES": "No hay pasos antes de éste.",
    "de-DE": "Vor diesem Schritt gibt es keine weiteren.",
    "fr-FR": "Il n'y a pas d'étape avant celle-ci."
  };
  static final Map<String, String> there_are_no_steps_after = {
    "en-US": "There are no steps after this one.",
    "es-ES": "No hay pasos después de de éste.",
    "de-DE": "Nach diesem Schritt gibt es keine weiteren.",
    "fr-FR": "Il n'y a pas d'autres étapes après celle-ci."
  };
  static final Map<String, String> your_sample_with_name = {
    "en-US": "Your sample with name: ",
    "es-ES": "Su muestra con nombre: ",
    "de-DE": " Ihre Muster mit dem Namen: ",
    "fr-FR": "Votre échantillon portant le nom: "
  };
  static final Map<String, String> is_located_at = {
    "en-US": " is located at ",
    "es-ES": " se encuentra en ",
    "de-DE": " befindet sich unter ",
    "fr-FR": " se trouve à "
  };
  static final Map<String, String> invalid_sample_number = {
    "en-US": "Invalid sample number",
    "es-ES": "Número de muestra no válido",
    "de-DE": " Ungültige Musternummer",
    "fr-FR": "Numéro d'échantillon non valide"
  };
  static final Map<String, String> there_are_no_other_protocols = {
    "en-US": "There are no other protocols",
    "es-ES": "No existen otros protocolos",
    "de-DE": "Es gibt keine anderen Protokolle",
    "fr-FR": "Il n'y a pas d'autres protocoles"
  };
  static final Map<String, String> invalid_protocol_number = {
    "en-US": "Invalid protocol number",
    "es-ES": "Número de protocolo no válido",
    "de-DE": "Ungültige Protokollnummer",
    "fr-FR": "Numéro de protocole non valide"
  };
  static final Map<String, String> maximum_timers_reached = {
    "en-US": "Maximum number of timers reached",
    "es-ES": "Número máximo de temporizadores alcanzado",
    "de-DE": "Maximale Anzahl von Timern erreicht",
    "fr-FR": "Nombre maximum de temporisations atteint",
  };

  static final Map<String, String> timer_cancelled = {
    "en-US": "Timer %s cancelled",
    "es-ES": "Temporizador %s cancelado",
    "de-DE": "Timer %s abgebrochen",
    "fr-FR": "Minuterie %s annulée"
  };

  static final Map<String, String> sorry_i_didnt_get_that = {
    "en-US": "Sorry, I didn't get that",
    "es-ES": "Perdón, no lo entendí",
    "de-DE": "Entschuldigung, das habe ich nicht verstanden.",
    "fr-FR": "Désolé, je n'ai pas compris.",
  };

  static final Map<String, String> name_not_recognized = {
    "en-US": "Sorry, I didn't get that name",
    "es-ES": "Lo siento, no entendí ese nombre",
    "de-DE": "Entschuldigung, ich habe den Namen nicht verstanden",
    "fr-FR": "Désolé, je n'ai pas compris ce nom"
  };

  static final Map<String, String> starting_timer = {
    "en-US": "Starting timer for %s",
    "es-ES": "Inicio del temporizador durante %s",
    "de-DE": "Starten des Timers für %s",
    "fr-FR": "Démarrage de la minuterie pour %s"
  };

  static final Map<String, String> no_samples = {
    "en-US": "I can't find samples for this experiment",
    "es-ES": "No encuentro muestras para este experimento",
    "de-DE": "Ich kann keine Muster für dieses Experiment finden",
    "fr-FR": "Je ne trouve pas d'échantillons pour cette experience"
  };
}
