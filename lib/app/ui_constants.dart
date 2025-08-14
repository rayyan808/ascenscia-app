import 'package:ascenscia/app/utilities/hex_color.dart';
import 'package:flutter/material.dart';

class UiConstants {
  static final Color primaryColor = Color(0xFF665EFF);
  static final Color whiteColor = Color.fromARGB(255, 255, 255, 255);
  static final Color primaryColorFaded = Color.fromRGBO(102, 94, 255, 0.133);
  static final Color secondaryColor = Color.fromARGB(255, 69, 79, 99);
  static final Color secondaryColorFaded = Color.fromARGB(34, 27, 31, 39);
  static final Color textColor = Color.fromARGB(34, 27, 31, 39);
  static final Color shadowColor = Color.fromARGB(255, 207, 205, 205);
  static final informationTextColor = HexColor("#78849E");
  static final backgroundColor = HexColor("#F2F3F9");
  static final Color iconColor = Colors.grey;
  static final mainBackgroundGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [HexColor("#F2F3F9"), HexColor("#F2F3F9"), HexColor("#F2F3F9")],
      stops: [0.01, 0.5, 1]);
  static final Color primaryDarkColor = Color.fromARGB(255, 141, 135, 248);
  static final Color primaryDarkColorFaded = Color.fromARGB(125, 255, 255, 255);
  static final secondaryDarkColor = HexColor("#d9e4fa");
  static final Color secondaryDarkColorFaded =
      Color.fromARGB(125, 255, 255, 255);
  static final Color shadowDarkColor = Color.fromARGB(255, 70, 68, 68);
  static final Color surfaceDarkColor = HexColor("#1E1E1E");
  static final Color textDarkColor = Color.fromARGB(255, 210, 211, 214);
  static final informationDarkTextColor = HexColor("#9eaac0");
  static final backgroundDarkColor = HexColor("#121212");
  static final Color iconDarkColor = Colors.grey.shade100;
  static final redAccent = HexColor("#FF4F9A");
  static final modalBackground = HexColor("#2A2E43");
  static final modalDarkBackground = HexColor("#9ba3d1");
  static final successColor = HexColor('#61D4B2');
  static final successColorFaded = HexColor('#61D4B2').withOpacity(0.4);

  static final Map<String, int> elnTiles = {
    "ElabJournal": 0,
    "RSpace": 1,
    "LabFolder": 2,
    "LabOperator": 3,
    "Biovia": 4,
    "ElabFTW": 5,
    "SciNote": 6,
    "ClickUp": 7,
    // "LabGuru": 7,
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
    5: "de-DE",
    6: "fi-FI",
    7: "nl-NL"
  };
  static final Map<int, String> wakewordEncodings = {
    2: "ascenscia.table",
    3: "heyelly.table",
    4: "jarvis.table",
    5: "sophianew.table"
  };
  static final Map<int, String> voiceSpeedEncodings = {
    2: "-30",
    3: "-15",
    4: "+0",
    5: "+15",
    6: "+30"
  };
  static final Map<int, String> voiceSensitivityEncodings = {
    2: "veryAggressive",
    3: "aggressive",
    4: "lowBitRate",
    5: "quality",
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
    4: Icons.photo,
    5: Icons.edit,
    6: Icons.switch_left
  };
  static final Map<int, Color> timeLineColors = {
    0: Colors.green,
    1: Colors.lightGreen,
    2: UiConstants.primaryColor,
    3: Colors.yellow,
    4: Color.fromARGB(255, 17, 37, 75),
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
          "We hope you had a productive session with Ascenscia. How was your experience today?",
      "es-ES":
          "Esperamos que haya tenido una sesión productiva con Ascenscia. Cómo ha sido su experiencia hoy?",
      "fr-FR":
          "Nous espérons que vous avez eu une session productive avec Ascenscia. Comment s'est déroulée votre expérience aujourd'hui ?"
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

    "mode": {"en-US": "Mode", "es-ES": "Modo", "fr-FR": "Mode"},

    "logout_from_connection": {
      "en-US": "Logout from connection",
      "es-ES": "Cierre de la conexión",
      "fr-FR": "Déconnexion de la connexion"
    },

    // Authentication
    "logout": {
      "en-US": "Logout",
      "es-ES": "Cierre de sesión",
      "fr-FR": "Déconnexion"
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
      "fi-FI": "Erättää minut sanomalla",
    },

    "and_then_say_your_command": {
      "en-US": "And then say your command after the beep",
      "es-ES": "Y luego decir su comando después de la señal",
      "fr-FR": "Et puis dites votre commande après le bip",
      "de-DE": "Und dann sagen Sie Ihren Befehl nach dem Piepton",
      "fi-FI": "Ja sano sitten komentosi äänimerkin jälkeen",
    },

    "start_your_protocol_by_saying": {
      "en-US": "Start your protocol by saying",
      "es-ES": "Comience su protocolo diciendo",
      "fr-FR": "Commencez votre protocole en disant",
      "de-DE": "Beginnen Sie Ihr Protokoll mit den Worten",
      "fi-FI": "Aloita protokolla sanomalla",
    },

    "start_protocol": {
      "en-US": "Start protocol",
      "es-ES": "Inicio protocolo",
      "fr-FR": "Démarrer le protocole",
      "de-DE": "Protokoll starten",
      "fi-FI": "Aloita tutkimus",
    },

    "navigate_your_protocol_by_saying": {
      "en-US": "Navigate your protocol by saying",
      "es-ES": "Navegue por su protocolo diciendo",
      "fr-FR": "Naviguez dans votre protocole en disant",
      "de-DE": "Navigieren Sie durch Ihr Protokoll, indem Sie sagen",
      "fi-FI": "Navigoi protokollassa sanomalla",
    },

    "next_previous_repeat_or_jump": {
      "en-US": "'Next', 'Previous', 'Repeat' or 'Jump to ..'",
      "es-ES": "'Siguiente', 'Anterior', 'Repetir' o 'Ir al paso ..'",
      "fr-FR": "'Suivant', 'Précédent','Répéter' ou 'Passer à ..'",
      "de-DE": "'Weiter', 'Zurück', 'Wiederhole' oder 'Springe zu ..'",
      "fi-FI": "'Seuraava', 'Edellinen', 'Toistaa' oder 'Siirry vaiheesen ..'",
    },

    "make_a_note_by_saying": {
      "en-US": "Make a note by saying",
      "es-ES": "Tome nota diciendo",
      "fr-FR": "Prenez une note en disant",
      "de-DE": "Machen Sie eine Notiz mit den Worten",
      "fi-FI": "Tee muistiinpano sanomalla",
    },

    "make_a_note": {
      "en-US": "Make a note",
      "es-ES": "Toma nota",
      "fr-FR": "Prenez note",
      "de-DE": "Mache eine Notiz",
      "fi-FI": "Tee muistiinpano",
    },

    "if_you_want_to_make_a_note_step": {
      "en-US": "If you want to make a note for a certain step say",
      "es-ES": "Tomar una nota para un determinado paso diciendo",
      "fr-FR": "Prendre une note pour une certaine étape en disant",
      "de-DE":
          "Wenn Sie eine Notiz für einen bestimmten Schritt machen wollen, sagen Sie",
      "fi-FI":
          "Jos haluat tehdä muistiinpanon tiettyä vaihetta varten, sano vaikka",
    },

    "make_a_step_note": {
      "en-US": "Make a step note",
      "es-ES": "Toma nota del paso",
      "fr-FR": "Prendre note de l'étape",
      "de-DE": "Mache eine Schritt Notiz",
      "fi-FI": "Tee vaiheen muistiinpano",
    },

    "find_your_samples_by_saying": {
      "en-US": "Find your samples by saying",
      "es-ES": "Localiza tus muestras diciendo",
      "fr-FR": "Trouvez vos échantillons en disant",
      "de-DE": "Finden Sie Ihre Muster mit den Worten",
      "fi-FI": "Etsi näytteesi sanomalla",
    },

    "ask_about_your_protocol_step": {
      "en-US":
          "Need more details about a specific step in your protocol? You can ask questions to get precise information! Simply say your question while at the step.",
      "es-ES":
          "¿Necesitas más detalles sobre un paso específico en tu protocolo? ¡Puedes hacer preguntas para obtener información precisa! Simplemente di tu pregunta mientras estés en el paso.",
      "fr-FR":
          "Besoin de plus de détails sur une étape spécifique de votre protocole ? Vous pouvez poser des questions pour obtenir des informations précises ! Dites simplement votre question pendant l'étape.",
      "de-DE":
          "Brauchen Sie mehr Details zu einem bestimmten Schritt in Ihrem Protokoll? Sie können Fragen stellen, um genaue Informationen zu erhalten! Sagen Sie einfach Ihre Frage, während Sie sich im Schritt befinden.",
      "fi-FI":
          "Tarvitsetko tarkempia tietoja tietystä protokollan vaiheesta? Voit esittää kysymyksiä saadaksesi tarkkaa tietoa! Sano kysymyksesi ollessasi vaiheessa."
    },

    "examples_of_questions": {
      "en-US": "Here are some examples of what you can ask:",
      "es-ES": "Aquí tienes algunos ejemplos de lo que puedes preguntar:",
      "fr-FR": "Voici quelques exemples de questions que vous pouvez poser :",
      "de-DE": "Hier sind einige Beispiele für Fragen, die Sie stellen können:",
      "fi-FI": "Tässä on joitakin esimerkkejä kysymyksistä, joita voit esittää:"
    },

    "how_many_milliliters": {
      "en-US": "How many milliliters?",
      "es-ES": "¿Cuántos mililitros?",
      "fr-FR": "Combien de millilitres ?",
      "de-DE": "Wie viele Milliliter?",
      "fi-FI": "Kuinka monta millilitraa?"
    },

    "how_much_do_i_need": {
      "en-US": "How much do I need?",
      "es-ES": "¿Cuánto necesito?",
      "fr-FR": "De combien ai-je besoin ?",
      "de-DE": "Wie viel brauche ich?",
      "fi-FI": "Kuinka paljon tarvitsen?"
    },

    "change_a": {
      "en-US": "Edit a ",
      "es-ES": "Cambia un ",
      "fr-FR": "Changez un ",
      "de-DE": "Ändere ein",
      "fi-FI": "Muuta",
    },

    "by_saying": {
      "en-US": " by saying",
      "es-ES": " diciendo",
      "fr-FR": " en disant",
      "de-DE": " indem du sagst",
      "fi-FI": " sanomalla",
    },

    "change_value": {
      "en-US": "Change value",
      "es-ES": "Cambiar valor",
      "fr-FR": "Changer la valeur",
      "de-DE": "Wert ändern",
      "fi-FI": "Muuta arvoa",
    },

    "or_directly_input_a_value_by_saying": {
      "en-US": "Or directly input a value by saying",
      "es-ES": "O ingresa directamente un valor diciendo",
      "fr-FR": "Ou entrez directement une valeur en disant",
      "de-DE": "Oder geben Sie direkt einen Wert ein, indem Sie sagen",
      "fi-FI": "Tai anna arvo suoraan sanomalla",
    },

    "change_the_value_to": {
      "en-US": "Change the value to [NEW VALUE]",
      "es-ES": "Cambiar el valor a ..",
      "fr-FR": "Changer la valeur en ..",
      "de-DE": "Wert ändern zu ..",
      "fi-FI": "Muuta arvo ..",
    },

    "sync_changes_with_eln_by_saying": {
      "en-US": "Sync changes in your protocol with the ELN by saying",
      "es-ES": "Sincroniza los cambios en tu protocolo con el ELN diciendo",
      "fr-FR":
          "Synchronisez les modifications de votre protocole avec l'ELN en disant",
      "de-DE":
          "Synchronisieren Sie Änderungen in Ihrem Protokoll mit dem ELN, indem Sie sagen",
      "fi-FI": "Synkronoi muutokset protokollassasi ELN:ään sanomalla",
    },

    "sync_protocol": {
      "en-US": "Sync protocol",
      "es-ES": "Sincronizar protocolo",
      "fr-FR": "Synchroniser le protocole",
      "de-DE": "Protokoll synchronisieren",
      "fi-FI": "Synkronoi protokolla",
    },

    "or_use_the": {
      "en-US": "Or use the",
      "es-ES": "O usa el",
      "fr-FR": "Ou utilisez le",
      "de-DE": "Oder benutzen Sie",
      "fi-FI": "Tai käytä",
    },
    "button": {
      "en-US": "button",
      "es-ES": "botón",
      "fr-FR": "bouton",
      "de-DE": "Taste",
      "fi-FI": "painiketta",
    },

    "find_sample": {
      "en-US": "Find sample [NUMBER]",
      "es-ES": "Buscar muestra ..",
      "fr-FR": "Trouvez l'échantillon ..",
      "de-DE": "finde Muster",
      "fi-FI": "Etsi näyte",
    },

    "with_the_sample_number": {
      "en-US": "With the sample number displayed in the samples section",
      "es-ES": "Con el número de muestra que aparece en la sección de muestras",
      "fr-FR":
          "Avec le numéro de l'échantillon affiché dans la section des échantillons",
      "de-DE": "Mit der Musternummer, die im Abschnitt 'Muster' angezeigt wird",
      "fi-FI": "Näytteen numero näkyy näytteet-osiossa",
    },

    "set_a_timer_by_saying": {
      "en-US": "Set a timer by saying",
      "es-ES": "Se pone en marcha un temporizador diciendo",
      "fr-FR": "Vous réglez une minuterie en disant",
      "de-DE": "Stellen Sie einen Timer ein, indem Sie sagen",
      "fi-FI": "Aseta ajastin sanomalla",
    },

    "set_a_timer": {
      "en-US": "Set a timer for [TIME] ",
      "es-ES": "Establece temporizador de .. ",
      "fr-FR": "Réglez une minuterie pour .. ",
      "de-DE": "Starte einen Timer für .. ",
      "fi-FI": "Käynnistä ajastin ... ",
    },

    "set_a_timer_named_intro": {
      "en-US": "Or create a named timer by saying",
      "es-ES": "O crea un temporizador con nombre diciendo",
      "fr-FR": "Ou créez un minuteur nommé en disant",
      "de-DE": "Oder erstellen Sie einen benannten Timer, indem Sie sagen",
      "fi-FI": "Tai luo nimetty ajastin sanomalla",
    },
    "set_timer_with_name": {
      "en-US": "Set a timer for [TIME] called [TIMER NAME]",
      "es-ES": "Establecer temporizador de .. con nombre ..",
      "fr-FR": "Réglez le minuteur pour .. un nom ..",
      "de-DE": "Timer fur .. mit Namen .. einstellen",
      "fi-FI": "Aseta ajastin nimellä",
    },

    "cancel_timer_named_intro": {
      "en-US": "Or cancel a named timer by saying",
      "es-ES": "O cancela un temporizador con nombre diciendo",
      "fr-FR": "Ou annulez un minuteur nommé en disant",
      "de-DE": "Oder abbrechen Sie einen benannten Timer, indem Sie sagen",
      "fi-FI": "Tai peruuta nimetty ajastin sanomalla",
    },
    "cancel_timer_with_name": {
      "en-US": "Cancel timer [TIMER NAME]",
      "es-ES": "Cancela el temporizador  ..",
      "fr-FR": "Annulez le minuteur ..",
      "de-DE": "Timer .. abbrechen",
      "fi-FI": "Peruuta ajastin nimeltä ..",
    },

    "ask_how_much_time_is_left": {
      "en-US": "Ask how much time is left, by saying",
      "es-ES": "Pregunta cuánto tiempo queda diciendo",
      "fr-FR": "Demandez combien de temps il reste en disant",
      "de-DE": "Fragen Sie, wie viel Zeit noch übrig ist, indem Sie sagen",
      "fi-FI": "Kysy, kuinka paljon aikaa on jäljellä, sanomalla",
    },

    "how_much_time_left": {
      "en-US": "How much time left",
      "es-ES": "Cuanto tiempo queda",
      "fr-FR": "Temps restant",
      "de-DE": "Wie fiel zeit bleibt",
      "fi-FI": "Kuinka paljon aikaa on jäljellä",
    },

    "stop_your_timer": {
      "en-US": "Stop your timer, by saying",
      "es-ES": "Detenga el temporizador, diciendo",
      "fr-FR": "Arrêtez votre minuterie en disant",
      "de-DE": "Stoppen Sie Ihren Timer, indem Sie sagen",
      "fi-FI": "Pysäytä ajastin sanomalla",
    },

    "stop_timer": {
      "en-US": "Stop timer",
      "es-ES": "Detener mi temporizador",
      "fr-FR": "Arrêter minuteur",
      "de-DE": "timer anhalten",
      "fi-FI": "Pysäytä ajastin",
    },

    "set_timer_with_name_by_saying": {
      "en-US": "Set a timer with a name by saying",
      "es-ES": "Establece un temporizador con un nombre diciendo",
      "fr-FR": "Réglez un minuteur avec un nom en disant",
      "de-DE": "Stellen Sie einen Timer mit einem Namen ein, indem Sie sagen",
      "fi-FI": "Aseta ajastin nimellä sanomalla",
    },
    "cancel_timer_by_saying": {
      "en-US": "Cancel a timer by saying",
      "es-ES": "Cancela un temporizador diciendo",
      "fr-FR": "Annulez un minuteur en disant",
      "de-DE": "Timer abbrechen, indem Sie sagen",
      "fi-FI": "Peruuta ajastin sanomalla",
    },
    "cancel_timer": {
      "en-US": "Cancel timer [TIMER NUMBER]",
      "es-ES": "Cancelar temporizador",
      "fr-FR": "Annuler minuteur",
      "de-DE": "Timer abbrechen",
      "fi-FI": "Peruuta ajastin",
    },
    "start_step_timer_by_saying": {
      "en-US": "Start a step timer by saying",
      "es-ES": "Inicia el temporizador del paso diciendo",
      "fr-FR": "Démarrez le minuteur de l'étape en disant",
      "de-DE": "Starten Sie den Schritt-Timer, indem Sie sagen",
      "fi-FI": "Aloita vaiheen ajastin sanomalla",
    },
    "start_step_timer": {
      "en-US": "Start step timer",
      "es-ES": "Iniciar temporizador del paso",
      "fr-FR": "Démarrer le minuteur de l'étape",
      "de-DE": "Schritt-Timer starten",
      "fi-FI": "Aloita vaiheen ajastin",
    },

    "start_cycle_tracker_by_saying": {
      "en-US": "Start cycle tracker by saying",
      "es-ES": "Iniciar contador de ciclos diciendo",
      "fr-FR": "Démarrer le compteur de cycles en disant",
      "de-DE": "Zyklenzähler starten, indem Sie sagen",
      "fi-FI": "Aloita syklilaskuri sanomalla",
    },

    "start_cycle_tracker": {
      "en-US": "start cycle tracker",
      "es-ES": "iniciar contador de ciclos",
      "fr-FR": "démarrer le compteur de cycles",
      "de-DE": "zyklus-zähler starten",
      "fi-FI": "aloita syklilaskuri",
    },

    "add_cycle_by_saying": {
      "en-US": "Add a cycle by saying",
      "es-ES": "Añadir un ciclo diciendo",
      "fr-FR": "Ajouter un cycle en disant",
      "de-DE": "Einen Zyklus hinzufügen, indem Sie sagen",
      "fi-FI": "Lisää sykli sanomalla",
    },

    "add_cycle": {
      "en-US": "add cycle",
      "es-ES": "añadir ciclo",
      "fr-FR": "ajouter un cycle",
      "de-DE": "zyklus hinzufügen",
      "fi-FI": "lisää sykli",
    },

    "complete_cycle": {
      "en-US": "complete cycle",
      "es-ES": "completar ciclo",
      "fr-FR": "compléter le cycle",
      "de-DE": "zyklus abschließen",
      "fi-FI": "täydennä sykli",
    },

    "or": {
      "en-US": "or",
      "es-ES": "o",
      "fr-FR": "ou",
      "de-DE": "oder",
      "fi-FI": "tai",
    },

    "no_cycle_counter_active": {
      "en-US":
          "There is no cycle tracker active, do you want me to open one now?",
      "es-ES":
          "No hay un contador de ciclos activo, ¿quieres que abra uno ahora?",
      "fr-FR":
          "Il n'y a pas de compteur de cycles actif, voulez-vous que j'en ouvre un maintenant ?",
      "de-DE": "Es ist kein Zyklenzähler aktiv, soll ich einen jetzt öffnen?",
      "fi-FI":
          "Ei ole aktiivista syklilaskuria, haluatko minun avaavan yhden nyt?",
    },

    "switch_to_protocol_by_saying": {
      "en-US": "Switch to protocol by saying",
      "es-ES": "Cambie al protocolo diciendo",
      "fr-FR": "Passez au protocole en disant",
      "de-DE": "Wechseln Sie zum Protokoll, indem Sie sagen",
      "fi-FI": "Siirry protokollaan sanomalla",
    },

    "switch_to_protocol": {
      "en-US": "Switch to protocol [NUMBER]",
      "es-ES": "Cambiar al protocolo ..",
      "fr-FR": "Passage au protocole ..",
      "de-DE": "Umschalten auf protokoll ..",
      "fi-FI": "Siirry protokollaan ..",
    },

    "with_the_protocol_number": {
      "en-US":
          "Using the numerical order of your protocol within the experiment",
      "es-ES":
          "Usando el orden numérico de su protocolo dentro del experimento",
      "fr-FR":
          "En utilisant l'ordre numérique de votre protocole dans l'expérience",
      "de-DE":
          "Verwenden Sie die numerische Reihenfolge Ihres Protokolls innerhalb des Experiments",
      "fi-FI": "Käyttämällä kokeessa protokollasi numeerista järjestystä",
    },

    "make_ascenscia_stop_speaking": {
      "en-US": "Make Ascenscia stop speaking, by saying",
      "es-ES": "Haz que Ascenscia deje de hablar, diciendo",
      "fr-FR": "Faire cesser Ascenscia de parler, en disant",
      "de-DE": "Bringen Sie Ascenscia zum Schweigen, indem Sie sagen",
      "fi-FI": "Pakota Ascenscia lopettamaan puhuminen sanomalla",
    },

    "stop_speaking": "Stop speaking",

    "stop_note_by_saying": {
      "en-US": "Stop your note, by saying",
      "es-ES": "Detenga su nota, diciendo",
      "fr-FR": "Arrêtez votre note, en disant",
      "de-DE": "Beenden Sie Ihre Notiz, indem Sie sagen",
      "fi-FI": "Lopeta muistiinpanosi sanomalla",
    },

    "stop_note": "Stop note",

    "feedback": {
      "en-US": "feedback",
      "es-ES": "comentarios",
      "fr-FR": "feedback",
    },
  };
}

class DialogTitle {
  static final String areYouSure = "Are you sure?";
  static final String areYouSureBeta = "New Functionality!";
}

class DialogMessage {
  static final String acceptAgreement =
      "By clicking 'OK', you are indicating that you no longer wish to accept the terms of service. Consequently, you will lose access to this application.";
  static final String logoutAccount =
      "You will be signed out of your account and need to sign in again to access your account.";
  static final String logoutEln =
      "You will be signed out of your ELN and need to sign in again to access your ELN.";
  static final String deleteNote =
      "You are about to delete this note. After deleting you can't access it anymore?";
  static final String tableMode =
      "This is a beta functionality, so we are testing it out. If you have feedback or suggestions please contact us at  support@ascenscia.ai. \n\n You are about to go to move to Table mode, which means that you will leave Protocol mode, do you still want to proceed?";
  static final String exitTableMode =
      "You are about to go to exit Table mode, which means that you will go to Protocol mode, do you still want to proceed?";
}

class DialogActions {
  static final String cancel = "Cancel";
  static final String logout = "Logout";
  static final String delete = "Delete";
  static final String proceed = "Continue";
}

final class SnackBarMessage {
  static final String loginFailed = "Login failed.";
  static final String loginSucceeded = "Login succeeded.";
  static final String noteProtocolized = "Note protocolized";
}

final class SettingsTitle {
  static final String wakeword = "Wakeword";
  static final String language = "Language";
  static final String translationLanguage = "Translation language";
  static final String languageSettings = "Language settings";
  static final String generalTTSLanguage = "General TTS language";
  static final String protocolLanguage = "Protocol language";
  static final String privateMode = "AI Mode";
  static final String voice = "Voice";
  static final String sensitivity = "Sensitivity";
  static final String cutOffTime = "Cut off time";
  static final String reactivation = "Reactivation";
  static final String voiceSpeed = "Voice speed";
  static final String bluetooth = "Bluetooth";
  static final String advancedSettings = "Advanced";
  static final String bluetoothMode = "BT Mode";
  static final String bluetoothProfile = "BT Profile";
  static final String darkMode = "Dark mode";
  static final String tutorial = "Tutorial";
  static final String termsOfService = "Terms of Service";
  static final String muteProtocolSteps = "Silent protocol";
  static final String smartProtocolSteps = "Smart steps";
}

final class SettingsSubtitle {
  static final String activateCommands = "To activate commands";
  static final String accepted = "Accepted";
  static final String languageSettings =
      "Commands, Translation, Responses, Protocol";
  static final String languageSpeechRecognition =
      "For speech recognition and commands";
  static final String languageTranslateNotes =
      "Language to translate your notes";
  static final String languageTTS = "Text-to-speech language";
  static final String privateTurnOff =
      "Use AI for commands, protocolization, summerization, translation and cleaning text";
  static final String voiceSettings = "Sensitivity, Cut off, Gap, Voice Speed";
  static final String voiceSensitivity =
      "How strict the engine is in detecting speech";
  static final String voiceCutOffTime =
      "Time it takes the assistant to automatically stop recording after you stopped dictating";
  static final String voiceReactivation =
      "Time it takes to reset silence count";
  static final String voiceSpeed = "How fast Ascenscia reads protocol steps";
  static final String bluetoothSettings = "Mode, profile";
  static final String bluetoothAdvanced = "Advanced";
  static final String muteProtocolSteps = "Don't speak out the protocol steps";
  static final String smartProtocolSteps =
      "Automatically ask to set timers or open tables";

  // Generic
  static final String available = "Available";
  static final String notAvailable = "Not available";
  static final String enabled = "Enabled";
  static final String disabled = "Disabled";
}

final class TableSettingsTitle {
  static final String selectMode = "Select mode";
  static final String direction = "Direction";
  static final String autoMode = "Auto mode";
  static final String onlyNumbers = "Only numbers";
  static final String muteTable = "Mute table";
}

final class TableSettingsSubtitle {
  static final String selectMode = "Filling in mode or read mode";
  static final String direction = "Select desired direction";
  static final String autoMode = "Move to the next cell automatically";
  static final String onlyNumbers =
      "The cells to be filled should only contain numbers";
  static final String muteTable = "Don't speak headers when navigating";
}

final class TableHelpTitle {
  static final String startTable = '"Start table"';
  static final String repeatCell = '"Repeat cell"';
  static final String nextCell = '"Next cell"';
  static final String previousCell = '"Previous cell"';
  static final String skipCells = '"Skip X cells"';
  static final String adjacentRow = '${'Next row'} or ${'Previous row'}';
  static final String adjacentColumn =
      '${'Next column'} or ${'Previous column'}';
}

final class ElnNames {
  static final String elabJournal = "ElabJournal";
  static final String rSpace = "RSpace";
  static final String labFolder = "LabFolder";
  static final String labOperator = "LabOperator";
  static final String biovia = "Biovia";
  static final String elabFTW = "ElabFTW";
  static final String labGuru = "LabGuru";
}

final class ElnTitles {
  static final String elabJournal = "Scan QR";
  static final String rSpace = "RSpace login";
  static final String labFolder = "LabFolder";
  static final String labGuru = "LabGuru";
  static final String labOperator = "LabOperator";
  static final String biovia = "BIOVIA Notebook";
  static final String elabFTW = "ElabFTW";
  static final String sciNote = "SciNote";
  static final String clickUp = "ClickUp";
}

final class TextChecks {
  final RegExp timeUnitRegExp = RegExp(
      r'\b-?\d+(\.\d+)?(?:-\d+(\.\d+)?)?\s?(?:second|s|seconds|sec|secs|minute|minutes|min|mins|hour|hours|hr|hrs|h)\b');
}

final Map<String, String> numberMap = {
  "zero": "0",
  "one": "1",
  "two": "2",
  "three": "3",
  "four": "4",
  "five": "5",
  "six": "6",
  "seven": "7",
  "eight": "8",
  "nine": "9",
  "ten": "10",
  "eleven": "11",
  "twelve": "12",
  "thirteen": "13",
  "fourteen": "14",
  "fifteen": "15",
  "sixteen": "16",
  "seventeen": "17",
  "eighteen": "18",
  "nineteen": "19",
  "twenty": "20",
  "twenty one": "21",
  "twenty two": "22",
  "twenty three": "23",
  "twenty four": "24",
  "twenty five": "25",
  "twenty six": "26",
  "twenty seven": "27",
  "twenty eight": "28",
  "twenty nine": "29",
  "thirty": "30",
  "thirty one": "31",
  "thirty two": "32",
  "thirty three": "33",
  "thirty four": "34",
  "thirty five": "35",
  "thirty six": "36",
  "thirty seven": "37",
  "thirty eight": "38",
  "thirty nine": "39",
  "forty": "40",
  "forty one": "41",
  "forty two": "42",
  "forty three": "43",
  "forty four": "44",
  "forty five": "45",
  "forty six": "46",
  "forty seven": "47",
  "forty eight": "48",
  "forty nine": "49",
  "fifty": "50",
  "fifty one": "51",
  "fifty two": "52",
  "fifty three": "53",
  "fifty four": "54",
  "fifty five": "55",
  "fifty six": "56",
  "fifty seven": "57",
  "fifty eight": "58",
  "fifty nine": "59",
  "sixty": "60",
  "sixty one": "61",
  "sixty two": "62",
  "sixty three": "63",
  "sixty four": "64",
  "sixty five": "65",
  "sixty six": "66",
  "sixty seven": "67",
  "sixty eight": "68",
  "sixty nine": "69",
  "seventy": "70",
  "seventy one": "71",
  "seventy two": "72",
  "seventy three": "73",
  "seventy four": "74",
  "seventy five": "75",
  "seventy six": "76",
  "seventy seven": "77",
  "seventy eight": "78",
  "seventy nine": "79",
  "eighty": "80",
  "eighty one": "81",
  "eighty two": "82",
  "eighty three": "83",
  "eighty four": "84",
  "eighty five": "85",
  "eighty six": "86",
  "eighty seven": "87",
  "eighty eight": "88",
  "eighty nine": "89",
  "ninety": "90",
  "ninety one": "91",
  "ninety two": "92",
  "ninety three": "93",
  "ninety four": "94",
  "ninety five": "95",
  "ninety six": "96",
  "ninety seven": "97",
  "ninety eight": "98",
  "ninety nine": "99"
};

final class ElnImages {
  static final String rSpace =
      "https://store-images.s-microsoft.com/image/apps.27424.9f613b82-c06d-4945-b485-c937d1143fe1.06557e50-7d0d-41e9-a5b7-a9cd600985a2.20461b29-72e5-4386-a343-bc325e561076.png";
  static final String labFolder =
      "assets/images/connection_logos/labfolder.png";
  static final String labOperator =
      "assets/images/connection_logos/laboperator.png";
  static final String biovia = "assets/images/connection_logos/biovia_logo.png";
  static final String elabFTW =
      "assets/images/connection_logos/elabftw-logo.png";
  static final String sciNote =
      "assets/images/connection_logos/scinote-logo.png";
  static final String labGuru = "assets/images/connection_logos/labguru.png";
  static final String clickUp = "assets/images/connection_logos/clickup.png";
}

final class ElnHintText {
  static final String username = "Username";
  static final String email = "Email address";
  static final String password = "Password";
  static final String organizationName = "Organization Name";
  static final String appId = "App Id";
  static final String secret = "Secret";
  static final String url = "URL";
  static final String connectionUrl = "Connection url";
  static final String apiKey = "API Key";
  static final String activateCommands = "To activate commands";
  static final String accepted = "Accepted";
  static final String languageSettings =
      "Commands, Translation, Responses, Protocol";
  static final String languageSpeechRecognition =
      "For speech recognition and commands";
  static final String languageTranslateNotes =
      "Language to translate your notes";
  static final String languageTTS = "Text-to-speech language";
  static final String privateTurnOff =
      "Turn off protocolize, summarize, and translation";
  static final String voiceSettings = "Sensitivity, Cut off, Gap, Voice Speed";
  static final String voiceSensitivity =
      "How strict the engine is in detecting speech";
  static final String voiceCutOffTime =
      "Time it takes the assistant to automatically stop recording after you stopped dictating";
  static final String voiceReactivation =
      "Time it takes to reset silence count";
  static final String voiceSpeed = "How fast Ascenscia reads protocol steps";
  static final String bluetoothSettings = "Mode, profile";
  static final String bluetoothAdvanced = "Advanced";

  // Generic
  static final String available = "Available";
  static final String notAvailable = "Not available";
  static final String enabled = "Enabled";
  static final String disabled = "Disabled";
}

final class ButtonActions {
  // Generic
  static final String exit = "Exit";
  static final String back = "Back";
  static final String next = "Next";
  static final String cont = "Continue";
}
