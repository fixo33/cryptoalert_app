import 'package:flutter/material.dart';

class AppTheme {
  static final ThemeData lightTheme = ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: Colors.cyanAccent),
    useMaterial3: true,
    textTheme: TextTheme(
      headlineLarge: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 32.0,
        fontWeight: FontWeight.bold,
      ),
      bodyLarge: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 16.0,
      ),
      // Agrega más estilos según sea necesario
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: MaterialStateProperty.resolveWith<Color>(
        (states) => states.contains(MaterialState.selected)
            ? Colors.cyanAccent // Color cuando está checked
            : Colors.grey, // Color cuando NO está checked
      ),
    ),
    // Otros parámetros de personalización
  );

  static final ThemeData darkTheme = ThemeData(
    colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.cyanAccent, brightness: Brightness.dark),
    useMaterial3: true,
    textTheme: TextTheme(
      headlineLarge: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 32.0,
        fontWeight: FontWeight.bold,
      ),
      bodyLarge: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 16.0,
      ),
      // Agrega más estilos según sea necesario
    ),
    // Otros parámetros de personalización
    checkboxTheme: CheckboxThemeData(
      fillColor: MaterialStateProperty.resolveWith<Color>(
        (states) => states.contains(MaterialState.selected)
            ? Colors.cyanAccent // Color cuando está checked
            : Colors.grey, // Color cuando NO está checked
      ),
    ),
  );
}
