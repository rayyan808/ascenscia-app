import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/app/utilities/hex_color.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

var appMainTheme = ThemeData(
    // platform: TargetPlatform.iOS,
    backgroundColor: UiConstants.backgroundColor,
    fontFamily: 'Rubik',
    brightness: Brightness.light,
    primaryColor: UiConstants.primaryColor, //@TODO: Removed buttonColor due to deprecation, do we need a replacement?
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        primary: UiConstants.primaryColor,
      ),
    ),
    buttonTheme: ButtonThemeData(
        buttonColor: UiConstants.primaryColor,
        height: 52,
        shape: RoundedRectangleBorder(
            borderRadius: new BorderRadius.circular(10.0))),
    textTheme: TextTheme(
        button: GoogleFonts.karla(
            color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
        headline1: GoogleFonts.karla(
            color: UiConstants.secondaryColor,
            fontSize: 24,
            fontWeight: FontWeight.w600
            ),
        headline2: GoogleFonts.karla(
            color: UiConstants.secondaryColor,
            fontSize: 40,
            fontWeight: FontWeight.w600)),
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
            fontWeight: FontWeight.bold,
            fontSize: 15),
        // hintText: "Type in your text",
        fillColor: Colors.white));
