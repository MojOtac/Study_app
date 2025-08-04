import 'package:flutter/material.dart';

ThemeData lightMode = ThemeData(
  fontFamily: 'NunitoSans',
  brightness: Brightness.light,
  colorScheme: ColorScheme.light(
    surface: Color.fromARGB(255, 255, 253, 246),
    primary: Color.fromARGB(255, 221, 235, 157),
    secondary: Color.fromARGB(255, 160, 200, 120),
    inversePrimary: Color.fromARGB(255, 36, 37, 38),
  )
);

ThemeData darkMode = ThemeData(
  fontFamily: 'NunitoSans',
  brightness: Brightness.dark,
  colorScheme: ColorScheme.dark(
    surface: Color.fromARGB(255, 36, 37, 38),
    primary: Color.fromARGB(155, 141, 236, 180),
    secondary: Color.fromARGB(200, 35, 204, 103),
    inversePrimary: Color.fromARGB(255, 255, 253, 246),
  )
);