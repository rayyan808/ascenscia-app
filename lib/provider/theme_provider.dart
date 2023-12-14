import "package:ascenscia/app/app_theme.dart";
import "package:flutter/material.dart";

class ThemeProvider extends ChangeNotifier {
  ThemeData _theme = appMainTheme;
  ThemeData get theme => _theme;

  void toggleTheme(){
    final isDark = _theme == appDarkTheme;
    if (isDark) {
      _theme = appMainTheme;
    } else {
      _theme = appDarkTheme;
    }
  }
  void notifyListeners();
}