import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF050716);
  static const Color primaryDark = Color(0xFF030411);
  static const Color darkBlue = Color(0xFF0A0E27);
  static const Color accent = Colors.cyanAccent;
  static const Color background = Colors.transparent;
  // Agrega más colores según necesites
  static final Color blendedOverlay = Color.alphaBlend(
    Colors.white.withOpacity(0.10),
    primary,
  );
  static final Color cyanOverlay = Color.alphaBlend(
    Colors.purpleAccent.withOpacity(0.50),
    primary,
  );
  static const Color cyanFocus = Colors.cyanAccent; // Añadido para el foco
}
