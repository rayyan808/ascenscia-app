import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/app/utilities/hex_color.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

var appMainTheme = ThemeData(
    useMaterial3: false,
    // platform: TargetPlatform.iOS,
    colorScheme: ColorScheme.fromSeed(
      primary: UiConstants.primaryColor,
      onPrimaryContainer: UiConstants.modalBackground,
      secondary: UiConstants.secondaryColor,
      onSecondaryContainer: UiConstants.textColor,
      seedColor: UiConstants.primaryColor,
      background: UiConstants.backgroundColor,
      brightness: Brightness.light,
      shadow: UiConstants.shadowColor,
      surface: UiConstants.whiteColor,
      tertiary: UiConstants.secondaryColor, // USER FOR OVERLAYS
      surfaceVariant: Colors.white54 // USED FOR SETTINGSBACKGROUND
    ),
    disabledColor: UiConstants.primaryColorFaded,
    indicatorColor: UiConstants.informationTextColor,
    unselectedWidgetColor: UiConstants.secondaryColor,
    shadowColor: HexColor("#EFEFEF"),
    fontFamily: 'Rubik',
    brightness: Brightness.light,
    primaryColor: UiConstants.primaryColor, //@TODO: Removed buttonColor due to deprecation, do we need a replacement?
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: UiConstants.primaryColor,
      ),
    ),
    iconTheme: IconThemeData(color: UiConstants.secondaryColor),
    buttonTheme: ButtonThemeData(
        buttonColor: UiConstants.primaryColor,
        height: 52,
        shape: RoundedRectangleBorder(
            borderRadius: new BorderRadius.circular(10.0))),
    textTheme: TextTheme(
        
        displaySmall:GoogleFonts.openSans(
            color: UiConstants.secondaryColor,
            fontSize: 18,
            fontWeight: FontWeight.w400
            ),
        displayMedium: GoogleFonts.openSans(
            color: UiConstants.secondaryColor,
            fontSize: 24,
            fontWeight: FontWeight.w400),
        displayLarge: GoogleFonts.openSans(
            color: UiConstants.secondaryColor,
            fontSize: 22,
            fontWeight: FontWeight.w400),
        labelLarge: GoogleFonts.openSans(
            color: UiConstants.whiteColor,
            fontSize: 16,
            fontWeight: FontWeight.w400),
    ),
    listTileTheme: ListTileThemeData(
      tileColor: UiConstants.whiteColor,
    ),
    
    inputDecorationTheme: InputDecorationTheme(
        enabledBorder: const OutlineInputBorder(
          borderSide: const BorderSide(
            color: Colors.white,
            width: 0.0,
          ),
          borderRadius: const BorderRadius.all(
            const Radius.circular(10.0),
          ),
        ),
        border: new OutlineInputBorder(
          borderRadius: const BorderRadius.all(
            const Radius.circular(10.0),
          ),
        ),
        filled: true,
        hintStyle: new TextStyle(
            color: HexColor("#78849E"),
            fontWeight: FontWeight.w400,
            fontSize: 15),
        // hintText: "Type in your text",
        fillColor: Colors.white));

        
var appDarkTheme = ThemeData(
    useMaterial3: false,
    // platform: TargetPlatform.iOS,
    colorScheme: ColorScheme.fromSeed(
      primary: UiConstants.primaryColor,
      onPrimaryContainer: UiConstants.modalDarkBackground,
      secondary: UiConstants.secondaryDarkColor,
      onSecondaryContainer: UiConstants.textDarkColor,
      seedColor: UiConstants.primaryDarkColor,
      background: UiConstants.backgroundDarkColor,
      brightness: Brightness.dark,
      shadow: UiConstants.shadowDarkColor,
      surface: UiConstants.surfaceDarkColor,
      tertiary: UiConstants.surfaceDarkColor, // USER FOR OVERLAYS
      surfaceVariant: UiConstants.backgroundDarkColor,
    ),
    canvasColor: UiConstants.backgroundDarkColor,
    unselectedWidgetColor: UiConstants.primaryColor, // USED FOR TITLE OF EXPEIMENT
    disabledColor: UiConstants.primaryColorFaded,
    indicatorColor: UiConstants.informationDarkTextColor,
    shadowColor: HexColor("#363434"),
    fontFamily: 'Rubik',
    brightness: Brightness.dark,
    primaryColor: UiConstants.primaryDarkColor, //@TODO: Removed buttonColor due to deprecation, do we need a replacement?
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: UiConstants.primaryDarkColor,
      ),
    ),
    iconTheme: IconThemeData(color: UiConstants.iconDarkColor),
    buttonTheme: ButtonThemeData(
        buttonColor: UiConstants.primaryDarkColor,
        height: 52,
        shape: RoundedRectangleBorder(
            borderRadius: new BorderRadius.circular(10.0))),
    textTheme: TextTheme(
        displaySmall: GoogleFonts.openSans(
            color: UiConstants.secondaryDarkColor,
            fontSize: 18,
            fontWeight: FontWeight.w400
            ),
        displayMedium: GoogleFonts.openSans(
            color: UiConstants.secondaryDarkColor,
            fontSize: 24,
            fontWeight: FontWeight.w400),
        displayLarge: GoogleFonts.openSans(
            color: UiConstants.secondaryDarkColor,
            fontSize: 22,
            fontWeight: FontWeight.w400),
        labelLarge: GoogleFonts.openSans(
            color: UiConstants.whiteColor,
            fontSize: 16,
            fontWeight: FontWeight.w400),
        bodyMedium: GoogleFonts.openSans(
            color: UiConstants.secondaryDarkColor,
            fontSize: 14,
            fontWeight: FontWeight.w400
            ),
        
    ),
    listTileTheme: ListTileThemeData(
      tileColor: UiConstants.surfaceDarkColor,
    ),
    
    inputDecorationTheme: InputDecorationTheme(
        enabledBorder: const OutlineInputBorder(
          borderSide: const BorderSide(
            color: Colors.white,
            width: 0.0,
          ),
          borderRadius: const BorderRadius.all(
            const Radius.circular(10.0),
          ),
        ),
        border: new OutlineInputBorder(
          borderRadius: const BorderRadius.all(
            const Radius.circular(10.0),
          ),
        ),
        filled: true,
        hintStyle: new TextStyle(
            color: HexColor("#9eaac0"),
            fontWeight: FontWeight.w400,
            fontSize: 15),
        // hintText: "Type in your text",
        fillColor: UiConstants.backgroundDarkColor));
