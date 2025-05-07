import 'package:flutter/material.dart';
import 'package:tradevigil/shared/theme/app_colors.dart';

final InputDecoration dropdownDecoration = InputDecoration(
  filled: true,
  // fillColor: const Color(0xFF424242),
  fillColor: Color.alphaBlend(
    Colors.white.withOpacity(0.10), // Color que va encima
    AppColors.primary, // Color base
  ),
  contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 12.0),
  enabledBorder: OutlineInputBorder(
    borderSide: BorderSide(
      color: Colors.cyanAccent.withOpacity(0.5),
      width: 1.2,
    ),
    borderRadius: BorderRadius.circular(5.0),
  ),
  focusedBorder: OutlineInputBorder(
    borderSide: BorderSide(
      color: Colors.cyanAccent,
      width: 1.5,
    ),
    borderRadius: BorderRadius.circular(5.0),
  ),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(5.0),
  ),
  hintStyle: const TextStyle(color: Colors.white),
);

final InputDecoration textFieldDecoration = InputDecoration(
  filled: true,
  fillColor: AppColors.blendedOverlay,
  // border: OutlineInputBorder(
  //   borderRadius: BorderRadius.circular(5.0),
  //   borderSide: BorderSide.none,
  // ),
  contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 12.0),
  hintStyle: const TextStyle(color: Colors.white),
  enabledBorder: OutlineInputBorder(
    borderSide: BorderSide(
      color: Colors.cyanAccent.withOpacity(0.5),
      width: 1.2,
    ),
    borderRadius: BorderRadius.circular(5.0),
  ),
  focusedBorder: OutlineInputBorder(
    borderSide: BorderSide(
      color: Colors.cyanAccent,
      width: 1.5,
    ),
    borderRadius: BorderRadius.circular(5.0),
  ),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(5.0),
  ),
);

final TextStyle dropdownTextStyle = TextStyle(
  color: Colors.white,
  fontSize: 14.0, // Ajusta el tamaño de la letra aquí
  letterSpacing: 0.2,
);

final TextStyle h1Style = TextStyle(
  fontSize: 32.0,
  fontWeight: FontWeight.bold,
  color: Colors.white,
);

final TextStyle h2Style = TextStyle(
  fontSize: 28.0,
  fontWeight: FontWeight.bold,
  color: Colors.white,
);

final TextStyle titleStyle = TextStyle(
  fontSize: 14.0,
  fontWeight: FontWeight.w600,
  color: Colors.white,
);

final TextStyle subtitleStyle = TextStyle(
  fontSize: 12.0,
  fontWeight: FontWeight.w500,
  color: Colors.white,
);

final TextStyle textBodyStyle = TextStyle(
  fontSize: 16.0,
  fontWeight: FontWeight.normal,
  color: Colors.white,
);

final TextStyle labelStyle = TextStyle(
  fontSize: 14.0,
  fontWeight: FontWeight.w500,
  color: Colors.white,
);
