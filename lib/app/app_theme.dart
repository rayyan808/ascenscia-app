import 'package:elementa/app/ui_constants.dart';
import 'package:elementa/app/utilities/hex_color.dart';
import 'package:flutter/material.dart';

var appMainTheme = ThemeData(
    // platform: TargetPlatform.iOS,
    // fontFamily: 'PTSans',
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
        button: TextStyle(
            color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
        headline1: TextStyle(
            color: UiConstants.secondaryColor,
            fontSize: 24,
            fontWeight: FontWeight.bold),
        headline2: TextStyle(
            color: UiConstants.secondaryColor,
            fontSize: 40,
            fontWeight: FontWeight.bold)),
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
