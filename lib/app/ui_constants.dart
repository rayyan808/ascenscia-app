import 'dart:ui';

import 'package:elementa/app/utilities/hex_color.dart';
import 'package:flutter/material.dart';

class UiConstants {
  static final Color primaryColor = Color(0xFF665EFF);
  static final Color primaryColorFaded = Color.fromARGB(34, 102, 94, 255);
  static final secondaryColor = HexColor("#454F63");
  static final Color secondaryColorFaded = Color.fromARGB(34, 27, 31, 39);
  static final informationTextColor = HexColor("#78849E");
  static final backgroundColor = HexColor("#F2F3F9");
  static final mainBackgroundGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [HexColor("#F2F3F9"), HexColor("#F2F3F9"), HexColor("#F2F3F9")],
      stops: [0.01, 0.5, 1]);

  static final redAccent = HexColor("#FF4F9A");
  static final modalBackground = HexColor("#2A2E43");
  static final Map<String, int> elnTiles = {
    "ElabJournal": 0,
    "empty": 0,
    "RSpace": 1,
    // "Google": 2,
    "LabFolder": 2,
    "LabOperator": 3
  };
  static final Map<int, String> languageEncodingsTranslation = {
    2: "EN",
    3: "FR",
    4: "JA",
    5: "DE"
  };
  static final Map<int, String> languageEncodings = {
    2: "en-US",
    3: "fr-FR",
    4: "es-ES",
    5: "de-DE"
  };
  static final Map<int, String> wakewordEncodings = {
    2: "keyword.table",
    3: "heyelly.table"
  };
  // static final Map<String, String> encodingsToLanguage = {"en-US" : "English", "fr-FR": "French", "ja-JP" : "Japanese"};
  static final Map<int, String> bluetoothProfiles = {
    2: "Normal",
    3: "Communication",
    4: "Voice Recognition",
    5: "Voice Call",
    6: "Default",
    7: "Unprocessed"
  };
  static final Map<String, String> rspaceURLs = {
    "RSpace Community": "https://community.researchspace.com/api/v1/",
    "RSpace Demos": "https://demos.researchspace.com/api/v1/"
  };
  // UI Mappings for timeline CHECK WITH TIMELINE SERVICE WHICH BELONGS TO WHICH
  static final Map<int, IconData> timeLineIcons = {
    0: Icons.check,
    1: Icons.rate_review,
    2: Icons.search,
    3: Icons.timer,
    4: Icons.photo
  };
  static final Map<int, Color> timeLineColors = {
    0: Colors.green,
    1: Colors.lightGreen,
    2: UiConstants.primaryColor,
    3: Colors.yellow
  };

  static final Map<String, String> orgMappings = {
    "001": "dummy_organization",
    "002": "UNI_NEW_SOUTH_WALES",
    "003": "UNI_TWENTE",
    "004": "UNI_SOUTHHAMPTON",
    "005": "UNI_GOTTINGEN",
    "006": "UNI_FRITZ_LIPMANN_LEIBNIZ",
    "007": "UNI_GENEVA"
  };

    static final Map<String, String>  what_is_your_note = {
      "en-US":"What is your note?", 
      "es-ES":"¿Cuál es su nota?", 
      "de-DE":"Wie lautet Ihre Notiz?", 
      "fr-FR":"Quelle est votre note?"
    };

  static final Map<String, String>  what_is_your_step_note = {
      "en-US":"What is your step note?", 
      "es-ES":"¿Cuál es su nota de paso?", 
      "de-DE":"Wie lautet Ihre Schrittnotiz", 
      "fr-FR":"Quelle est votre note d'étape ?"
    };

  static final Map<String, String> you_cant_make_a_step_note = {
    "en-US":"You can't make a step note until you start the protocol.", 
    "es-ES":"No puedes hacer una nota de paso hasta que inicies el protocolo.", 
    "de-DE":" Sie können erst dann eine Schrittnotiz machen, wenn Sie das Protokoll starten.", 
    "fr-FR":"Vous ne pouvez pas prendre de note d'étape tant que vous n'avez pas démarré le protocole."
  };

  static final Map<String, String> you_did_not_start_the_protocol = {"en-US":"You did not start the protocol yet.", "es-ES":"Aún no ha iniciado el protocolo.", "de-DE":"Sie haben das Protokoll noch nicht gestartet.", "fr-FR":"Vous n'avez pas encore démarré le protocole."};

  static final Map<String, String> your_timer_has_ended = {
    "en-US":"Your timer has ended", 
    "es-ES":"Su temporizador ha terminado",
     "de-DE":" Ihr Timer ist abgelaufen", 
     "fr-FR":"Votre minuterie est terminée"
  };

  static final Map<String, String> invalid_step_number = {"en-US":"Invalid step number", "es-ES":"Número de paso no válido", "de-DE":" Ungültige Schrittnummer", "fr-FR":"Numéro d'étape non valide"};


  static final Map<String, String> there_are_no_steps_before = {"en-US":"There are no steps before this one.", "es-ES":"No hay pasos antes de éste.", "de-DE":"Vor diesem Schritt gibt es keine weiteren.", "fr-FR":"Il n'y a pas d'étape avant celle-ci."};
  static final Map<String, String> there_are_no_steps_after = {"en-US":"There are no steps after this one.", "es-ES":"No hay pasos después de de éste.", "de-DE":"Nach diesem Schritt gibt es keine weiteren.", "fr-FR":"Il n'y a pas d'autres étapes après celle-ci."};
  static final Map<String, String> your_sample_with_name ={"en-US":"Your sample with name: ", "es-ES":"Su muestra con nombre: ", "de-DE":" Ihre Muster mit dem Namen: ", "fr-FR":"Votre échantillon portant le nom: "};
  static final Map<String, String> is_located_at ={"en-US":" is located at ", "es-ES":" se encuentra en ", "de-DE":" befindet sich unter ", "fr-FR":" se trouve à "};
  static final Map<String, String> invalid_sample_number ={"en-US":"Invalid sample number", "es-ES":"Número de muestra no válido", "de-DE":" Ungültige Musternummer", "fr-FR":"Numéro d'échantillon non valide"};
  static final Map<String, String> no_samples ={"en-US" : "I can't find samples for this experiment", "es-ES" : "No encuentro muestras para este experimento", "de-DE" : "Ich kann keine Muster für dieses Experiment finden", "fr-FR":"Je ne trouve pas d'échantillons pour cette experience"};

  static final Map<String, dynamic> UIElementsLanguage = {
    // Logging in and experiments screen
    'logging_you_in': {
      "en-US": "Logging you in.. ",
      "es-ES": "Iniciando sesión..",
      "fr-FR": "Se connecter"
    },

    "choose": {"en-US": "Choose", "es-ES": "Elegir", "fr-FR": "Choisir"},

    "loading": {"en-US": "Loading", "es-ES": "Cargando", "fr-FR": "Chargement"},

    "getting_things_ready": {
      "en-US": "Getting things ready",
      "es-ES": "Preparando las cosas",
      "fr-FR": "Préparer les choses"
    },

    "my_experiments": {
      "en-US": "My experiments",
      "es-ES": "Mis experimentos",
      "fr-FR": "Mes expériences"
    },

    "search_name": {
      "en-US": "Search name",
      "es-ES": "Buscar nombre",
      "fr-FR": "Recherche de nom"
    },

    // Tabs homescreen
    "settings": {
      "en-US": "Settings",
      "es-ES": "Parámetros",
      "fr-FR": "Paramètres"
    },

    "experiments": {
      "en-US": "Settings",
      "es-ES": "Experimentos",
      "fr-FR": "Expériences"
    },

    "profile": {"en-US": "Profile", "es-ES": "Perfil", "fr-FR": "Profil"},

    // Profile
    "your_statistics": {
      "en-US": "Your statistics",
      "es-ES": "Tus estadísticas",
      "fr-FR": "Vos statistiques"
    },

    

    "notes_taken": {
      "en-US": "Notes taken",
      "es-ES": "Notas realizadas",
      "fr-FR": "Notes prises"
    },

    "steps_taken": {
      "en-US": "Steps taken",
      "es-ES": "Pasos dados",
      "fr-FR": "Démarches entreprises"
    },

    "hours_saved": {
      "en-US": "Hours saved",
      "es-ES": "Horas ahorradas",
      "fr-FR": "Heures économisées"
    },

    "badges_earned": {
      "en-US": "Badges earned",
      "es-ES": "Insignias obtenidas",
      "fr-FR": "Badges gagnés"
    },

    // Before you start (ANDROID ONLY)
    "before_you_start": {
      "en-US": "Before you start",
      "es-ES": "Antes de empezar",
      "fr-FR": "Avant de commencer"
    },

    "before_you_start_msg": {
      "en-US":
          "For Elementa to work properly you need to give it accessibility rights. We ask this so you can even turn off your screen while working! This way you save valuable battery life ;) \n Make sure you turn on accessibility for 'elementavoiceservice'",
      "es-ES":
          "Para que Elementa funcione correctamente debes darle derechos de accesibilidad. Te pedimos que lo hagas para que puedas incluso apagar la pantalla mientras trabajas. De este modo, ahorrarás una valiosa vida de la batería ;) \n Asegúrate de habilitar la accesibilidad para 'elementavoiceservice'.",
      "fr-FR":
          "Pour qu'Elementa fonctionne correctement, vous devez lui donner des droits d'accessibilité. Nous vous demandons de le faire afin que vous puissiez même éteindre l'écran lorsque vous travaillez. Vous économisez ainsi une précieuse batterie ;) \n Assurez-vous d'activer l'accessibilité pour 'elementavoiceservice'."
    },

    "before_you_start_btn": {
      "en-US": "Go to settings",
      "es-ES": "Ir a la configuración",
      "fr-FR": "Aller aux paramètres"
    },

    // Experiment screen tabs
    "protocol": {
      "en-US": "Protocol",
      "es-ES": "Protocolo",
      "fr-FR": "Protocole"
    },

    "samples": {
      "en-US": "Samples",
      "es-ES": "Muestras",
      "fr-FR": "Échantillons"
    },

    "notes": {"en-US": "Notes", "es-ES": "Notas", "fr-FR": "Notes"},

    "timeline": {
      "en-US": "Timeline",
      "es-ES": "Cronología",
      "fr-FR": "Chronologie"
    },

    // Experiment buttons
    "exit": {"en-US": "Exit", "es-ES": "Salida", "fr-FR": "Quitter"},

    "inactive": {"en-US": "Inactive", "es-ES": "Inactivo", "fr-FR": "Inactif"},

    "add_photo_note": {
      "en-US": "Add photo note",
      "es-ES": "Añadir nota fotográfica",
      "fr-FR": "Ajoutez une note photo"
    },

    "upload_notes": {
      "en-US": "Upload notes",
      "es-ES": "Subir notas",
      "fr-FR": "Télécharger des notes"
    },

    // Empty states
    "no_samples_found": {
      "en-US": "No samples found.",
      "es-ES": "No se encontraron muestras.",
      "fr-FR": "Aucun échantillon trouvé."
    },

    "no_notes_added": {
      "en-US": "No notes added yet.",
      "es-ES": "No se han añadido notas.",
      "fr-FR": "Aucune note ajoutée."
    },

    // Overlays notes
    "transcribing_notes": {
      "en-US": "Transcribing notes",
      "es-ES": "Transcribir notas",
      "fr-FR": "Transcription des notes"
    },

    "sending_notes": {
      "en-US": "Sending notes",
      "es-ES": "Envío de notas",
      "fr-FR": "Envoi des notes"
    },

    // Note details
    "note_details": {
      "en-US": "Note details",
      "es-ES": "Detalles de la nota",
      "fr-FR": "Détails des notes"
    },

    "delete_note": {
      "en-US": "Delete note",
      "es-ES": "borrar nota",
      "fr-FR": "Supprimer la note"
    },

    "share_note": {
      "en-US": "Share note",
      "es-ES": "Compartir nota",
      "fr-FR": "Partager la note"
    },

    "translate_note": {
      "en-US": "Translate note",
      "es-ES": "Traducir la nota",
      "fr-FR": "Traduire la note"
    },

    "edit_note": {
      "en-US": "Edit note",
      "es-ES": "Editar nota",
      "fr-FR": "Modifier la note"
    },

    // Timeline events
    "protocol_started": {
      "en-US": "Protocol started",
      "es-ES": "Protocolo iniciado",
      "fr-FR": "Début du protocole"
    },

    "note_taken": {
      "en-US": "Note taken",
      "es-ES": "Nota tomada",
      "fr-FR": "Note prise"
    },

    "step_note_taken_at": {
      "en-US": "Step note taken at ",
      "es-ES": "Nota de paso tomada en",
      "fr-FR": "Note d'étape prise à"
    },

    "you_traversed_from": {
      "en-US": "You traversed from ",
      "es-ES": "has cruzado de ",
      "fr-FR": "Vous avez traversé de "
    },

    "to": {"en-US": "to ", "es-ES": "a ", "fr-FR": "à "},

    "photo_note_added": {
      "en-US": "Photo note added",
      "es-ES": "Nota fotográfica añadida",
      "fr-FR": "Note de photo ajoutée"
    },

    "asked_location": {
      "en-US": "Asked location for sample ",
      "es-ES": "Ubicación solicitada para la muestra ",
      "fr-FR": "Lieu demandé pour l'échantillon "
    },

    "timer_set_for": {
      "en-US": "Timer set for ",
      "es-ES": "Temporizador ajustado para ",
      "fr-FR": "Minuterie réglée pour "
    },

    // Save overlay
    "are_you_sure": {
      "en-US": "Are you sure?",
      "es-ES": "¿Está seguro?",
      "fr-FR": "Vous êtes sûr?"
    },

    "are_you_sure_msg": {
      "en-US":
          "You are about to end this experiment. Do you want to save you progress and continue later?",
      "es-ES":
          "Estás a punto de terminar este experimento. ¿Quieres guardar tu progreso y continuar más tarde?",
      "fr-FR":
          "Vous êtes sur le point de terminer cette expérience. Voulez-vous sauvegarder votre progression et continuer plus tard ?"
    },

    "save": {"en-US": "Save", "es-ES": "Guardar", "fr-FR": "Enregistrer"},

    "dont_save": {
      "en-US": "Don't save",
      "es-ES": "No guardar",
      "fr-FR": "Ne pas enregistrer"
    },

    "cancel": {"en-US": "cancel", "es-ES": "Cancelar", "fr-FR": "Annuler"},

    // Send overlay
    "your_notes_are_sent": {
      "en-US": "Your notes are sent!",
      "es-ES": "Sus notas son enviadas!",
      "fr-FR": "Vos notes sont envoyées!"
    },

    "notes_sent_msg": {
      "en-US":
          "We hope you had a productive session with Elementa. How was your experience today?",
      "es-ES":
          "Esperamos que haya tenido una sesión productiva con Elementa. Cómo ha sido su experiencia hoy?",
      "fr-FR":
          "Nous espérons que vous avez eu une session productive avec Elementa. Comment s'est déroulée votre expérience aujourd'hui ?"
    },

    "if_you_have_any_comments": {
      "en-US": "If you have comments please share them here",
      "es-ES": "Si tiene comentarios, compártalos aquí",
      "fr-FR": "Si vous avez des commentaires, veuillez les partager ici"
    },

    "skip": {"en-US": "Skip", "es-ES": "Omitir", "fr-FR": "Sauter"},

    "send_exit": {
      "en-US": "send & exit",
      "es-ES": "Enviar y salir",
      "fr-FR": "Envoyer et quitter"
    },

    //Settings
    "language": {"en-US": "Language", "es-ES": "Idioma", "fr-FR": "Langue"},

    "translation_language": {
      "en-US": "Translation language",
      "es-ES": "Idioma de traducción",
      "fr-FR": "Langue de traduction"
    },

    "wakeword": {"en-US": "Wakeword", "es-ES": "Wakeword", "fr-FR": "Wakeword"},

    "to_activate_commands": {
      "en-US": "To activate commands",
      "es-ES": "Para activar los comandos",
      "fr-FR": "Pour activer les commandes"
    },

    "bluetooth": {
      "en-US": "Bluetooth",
      "es-ES": "Bluetooth",
      "fr-FR": "Bluetooth"
    },

    "available": {
      "en-US": "Available",
      "es-ES": "Disponible",
      "fr-FR": "Disponible"
    },

    "unavailable": {
      "en-US": "Unavailable",
      "es-ES": "Indisponible",
      "fr-FR": "Indisponible"
    },

    "connected": {
      "en-US": "Connected",
      "es-ES": "Conectado",
      "fr-FR": "Connecté"
    },

    "audio_data": {
      "en-US": "Audio data",
      "es-ES": "Datos de audio",
      "fr-FR": "Données audio"
    },

    "send_anonymous_data_msg": {
      "en-US": "Send anonymous audio data to help improving our service",
      "es-ES":
          "Enviar datos de audio anónimos para ayudar a mejorar nuestro servicio",
      "fr-FR":
          "Envoyer des données audio anonymes pour aider à améliorer notre service"
    },

    "lock_screen_btn": {
      "en-US": "Show lock screen button",
      "es-ES": "Mostrar el botón de la pantalla de bloqueo",
      "fr-FR": "Afficher le bouton de l'écran de verrouillage"
    },

    "lock_screen_btn_msg": {
      "en-US": "Alternative to locking your screen",
      "es-ES": "Alternativa al bloqueo de la pantalla",
      "fr-FR": "Alternative au verrouillage de l'écran"
    },

    "voice": {"en-US": "Voice", "es-ES": "Voz", "fr-FR": "Voix"},

    "sensitivity_cut_off_gap": {
      "en-US": "Sensitivity, Cut off, Gap",
      "es-ES": "Sensibilidad, Corte, Brecha",
      "fr-FR": "Sensibilité, Coupure, Ecart"
    },

    "cut_off": {"en-US": "Cut off", "es-ES": "Corte", "fr-FR": "Coupure"},

    "voice_settings": {
      "en-US": "Voice Settings",
      "es-ES": "Configuración de la voz",
      "fr-FR": "Paramètres de la voix"
    },

    "how_strict_the_engine_is": {
      "en-US": "How strict the engine is in detecting speech",
      "es-ES": "Cómo de estricto es el motor en la detección del habla",
      "fr-FR": "La rigueur du moteur dans la détection de la parole"
    },

    "time_it_takes_cut_off": {
      "en-US": "Time it takes to cut off when finished speaking",
      "es-ES": "Tiempo que tarda en cortarse al terminar de hablar",
      "fr-FR":
          "Le temps qu'il faut pour couper la parole quand on a fini de parler"
    },

    "time_it_takes_silence": {
      "en-US": "Time it takes to reset silence count",
      "es-ES": "Tiempo que tarda en restablecerse el recuento de silencios",
      "fr-FR": "Temps nécessaire pour réinitialiser le compte des silences"
    },

    "strict": {"en-US": "Strict", "es-ES": "Estricto", "fr-FR": "Stricte"},

    "very_strict": {
      "en-US": "Very strict",
      "es-ES": "Muy estricto",
      "fr-FR": "très stricte"
    },

    "very_sensitive": {
      "en-US": "Very sensitive",
      "es-ES": "Muy sensible",
      "fr-FR": "très sensible"
    },

    "sensitive": {
      "en-US": "Sensitive",
      "es-ES": "Sensible",
      "fr-FR": "Sensible"
    },

    "medium": {"en-US": "Medium", "es-ES": "Medio", "fr-FR": "Moyen"},

    "very_slow": {
      "en-US": "Very slow",
      "es-ES": "Muy lento",
      "fr-FR": "Très lent"
    },

    "slow": {"en-US": "Slow", "es-ES": "Lento", "fr-FR": "Lent"},

    "very_fast": {
      "en-US": "Very fast",
      "es-ES": "Muy rápido",
      "fr-FR": "Très rapide"
    },

    "fast": {"en-US": "Fast", "es-ES": "Rápido", "fr-FR": "Rapide"},

    "gap": {"en-US": "Gap", "es-ES": "Brecha", "fr-FR": "Ecart"},

    "sensitivity": {
      "en-US": "Sensitivity",
      "es-ES": "Sensibilidad",
      "fr-FR": "Sensibilité"
    },

    "bluetooth_advanced": {
      "en-US": "Bluetooth advanced",
      "es-ES": "Bluetooth avanzado",
      "fr-FR": "Bluetooth avancé"
    },

    "logout": {
      "en-US": "Logout",
      "es-ES": "Cierre de sesión",
      "fr-FR": "Déconnexion"
    },

    "mode": {"en-US": "Mode", "es-ES": "Modo", "fr-FR": "Mode"},

    "logout_from_connection": {
      "en-US": "Logout from connection",
      "es-ES": "Cierre de la conexión",
      "fr-FR": "Déconnexion de la connexion"
    },

    // Locked screen overlay
    "locked_screen_mode": {
      "en-US": "Locked screen mode",
      "es-ES": "Modo de pantalla cerrada",
      "fr-FR": "Mode écran verrouillé"
    },

    "current_step": {
      "en-US": "Current step: ",
      "es-ES": "Paso actual: ",
      "fr-FR": "Étape actuelle: "
    },

    "tip_locked_screen_msg": {
      "en-US": "Tip: lower your screen brightness to save more battery",
      "es-ES":
          "Consejo: baja el brillo de la pantalla para ahorrar más batería",
      "fr-FR":
          "Conseil : réduisez la luminosité de votre écran pour économiser davantage de batterie"
    },

    "slide_to_unlock": {
      "en-US": "Slide to unlock",
      "es-ES": "Deslizar para desbloquear",
      "fr-FR": "Glisser pour déverrouiller"
    },

    //Help
    "help": {"en-US": "Help", "es-ES": "Ayuda", "fr-FR": "Aide"},

    "wake_me_up_by_saying": {
      "en-US": "Wake me up by saying",
      "es-ES": "Despiértame diciendo",
      "fr-FR": "Réveillez-moi en disant",
      "de-DE": "Wecken mich mit den Worten",
    },

    "and_then_say_your_command": {
      "en-US": "And then say your command after the beep",
      "es-ES": "Y luego decir su comando después de la señal",
      "fr-FR": "Et puis dites votre commande après le bip",
      "de-DE": "Und dann sagen Sie Ihren Befehl nach dem Piepton"
    },

    "start_your_protocol_by_saying": {
      "en-US": "Start your protocol by saying",
      "es-ES": "Comience su protocolo diciendo",
      "fr-FR": "Commencez votre protocole en disant",
      "de-DE": "Beginnen Sie Ihr Protokoll mit den Worten"
    },

    "start_protocol": {
      "en-US": "Start protocol",
      "es-ES": "Inicio protocolo",
      "fr-FR": "Démarrer le protocole",
      "de-DE": "Protokoll starten"
    },

    "navigate_your_protocol_by_saying": {
      "en-US": "Navigate your protocol by saying",
      "es-ES": "Navegue por su protocolo diciendo",
      "fr-FR": "Naviguez dans votre protocole en disant",
      "de-DE": "Navigieren Sie durch Ihr Protokoll, indem Sie sagen"
    },

    "next_previous_repeat_or_jump": {
      "en-US": "'Next', 'Previous', 'Repeat' or 'Jump to ..'",
      "es-ES": "'Siguiente', 'Anterior', 'Repetir' o 'Ir al paso ..'",
      "fr-FR": "'Suivant', 'Précédent','Répéter' ou 'Passer à ..'",
      "de-DE": "'Weiter', 'Zurück', 'Wiederhole' oder 'Springe zu ..'"
    },

    "make_a_note_by_saying": {
      "en-US": "Make a note by saying",
      "es-ES": "Tome nota diciendo",
      "fr-FR": "Prenez une note en disant",
      "de-DE": "Machen Sie eine Notiz mit den Worten"
    },

    "make_a_note": {
      "en-US": "Make a note",
      "es-ES": "Toma nota",
      "fr-FR": "Prenez note",
      "de-DE": "Mache eine Notiz"
    },

    "if_you_want_to_make_a_note_step": {
      "en-US": "If you want to make a note for a certain step say",
      "es-ES": "Tomar una nota para un determinado paso diciendo",
      "fr-FR": "Prendre une note pour une certaine étape en disant",
      "de-DE":
          "Wenn Sie eine Notiz für einen bestimmten Schritt machen wollen, sagen Sie"
    },

    "make_a_step_note": {
      "en-US": "Make a step note",
      "es-ES": "Toma nota del paso",
      "fr-FR": "Prendre note de l'étape",
      "de-DE": "Mache eine Schritt Notiz"
    },

    "find_your_samples_by_saying": {
      "en-US": "Find your samples by saying",
      "es-ES": "Localiza tus muestras diciendo",
      "fr-FR": "Trouvez vos échantillons en disant",
      "de-DE": "Finden Sie Ihre Muster mit den Worten"
    },

    "find_sample": {
      "en-US": "Find sample ..",
      "es-ES": "Buscar muestra ..",
      "fr-FR": "Trouvez l'échantillon ..",
      "de-DE": "finde Muster"
    },

    "with_the_sample_number": {
      "en-US": "With the sample number displayed in the samples section",
      "es-ES": "Con el número de muestra que aparece en la sección de muestras",
      "fr-FR":
          "Avec le numéro de l'échantillon affiché dans la section des échantillons",
      "de-DE": "Mit der Musternummer, die im Abschnitt 'Muster' angezeigt wird"
    },

    "set_a_timer_by_saying": {
      "en-US": "Set a timer by saying",
      "es-ES": "Se pone en marcha un temporizador diciendo",
      "fr-FR": "Vous réglez une minuterie en disant",
      "de-DE": "Stellen Sie einen Timer ein, indem Sie sagen"
    },

    "set_a_timer": {
      "en-US": "Set a timer for .. minutes",
      "es-ES": "Establece temporizador de .. minutos",
      "fr-FR": "Réglez une minuterie pour .. minutes",
      "de-DE": "Starte einen Timer für .. Minuten"
    },

    "feedback": {
      "en-US": "feedback",
      "es-ES": "comentarios",
      "fr-FR": "feedback"
    },
  };
}
