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
      colors: [HexColor("#F2F3F9"),  HexColor("#F2F3F9"), HexColor("#F2F3F9")],
      stops: [0.01, 0.5, 1]);

  static final redAccent = HexColor("#FF4F9A");
  static final modalBackground = HexColor("#2A2E43");
  static final Map<String, int> elnTiles = {"ElabJournal" : 0, "empty": 0, "RSpace" : 1, "Google" : 2, "LabFolder": 3};
  static final Map<int, String> languageEncodingsTranslation = {2 : "en", 3 : "fr", 4 : "ja", 5 : "de"};
  static final Map<int, String> languageEncodings = {2 : "en-US", 3: "fr-FR", 4 : "de-DE", 5 : "ja-JP", 6: "es-ES"};
  static final Map<int, String> wakewordEncodings = {2 : "keyword.table", 3: "heyelly.table"};
  static final Map<String, String> encodingsToLanguage = {"en-US" : "English", "fr-FR": "French", "de-DE" : "German", "ja-JP" : "Japanese"};
  static final Map<int, String> bluetoothProfiles = {2: "Normal", 3: "Communication",4 : "Voice Recognition", 5 : "Voice Call", 6 : "Default", 7 : "Unprocessed"};

  // UI Mappings for timeline CHECK WITH TIMELINE SERVICE WHICH BELONGS TO WHICH
  static final Map<int, IconData> timeLineIcons = {0 : Icons.check, 1: Icons.rate_review, 2 : Icons.search, 3 : Icons.timer, 4: Icons.photo};
  static final Map<int, Color> timeLineColors = {0 : Colors.green, 1: Colors.lightGreen, 2 : UiConstants.primaryColor, 3 : Colors.yellow};

  static final Map<String, dynamic> UIElementsLanguage = {

    // Logging in and experiments screen
    'logging_you_in' : {
      "en-US" : "Logging you in.. ",
      "es-ES": "Iniciando sesión..",
      "fr-FR" : "Se connecter"},

    "choose" : {
      "en-US" : "Choose",
      "es-ES": "Elegir",
      "fr-FR" : "Choisir"},

    "loading" : {
      "en-US" : "Loading",
      "es-ES": "Cargando",
      "fr-FR" : "Chargement"},

    "getting_things_ready" : {
      "en-US" : "Getting things ready",
      "es-ES": "Preparando las cosas",
      "fr-FR" : "Préparer les choses"},

    "my_experiments" : {
      "en-US" : "My experiments",
      "es-ES": "Mis experimentos",
      "fr-FR" : "Mes expériences"},

    "search_name" : {
      "en-US" : "Search name",
      "es-ES": "Buscar nombre",
      "fr-FR" : "Recherche de nom"},

    // Tabs homescreen
    "settings" : {
      "en-US" : "Settings",
      "es-ES": "Parámetros",
      "fr-FR" : "Paramètres"},

    "experiments" : {
      "en-US" : "Settings",
      "es-ES": "Experimentos",
      "fr-FR" : "Expériences" },

    "profile" : {
      "en-US" : "Profile",
      "es-ES": "Perfil",
      "fr-FR" : "Profil"
    },

    // Profile
    "your_statistics" : {
      "en-US" : "Your statistics",
      "es-ES": "Tus estadísticas",
      "fr-FR" : "Vos statistiques"},

    "notes_taken" : {
      "en-US" : "Notes taken",
      "es-ES": "Notas realizadas",
      "fr-FR" : "Notes prises"},

    "steps_taken" : {
      "en-US" : "Steps taken",
      "es-ES": "Pasos dados",
      "fr-FR" : "Démarches entreprises"},

    "hours_saved" : {
      "en-US" : "Hours saved",
      "es-ES": "Horas ahorradas",
      "fr-FR" : "Heures économisées"},

    "badges_earned" : {
      "en-US" : "Badges earned",
      "es-ES": "Insignias obtenidas",
      "fr-FR" : "Badges gagnés"},


    // Before you start (ANDROID ONLY)
    "before_you_start" : {
      "en-US" : "Before you start",
      "es-ES": "Antes de empezar",
      "fr-FR" : "Avant de commencer"},

    "before_you_start_msg" : {
      "en-US" : "For Elementa to work properly you need to give it accessibility rights. We ask this so you can even turn off your screen while working! This way you save valuable battery life ;) \n Make sure you turn on accessibility for 'elementavoiceservice'",
      "es-ES": "Para que Elementa funcione correctamente debes darle derechos de accesibilidad. Te pedimos que lo hagas para que puedas incluso apagar la pantalla mientras trabajas. De este modo, ahorrarás una valiosa vida de la batería ;) \n Asegúrate de habilitar la accesibilidad para 'elementavoiceservice'.",
      "fr-FR" : "Pour qu'Elementa fonctionne correctement, vous devez lui donner des droits d'accessibilité. Nous vous demandons de le faire afin que vous puissiez même éteindre l'écran lorsque vous travaillez. Vous économisez ainsi une précieuse batterie ;) \n Assurez-vous d'activer l'accessibilité pour 'elementavoiceservice'."},

    "before_you_start_btn" : {
      "en-US" : "Go to settings",
      "es-ES": "Ir a la configuración",
      "fr-FR" : "Aller aux paramètres"},


    // Experiment screen tabs
    "protocol" : {
      "en-US" : "Protocol",
      "es-ES": "Protocolo",
      "fr-FR" : "Protocole"},

    "samples" : {
      "en-US" : "Samples",
      "es-ES": "Muestras",
      "fr-FR" : "Échantillons"},

    "notes" : {
      "en-US" : "Notes",
      "es-ES": "Notas",
      "fr-FR" : "Notes"},

    "timeline" : {
      "en-US" : "Timeline",
      "es-ES": "Cronología",
      "fr-FR" : "Chronologie"},


    // Experiment buttons
    "exit" : {
      "en-US" : "Exit",
      "es-ES": "Salida",
      "fr-FR" : "Quitter"},

    "inactive" : {
      "en-US" : "Inactive",
      "es-ES": "Inactivo",
      "fr-FR" : "Inactif"},

    "add_photo_note" : {
      "en-US" : "Add photo note",
      "es-ES": "Añadir nota fotográfica",
      "fr-FR" : "Ajoutez une note photo"},

    "upload_notes" : {
      "en-US" : "Upload notes",
      "es-ES": "Subir notas",
      "fr-FR" : "Télécharger des notes"},


    // Empty states
    "no_samples_found" : {
      "en-US" : "No samples found.",
      "es-ES": "No se encontraron muestras.",
      "fr-FR" : "Aucun échantillon trouvé."},

    "no_notes_added" : {
      "en-US" : "No notes added yet.",
      "es-ES": "No se han añadido notas.",
      "fr-FR" : "Aucune note ajoutée."},

    // Overlays notes
    "transcribing_notes" : {
      "en-US" : "Transcribing notes",
      "es-ES": "Transcribir notas",
      "fr-FR" : "Transcription des notes"},

    "sending_notes" : {
      "en-US" : "Sending notes",
      "es-ES": "Envío de notas",
      "fr-FR" : "Envoi des notes"},

    // Note details
    "note_details" : {
      "en-US" : "Note details",
      "es-ES": "Detalles de la nota",
      "fr-FR" : "Détails des notes"},


    "delete_note" : {
      "en-US" : "Delete note",
      "es-ES": "borrar nota",
      "fr-FR" : "Supprimer la note"},

    "share_note" : {
      "en-US" : "Share note",
      "es-ES": "Compartir nota",
      "fr-FR" : "Partager la note"},

    "translate_note" : {
      "en-US" : "Translate note",
      "es-ES": "Traducir la nota",
      "fr-FR" : "Traduire la note"},

    "edit_note" : {
      "en-US" : "Edit note",
      "es-ES": "Editar nota",
      "fr-FR" : "Modifier la note"},


    // Timeline events
    "protocol_started" : {
      "en-US" : "Protocol started",
      "es-ES": "Protocolo iniciado",
      "fr-FR" : "Début du protocole"},

    "note_taken" : {
      "en-US" : "Note taken",
      "es-ES": "Nota tomada",
      "fr-FR" : "Note prise"},

    "step_note_taken_at" : {
      "en-US" : "Step note taken at ",
      "es-ES": "Nota de paso tomada en",
      "fr-FR" : "Note d'étape prise à"},

    "you_traversed_from" : {
      "en-US" : "You traversed from ",
      "es-ES": "has cruzado de ",
      "fr-FR" : "Vous avez traversé de "},

    "to" : {
      "en-US" : "to ",
      "es-ES": "a ",
      "fr-FR" : "à "},

    "photo_note_added" : {
      "en-US" : "Photo note added",
      "es-ES": "Nota fotográfica añadida",
      "fr-FR" : "Note de photo ajoutée"},

    "asked_location" : {
      "en-US" : "Asked location for sample ",
      "es-ES": "Ubicación solicitada para la muestra ",
      "fr-FR" : "Lieu demandé pour l'échantillon "},

    "timer_set_for" : {
      "en-US" : "Timer set for ",
      "es-ES": "Temporizador ajustado para ",
      "fr-FR" : "Minuterie réglée pour "},


    // Save overlay
    "are_you_sure" : {
      "en-US" : "Are you sure?",
      "es-ES": "¿Está seguro?",
      "fr-FR" : "Vous êtes sûr?"},

    "are_you_sure_msg" : {
      "en-US" : "You are about to end this experiment. Do you want to save you progress and continue later?",
      "es-ES": "Estás a punto de terminar este experimento. ¿Quieres guardar tu progreso y continuar más tarde?",
      "fr-FR" : "Vous êtes sur le point de terminer cette expérience. Voulez-vous sauvegarder votre progression et continuer plus tard ?"},

    "save" : {
      "en-US" : "Save",
      "es-ES": "Guardar",
      "fr-FR" : "Enregistrer"},

    "dont_save" : {
      "en-US" : "Don't save",
      "es-ES": "No guardar",
      "fr-FR" : "Ne pas enregistrer"},

    "cancel" : {
      "en-US" : "cancel",
      "es-ES": "Cancelar",
      "fr-FR" : "Annuler"},

    // TODO NOTES SEND OVERLAY

    // TODO NOTIFICATIONS

    // TODO SETTINGS

    // TODO HELP
  };
}
