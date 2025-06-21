import 'package:flutter/material.dart';
// Añade este import para los colores centralizados
import 'package:tradevigil/shared/theme/app_colors.dart';

class AppTheme {
  static final ThemeData lightTheme = ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.accent),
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
            ? AppColors.accent // Color cuando está checked
            : Colors.grey, // Color cuando NO está checked
      ),
    ),
    // Aquí defines el aspecto por defecto de todos los Dialogs:
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.primary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: Color.alphaBlend(
        Colors.white.withOpacity(0.10), // Color que va encima
        AppColors.primary, // Color base
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      textStyle: const TextStyle(color: Colors.white),
      elevation: 8,
    ),
    dropdownMenuTheme: DropdownMenuThemeData(
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Color.alphaBlend(
          Colors.white.withOpacity(0.10), // Color que va encima
          AppColors.primary, // Color base
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          vertical: 12.0,
          horizontal: 12.0,
        ),
        hintStyle: const TextStyle(color: Colors.white),
      ),
      menuStyle: MenuStyle(
        backgroundColor: MaterialStateProperty.all<Color>(
          Color.alphaBlend(
            Colors.white.withOpacity(0.10), // Color que va encima
            AppColors.primary, // Color base
          ),
        ),
      ),
    ),
    // Otros parámetros de personalización
  );

  static final ThemeData darkTheme = ThemeData(
    colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.accent, brightness: Brightness.dark),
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
            ? AppColors.accent // Color cuando está checked
            : Colors.grey, // Color cuando NO está checked
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: Color.alphaBlend(
        Colors.white.withOpacity(0.10), // Color que va encima
        AppColors.primary, // Color base
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      textStyle: const TextStyle(color: Colors.white),
      elevation: 8,
    ),
    dropdownMenuTheme: DropdownMenuThemeData(
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Color.alphaBlend(
          Colors.white.withOpacity(0.10), // Color que va encima
          AppColors.primary, // Color base
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          vertical: 12.0,
          horizontal: 12.0,
        ),
        hintStyle: const TextStyle(color: Colors.white),
      ),
      menuStyle: MenuStyle(
        backgroundColor: MaterialStateProperty.all<Color>(
          Color.alphaBlend(
            Colors.white.withOpacity(0.10), // Color que va encima
            AppColors.primary, // Color base
          ),
        ),
      ),
    ),
  );
}
