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
  static const APP_VERSION_ANDROID = "0.7.3";
  static const APP_VERSION_IOS = "0.7.3";
  static const RETRY_LIMIT = 2;
  static List<String> sentences = [
    "yes",
    "under your command",
    "how can i help you",
    "Whats up",
    "Sir yes sir"
  ];

  static final Map<String, String> step_contains_timer = {
  "en-US": "... This step contains a timer, do you want to start it now?",
  "es-ES": "... Este paso contiene un temporizador, ¿quieres iniciarlo ahora?",
  "fr-FR": "... Cette étape contient un minuteur, voulez-vous le démarrer maintenant ?",
  "de-DE": "... Dieser Schritt enthält einen Timer, möchten Sie ihn jetzt starten?",
  "fi-FI": "... Tämä vaihe sisältää ajastimen, haluatko käynnistää sen nyt?",
  "nl-NL": "... Deze stap bevat een timer, wil je die nu starten?"
};

static final Map<String, String> step_contains_table = {
  "en-US": "... This step contains a table, do you want to open it in table mode?",
  "es-ES": "... Este paso contiene una tabla, ¿quieres abrirla en modo tabla?",
  "fr-FR": "... Cette étape contient un tableau, voulez-vous l'ouvrir en mode tableau ?",
  "de-DE": "... Dieser Schritt enthält eine Tabelle, möchten Sie sie im Tabellenmodus öffnen?",
  "fi-FI": "... Tämä vaihe sisältää taulukon, haluatko avata sen taulukkotilassa?",
  "nl-NL": "... Deze stap bevat een tabel, wil je die openen in tabelmodus?"
};

static final Map<String, String> step_does_not_have_timer = {
  "en-US": "This step does not have a timer",
  "es-ES": "Este paso no tiene un temporizador",
  "fr-FR": "Cette étape n'a pas de minuteur",
  "de-DE": "Dieser Schritt hat keinen Timer",
  "fi-FI": "Tässä vaiheessa ei ole ajastinta",
  "nl-NL": "Deze stap heeft geen timer"
};

static final Map<String, String> allright_staying_here = {
  "en-US": "Allright, staying here",
  "es-ES": "Muy bien, me quedo aquí",
  "fr-FR": "D'accord, je reste ici",
  "de-DE": "In Ordnung, ich bleibe hier",
  "fi-FI": "Selvä, pysyn täällä",
  "nl-NL": "Oké, ik blijf hier"
};

static final Map<String, String> ok_wont_start_timer = {
  "en-US": "Ok, I won't start the timer",
  "es-ES": "Ok, no iniciaré el temporizador",
  "fr-FR": "D'accord, je ne vais pas démarrer le minuteur",
  "de-DE": "Okay, ich werde den Timer nicht starten",
  "fi-FI": "Ok, en käynnistä ajastinta",
  "nl-NL": "Oké, ik zal de timer niet starten"
};

static final Map<String, String> allright_wake_me_up = {
  "en-US": "Allright. When you are ready, wake me up and say start step timer!",
  "es-ES": "Muy bien. Cuando estés listo, despiértame y di iniciar temporizador de paso!",
  "fr-FR": "D'accord. Quand tu es prêt, réveille-moi et dis démarrer le minuteur de l'étape !",
  "de-DE": "In Ordnung. Wenn du bereit bist, weck mich auf und sage Schritt-Timer starten!",
  "fi-FI": "Selvä. Kun olet valmis, herätä minut ja sano aloita vaiheen ajastin!",
  "nl-NL": "Oké. Wanneer je er klaar voor bent, activeer mij en zeg 'Start timer voor deze stap'"
};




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
    "by LabGuru",
  ];

  static String expirementStorage = "expirementStorage";

  static final Map<String, String> what_is_your_note = {
  "en-US": "What is your note?",
  "es-ES": "¿Cuál es su nota?",
  "de-DE": "Wie lautet Ihre Notiz?",
  "fr-FR": "Quelle est votre note?",
  "nl-NL": "Wat is je notitie?"
};

static final Map<String, String> what_is_your_step_note = {
  "en-US": "What is your step note?",
  "es-ES": "¿Cuál es su nota de paso?",
  "de-DE": "Wie lautet Ihre Schrittnotiz",
  "fr-FR": "Quelle est votre note d'étape ?",
  "nl-NL": "Wat is je stap notitie?"
};

static final Map<String, String> you_cant_make_a_step_note = {
  "en-US": "You can't make a step note until you start the protocol.",
  "es-ES": "No puedes hacer una nota de paso hasta que inicies el protocolo.",
  "de-DE":
      " Sie können erst dann eine Schrittnotiz machen, wenn Sie das Protokoll starten.",
  "fr-FR":
      "Vous ne pouvez pas prendre de note d'étape tant que vous n'avez pas démarré le protocole.",
  "nl-NL": "Je kunt geen stap notitie maken voordat je het protocol start."
};

static final Map<String, String> you_did_not_start_the_protocol = {
  "en-US": "You did not start the protocol yet.",
  "es-ES": "Aún no ha iniciado el protocolo.",
  "de-DE": "Sie haben das Protokoll noch nicht gestartet.",
  "fr-FR": "Vous n'avez pas encore démarré le protocole.",
  "nl-NL": "Je bent het protocol nog niet gestart."
};

static final Map<String, String> timer_update = {
  "en-US": "Timer %s : There are %s minutes & %s seconds left. ",
  "es-ES": "Timer %s : Quedan %s minutos & %s segundos. ",
  "de-DE": "Timer %s : Es sind noch %s Minuten & %s Sekunden übrig. ",
  "fr-FR": "Timer %s : Il reste %s minutes & %s secondes. ",
  "nl-NL": "Timer %s : Er zijn nog %s minuten & %s seconden over."
};

static final Map<String, String> seconds_word = {
  "en-US": "seconds",
  "es-ES": "segundos",
  "de-DE": "Sekunden",
  "fr-FR": "secondes",
  "nl-NL": "seconden"
};

static final Map<String, String> minutes_word = {
  "en-US": "minutes",
  "es-ES": "minutos",
  "de-DE": "Minuten",
  "fr-FR": "minutes",
  "nl-NL": "minuten"
};

static final Map<String, String> hours_word = {
  "en-US": "hours",
  "es-ES": "horas",
  "de-DE": "Stunden",
  "fr-FR": "heures",
  "nl-NL": "uur"
};

static final Map<String, String> timer_update_hours = {
  "en-US": "Timer %s : There are  %s hours, %s minutes & %s seconds left. ",
  "es-ES": "Timer %s : Quedan %s horas, %s minutos & %s segundos. ",
  "de-DE": "Timer %s : Es sind noch %s Stunden, %s Minuten & %s Sekunden übrig. ",
  "fr-FR": "Timer %s : Il reste %s heures, %s minutes & %s secondes. ",
  "nl-NL": "Timer %s : Er zijn nog %s uur, %s minuten & %s seconden over."
};

static final Map<String, String> invalid_timer_number = {
  "en-US": "Invalid timer number",
  "es-ES": "Número de temporizador no válido",
  "de-DE": "Ungültige timer nummer",
  "fr-FR": "Numéro de minuterie non valide",
  "nl-NL": "Ongeldig timer nummer"
};

static final Map<String, String> stop_timer = {
  "en-US": "Stopped your timer",
  "es-ES": "Apagar el temporizador",
  "de-DE": "Ich stoppe deinen Timer.",
  "fr-FR": "Arrêt du minuteur",
  "nl-NL": "Je timer is gestopt."
};

static final Map<String, String> invalid_step_number = {
  "en-US": "Invalid step number",
  "es-ES": "Número de paso no válido",
  "de-DE": "Ungültige Schrittnummer",
  "fr-FR": "Numéro d'étape non valide",
  "nl-NL": "Ongeldig stapnummer"
};

static final Map<String, String> there_are_no_steps_before = {
  "en-US": "There are no steps before this one.",
  "es-ES": "No hay pasos antes de éste.",
  "de-DE": "Vor diesem Schritt gibt es keine weiteren.",
  "fr-FR": "Il n'y a pas d'étape avant celle-ci.",
  "nl-NL": "Er zijn geen stappen vóór deze."
};

static final Map<String, String> there_are_no_steps_after = {
  "en-US": "There are no steps after this one.",
  "es-ES": "No hay pasos después de de éste.",
  "de-DE": "Nach diesem Schritt gibt es keine weiteren.",
  "fr-FR": "Il n'y a pas d'autres étapes après celle-ci.",
  "nl-NL": "Er zijn geen stappen na deze."
};

static final Map<String, String> your_sample_with_name = {
  "en-US": "Your sample with name: ",
  "es-ES": "Su muestra con nombre: ",
  "de-DE": "Ihre Muster mit dem Namen: ",
  "fr-FR": "Votre échantillon portant le nom: ",
  "nl-NL": "Je sample met de naam: "
};

static final Map<String, String> is_located_at = {
  "en-US": " is located at ",
  "es-ES": " se encuentra en ",
  "de-DE": " befindet sich unter ",
  "fr-FR": " se trouve à ",
  "nl-NL": " bevindt zich op "
};

static final Map<String, String> invalid_sample_number = {
  "en-US": "Invalid sample number",
  "es-ES": "Número de muestra no válido",
  "de-DE": "Ungültige Musternummer",
  "fr-FR": "Numéro d'échantillon non valide",
  "nl-NL": "Ongeldig sample nummer"
};

static final Map<String, String> there_are_no_other_protocols = {
  "en-US": "There are no other protocols",
  "es-ES": "No existen otros protocolos",
  "de-DE": "Es gibt keine anderen Protokolle",
  "fr-FR": "Il n'y a pas d'autres protocoles",
  "nl-NL": "Er zijn geen andere protocollen."
};

static final Map<String, String> invalid_protocol_number = {
  "en-US": "Invalid protocol number",
  "es-ES": "Número de protocolo no válido",
  "de-DE": "Ungültige Protokollnummer",
  "fr-FR": "Numéro de protocole non valide",
  "nl-NL": "Ongeldig protocolnummer"
};


static final Map<String, String> has_ended_phrase = {
  "en-US": "has ended",
  "es-ES": "ha terminado",
  "de-DE": "ist abgelaufen",
  "fr-FR": "est terminé",
  "nl-NL": "is afgelopen"
};

static final Map<String, String> maximum_timers_reached = {
  "en-US": "Maximum number of timers reached",
  "es-ES": "Número máximo de temporizadores alcanzado",
  "de-DE": "Maximale Anzahl von Timern erreicht",
  "fr-FR": "Nombre maximum de temporisations atteint",
  "nl-NL": "Maximaal aantal timers bereikt."
};

static final Map<String, String> timer_cancelled = {
  "en-US": "Timer %s cancelled",
  "es-ES": "Temporizador %s cancelado",
  "de-DE": "Timer %s abgebrochen",
  "fr-FR": "Minuterie %s annulée",
  "nl-NL": "Timer %s geannuleerd."
};

static final Map<String, String> sorry_i_didnt_get_that = {
  "en-US": "Sorry, I didn't get that",
  "es-ES": "Perdón, no lo entendí",
  "de-DE": "Entschuldigung, das habe ich nicht verstanden.",
  "fr-FR": "Désolé, je n'ai pas compris.",
  "nl-NL": "Sorry, dat begrijp ik niet."
};

static final Map<String, String> name_not_recognized = {
  "en-US": "Sorry, I didn't get that name",
  "es-ES": "Lo siento, no entendí ese nombre",
  "de-DE": "Entschuldigung, ich habe den Namen nicht verstanden",
  "fr-FR": "Désolé, je n'ai pas compris ce nom",
  "nl-NL": "Sorry, ik heb die naam niet begrepen."
};

  static final Map<String, String> starting_timer = {
    "en-US": "Starting timer for %s",
    "es-ES": "Inicio del temporizador durante %s",
    "de-DE": "Starten des Timers für %s",
    "fr-FR": "Démarrage de la minuterie pour %s",
    "nl-NL": "Ik start een timer voor %s"
  };

  static final Map<String, String> no_samples = {
    "en-US": "I can't find samples for this experiment",
    "es-ES": "No encuentro muestras para este experimento",
    "de-DE": "Ich kann keine Muster für dieses Experiment finden",
    "fr-FR": "Je ne trouve pas d'échantillons pour cette experience",
    "nl-NL": "Ik kan geen samples vinden in dit experiment"
  };
}
