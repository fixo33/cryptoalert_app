import 'package:flutter/material.dart';

final InputDecoration dropdownDecoration = InputDecoration(
  filled: true,
  fillColor: const Color(0xFF424242),
  contentPadding: const EdgeInsets.symmetric(vertical: 0.0, horizontal: 12.0),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(5.0),
    // borderSide: BorderSide.none,
    borderSide: const BorderSide(color: Color.fromARGB(255, 73, 73, 73)),
  ),
);

final InputDecoration textFieldDecoration = InputDecoration(
  filled: true,
  fillColor: const Color(0xFF424242),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(5.0),
    borderSide: BorderSide.none,
  ),
  hintStyle: const TextStyle(color: Colors.white),
);

final TextStyle dropdownTextStyle = TextStyle(
  color: Colors.white,
  fontSize: 14.0, // Ajusta el tamaño de la letra aquí
  letterSpacing: 0.2,
);
