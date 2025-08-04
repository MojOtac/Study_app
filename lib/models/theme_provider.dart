import 'package:flutter/material.dart';
import 'package:study_app/database/local_database.dart';
import 'package:study_app/theme/theme.dart';

class ThemeProvider with ChangeNotifier {
  ThemeData _themeData = lightMode;

  ThemeData get themeData => _themeData;

  Future<void> initTheme() async{
    final db = LocalDatabase();
    int isDark = db.isDarkMode;
    _themeData = isDark == 1 ? darkMode : lightMode;
    notifyListeners();
  }

  void toggleTheme() async{
    if (_themeData == lightMode) {
      _themeData = darkMode;
      await LocalDatabase().updateDarkMode(1);
    } else {
      _themeData = lightMode;
      await LocalDatabase().updateDarkMode(0);
    }
    notifyListeners();
  }

}