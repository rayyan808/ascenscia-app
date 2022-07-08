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
  static final Map<int, String> languageEncodings = {2 : "en-US", 3: "fr-FR", 4 : "de-DE", 5 : "ja-JP"};
  static final Map<int, String> protocolNarrationLanguageEncoding = {2 : "en-US", 3: "es-ES"};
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
      "fr-FR" : ""},

    "getting_things_ready" : {
      "en-US" : "Getting things ready",
      "es-ES": "Preparando las cosas",
      "fr-FR" : ""},

    "my_experiments" : {
      "en-US" : "My experiments",
      "es-ES": "Mis experimentos",
      "fr-FR" : ""},

    "search_name" : {
      "en-US" : "Search name",
      "es-ES": "Buscar nombre",
      "fr-FR" : ""},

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
      "es-ES": "Tus estadísticas"},
    "notes_taken" : {
      "en-US" : "Notes taken",
      "es-ES": "Notas realizadas"},
    "steps_taken" : {
      "en-US" : "Steps taken",
      "es-ES": "Pasos dados"},
    "hours_saved" : {
      "en-US" : "Hours saved",
      "es-ES": "Horas ahorradas"},
    "badges_earned" : {
      "en-US" : "Badges earned",
      "es-ES": "Insignias obtenidas"},

  };
}
